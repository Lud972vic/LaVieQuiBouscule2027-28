/// Carte « Kit de continuité » du profil (D-38 / D-54).
///
/// Génère deux PDF de parts A/B à remettre aux deux contacts de confiance.
/// Les parts ne sont pas stockées par la plateforme : seule la version est
/// conservée. Une régénération révoque les anciennes parts.
library;

import 'package:file_saver/file_saver.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../../ui/brand.dart';
import '../family/family_repository.dart';
import '../premium/premium_gate.dart';
import 'continuity_kit_repository.dart';
import 'legacy_messages_repository.dart';
import 'trusted_contacts_repository.dart';

class ContinuityKitCard extends ConsumerStatefulWidget {
  const ContinuityKitCard({super.key});

  @override
  ConsumerState<ContinuityKitCard> createState() => _ContinuityKitCardState();
}

class _ContinuityKitCardState extends ConsumerState<ContinuityKitCard> {
  bool _busy = false;

  TrustedContactInfo? _slot(
    List<TrustedContactInfo> contacts,
    String slot,
  ) {
    for (final contact in contacts) {
      if (contact.slot == slot &&
          contact.status == 'accepted' &&
          contact.active) {
        return contact;
      }
    }
    return null;
  }

  Future<void> _generate(
    TrustedContactInfo contactA,
    TrustedContactInfo contactB,
  ) async {
    if (!await ensurePremium(context, ref)) return;
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.inventory_2_outlined, size: 34),
        title: const Text('Générer le kit de continuité ?'),
        content: Text(
          'Deux PDF et une archive chiffrée vont être téléchargés. '
          'Remettez la part A à ${contactA.displayName} et la part B à '
          '${contactB.displayName}, séparément. L’archive peut être confiée '
          'à l’un ou l’autre. Les anciennes parts seront révoquées.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Générer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    try {
      final key = await ref
          .read(legacyMessagesRepositoryProvider)
          .fetchLegacyKey();
      final info = await ref
          .read(continuityKitRepositoryProvider)
          .create(contactAId: contactA.id, contactBId: contactB.id);
      final ownerName =
          ref.read(displayNameProvider).value ?? 'Le propriétaire';
      final draft = await ref.read(continuityKitServiceProvider).generate(
            ownerName: ownerName,
            contactAName: contactA.displayName,
            contactBName: contactB.displayName,
            keyBase64: key,
            version: info.version,
            createdAt: info.createdAt,
          );
      final archive = await ref
          .read(continuityKitArchiveServiceProvider)
          .build(
            repository: ref.read(legacyMessagesRepositoryProvider),
            crypto: ref.read(legacyCryptoProvider),
            keyBase64: key,
            ownerName: ownerName,
            version: info.version,
            createdAt: info.createdAt,
          );

      await FileSaver.instance.saveFile(
        name: 'kit-continuite-part-a-v${info.version}',
        bytes: draft.pdfA,
        fileExtension: 'pdf',
        mimeType: MimeType.custom,
        customMimeType: 'application/pdf',
      );
      await FileSaver.instance.saveFile(
        name: 'kit-continuite-part-b-v${info.version}',
        bytes: draft.pdfB,
        fileExtension: 'pdf',
        mimeType: MimeType.custom,
        customMimeType: 'application/pdf',
      );
      await FileSaver.instance.saveFile(
        name: 'kit-donnees-chiffrees-v${info.version}',
        bytes: archive,
        fileExtension: 'zip',
        mimeType: MimeType.custom,
        customMimeType: 'application/zip',
      );

      ref.invalidate(activeContinuityKitProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Kit version ${info.version} généré : 2 parts PDF + archive '
              'chiffrée. Remettez chaque part séparément.',
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is PostgrestException
                  ? error.message
                  : 'Génération du kit impossible.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _testKit(ContinuityKitInfo kit) async {
    final shareA = TextEditingController();
    final shareB = TextEditingController();
    final shares = await showDialog<({String a, String b})>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final ready =
              shareA.text.trim().isNotEmpty && shareB.text.trim().isNotEmpty;
          return AlertDialog(
            icon: const Icon(Icons.verified_outlined, size: 34),
            title: const Text('Tester le kit'),
            content: SizedBox(
              width: 480,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Collez les codes Base64 présents dans les PDF A et B. '
                      'Le test vérifie qu’ils reconstituent la clé actuelle, '
                      'sans envoyer les parts au serveur.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: shareA,
                      onChanged: (_) => setDialogState(() {}),
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Code de la part A',
                        prefixIcon: Icon(Icons.looks_one_outlined),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: shareB,
                      onChanged: (_) => setDialogState(() {}),
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Code de la part B',
                        prefixIcon: Icon(Icons.looks_two_outlined),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Annuler'),
              ),
              FilledButton(
                onPressed: ready
                    ? () => Navigator.pop(
                          dialogContext,
                          (
                            a: shareA.text.trim(),
                            b: shareB.text.trim(),
                          ),
                        )
                    : null,
                child: const Text('Tester'),
              ),
            ],
          );
        },
      ),
    );
    final a = shares?.a;
    final b = shares?.b;
    shareA.dispose();
    shareB.dispose();
    if (a == null || b == null || !mounted) return;

    setState(() => _busy = true);
    try {
      final key = await ref
          .read(legacyMessagesRepositoryProvider)
          .fetchLegacyKey();
      final valid = ref.read(continuityKitServiceProvider).verifyShares(
            shareA: a,
            shareB: b,
            keyBase64: key,
          );
      if (!valid) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Les deux parts ne correspondent pas à la clé actuelle. '
                'Régénérez le kit et redistribuez les nouvelles parts.',
              ),
            ),
          );
        }
        return;
      }
      final result = await ref
          .read(continuityKitRepositoryProvider)
          .recordTest(kit.id);
      ref.invalidate(activeContinuityKitProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Kit validé. Test n°${result.testCount} enregistré.',
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Test du kit impossible.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final kit = ref.watch(activeContinuityKitProvider).value;
    final contacts =
        ref.watch(myTrustedContactsProvider).value ?? const <TrustedContactInfo>[];
    final contactA = _slot(contacts, 'a');
    final contactB = _slot(contacts, 'b');
    final ready = contactA != null && contactB != null;
    final date = kit == null
        ? null
        : '${kit.createdAt.day.toString().padLeft(2, '0')}/'
              '${kit.createdAt.month.toString().padLeft(2, '0')}/'
              '${kit.createdAt.year}';
    final lastTest = kit?.lastTestedAt == null
        ? null
        : '${kit!.lastTestedAt!.day.toString().padLeft(2, '0')}/'
              '${kit.lastTestedAt!.month.toString().padLeft(2, '0')}/'
              '${kit.lastTestedAt!.year}';

    return SurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: colors.secondaryContainer.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  Icons.inventory_2_outlined,
                  color: colors.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kit de continuité',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      kit == null
                          ? 'Deux parts à remettre aux contacts A et B'
                          : 'Version ${kit.version} active · générée le $date'
                                '${lastTest == null ? '' : ' · testée le $lastTest'}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (kit != null)
                const StatusPill(label: 'Actif', tone: PillTone.success),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Le kit contient deux PDF de parts et une archive chiffrée des '
            'messages. Les deux parts sont nécessaires pour reconstituer la '
            'clé ; la plateforme ne les conserve pas.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          if (!ready) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Les deux contacts A et B doivent avoir accepté leur '
                'désignation avant de générer le kit.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (kit != null) ...[
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: !ready || _busy ? null : () => _testKit(kit),
                icon: const Icon(Icons.verified_outlined, size: 18),
                label: const Text('Tester le kit'),
              ),
            ),
            const SizedBox(height: 8),
          ],
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: !ready || _busy
                  ? null
                  : () => _generate(contactA, contactB),
              icon: _busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download_rounded, size: 18),
              label: Text(
                kit == null
                    ? 'Générer les deux parts'
                    : 'Régénérer et télécharger',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
