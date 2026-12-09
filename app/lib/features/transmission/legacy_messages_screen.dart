/// Liste « Mes mots pour demain » et accès au composeur.
///
/// Route : `/transmission/mots`. Le contenu est déchiffré localement pour
/// l'aperçu ; si la clé n'est pas disponible, il reste illisible.
library;

import 'package:file_saver/file_saver.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
import 'legacy_document_export.dart';
import '../tours/guided_tour.dart';
import 'legacy_messages_repository.dart';

class LegacyMessagesScreen extends ConsumerWidget {
  const LegacyMessagesScreen({super.key});

  String _modeLabel(BuildContext context, String mode) => mode == 'on_death'
      ? AppLocalizations.of(context)!.transmissionDeath
      : AppLocalizations.of(context)!.transmissionDate;

  String _statusLabel(BuildContext context, String status) => switch (status) {
        'sealed' => AppLocalizations.of(context)!.legacyStatusSealed,
        'scheduled' => AppLocalizations.of(context)!.legacyStatusScheduled,
        'released' => AppLocalizations.of(context)!.legacyStatusReleased,
        'cancelled' => AppLocalizations.of(context)!.legacyStatusCancelled,
        'disputed' => AppLocalizations.of(context)!.legacyStatusDisputed,
        _ => 'Brouillon',
      };

  PillTone _statusTone(String status) => switch (status) {
        'released' => PillTone.success,
        'cancelled' => PillTone.accent,
        _ => PillTone.neutral,
      };

  String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    LegacyMessageInfo message,
  ) async {
    final envelope = message.contentEnvelope;
    String? text;
    if (envelope != null) {
      text = await ref.read(legacyCryptoProvider).decrypt(envelope);
    }
    final attachments = await ref
        .read(legacyMessagesRepositoryProvider)
        .fetchAttachments(message.id);
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(message.title),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_modeLabel(context, message.deliveryMode)} · '
                  '${_date(message.deliveryDate)}',
                  style: Theme.of(dialogContext).textTheme.bodySmall?.copyWith(
                    color: Theme.of(dialogContext).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Destinataires : ${message.recipients.join(', ')}',
                  style: Theme.of(dialogContext).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                Text(
                  text ??
                      AppLocalizations.of(context)!.legacyDecryptError,
                  style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                    height: 1.55,
                  ),
                ),
                if (attachments.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.of(context)!.legacyAttachments,
                    style: Theme.of(dialogContext).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  for (final attachment in attachments)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(_attachmentIcon(attachment.kind)),
                      title: Text(
                        LegacyDocumentExport.displayName(
                          attachment.kind,
                          attachment.fileName,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(attachment.kind),
                      trailing: IconButton(
                        tooltip: AppLocalizations.of(context)!.legacyDecryptDownload,
                        onPressed: () => _downloadAttachment(
                          dialogContext,
                          ref,
                          attachment,
                        ),
                        icon: const Icon(Icons.download_rounded),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(AppLocalizations.of(context)!.commonClose),
          ),
        ],
      ),
    );
  }

  IconData _attachmentIcon(String kind) => switch (kind) {
        'image' => Icons.image_outlined,
        'video' => Icons.videocam_outlined,
        'audio' => Icons.audio_file_outlined,
        'document' => Icons.description_outlined,
        _ => Icons.insert_drive_file_outlined,
      };

  Future<void> _downloadAttachment(
    BuildContext context,
    WidgetRef ref,
    LegacyAttachment attachment,
  ) async {
    final repo = ref.read(legacyMessagesRepositoryProvider);
    final cipher = await repo.downloadAttachment(attachment);
    if (cipher == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fichier introuvable.')),
        );
      }
      return;
    }
    final clear = await ref
        .read(legacyCryptoProvider)
        .decryptFile(attachment.envelope, cipher);
    if (clear == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.legacyDecryptFailed)),
        );
      }
      return;
    }
    var bytes = clear;
    var fileName = attachment.fileName;
    var mimeType = attachment.mimeType;
    final pdf = await LegacyDocumentExport.toPdf(
      bytes: clear,
      fileName: attachment.fileName,
      kind: attachment.kind,
    );
    if (pdf != null) {
      bytes = pdf.bytes;
      fileName = pdf.fileName;
      mimeType = pdf.mimeType;
    } else {
      final markdown = LegacyDocumentExport.toMarkdown(
        bytes: clear,
        fileName: attachment.fileName,
        kind: attachment.kind,
      );
      if (markdown != null) {
        bytes = markdown.bytes;
        fileName = markdown.fileName;
        mimeType = markdown.mimeType;
      }
    }
    final dot = fileName.lastIndexOf('.');
    final base = dot > 0 ? fileName.substring(0, dot) : fileName;
    final ext = dot > 0 ? fileName.substring(dot + 1) : 'bin';
    await FileSaver.instance.saveFile(
      name: base,
      bytes: bytes,
      fileExtension: ext,
      mimeType: MimeType.custom,
      customMimeType: mimeType,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('« $fileName » déchiffré et téléchargé.'),
        ),
      );
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    LegacyMessageInfo message,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.commonDelete),
        content: Text(AppLocalizations.of(context)!.legacyDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(AppLocalizations.of(context)!.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(AppLocalizations.of(context)!.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(legacyMessagesRepositoryProvider).delete(message.id);
      ref.invalidate(myLegacyMessagesProvider);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Suppression impossible.')),
        );
      }
    }
  }

  Future<void> _cancel(
    BuildContext context,
    WidgetRef ref,
    LegacyMessageInfo message,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.commonCancel),
        content: Text(AppLocalizations.of(context)!.legacyCancelBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Non'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Annuler le message'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(legacyMessagesRepositoryProvider).cancel(message.id);
      ref.invalidate(myLegacyMessagesProvider);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Annulation impossible.')),
        );
      }
    }
  }

  Future<void> _confirmAlive(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.favorite_outline_rounded,
          size: 34,
          color: Theme.of(dialogContext).colorScheme.primary,
        ),
        title: Text(AppLocalizations.of(context)!.legacyAliveTitle),
        content: Text(AppLocalizations.of(context)!.legacyAliveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(AppLocalizations.of(context)!.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Je suis en vie'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(legacyMessagesRepositoryProvider).confirmAlive();
      ref.invalidate(myLegacyDeathCaseProvider);
      ref.invalidate(myLegacyMessagesProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.legacyAliveConfirmed),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Confirmation impossible.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = ref.watch(myLegacyMessagesProvider);
    final deathCase = ref.watch(myLegacyDeathCaseProvider).value;

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(fallbackLocation: '/profile'),
        ),
        leadingWidth: 64,
        title: Text(AppLocalizations.of(context)!.transmissionTitle),
        actions: [
          IconButton(
            tooltip: AppLocalizations.of(context)!.legacyInboxTooltip,
            onPressed: () => context.push('/transmission/mots/recus'),
            icon: const Icon(Icons.inbox_outlined),
          ),
        ],
      ),
      floatingActionButton: TourAnchor(
        id: 'legacy_write',
        child: FloatingActionButton.extended(
        onPressed: () => context.push('/transmission/mots/nouveau'),
        icon: const Icon(Icons.edit_note_rounded),
        label: Text(AppLocalizations.of(context)!.transmissionWrite),
        ),
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: RefreshIndicator(
            onRefresh: () async => ref.invalidate(myLegacyMessagesProvider),
            child: messages.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(20),
                child: SkeletonList(count: 3, padding: EdgeInsets.zero),
              ),
              error: (_, _) => Padding(
                padding: const EdgeInsets.all(20),
                child: ErrorState(
                  message: 'Impossible de charger vos messages.',
                  onRetry: () => ref.invalidate(myLegacyMessagesProvider),
                ),
              ),
              data: (list) {
                if (list.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    children: [
                      if (deathCase != null) ...[
                        _DeathAlert(
                          caseInfo: deathCase,
                          onAlive: () => _confirmAlive(context, ref),
                        ),
                        const SizedBox(height: 18),
                      ],
                      PageIntro(
                        eyebrow: 'Transmission',
                        title: 'Des mots\npour plus tard',
                        subtitle:
                            AppLocalizations.of(context)!.legacyIntroLine,
                      ),
                      const SizedBox(height: 24),
                      EmptyState(
                        icon: Icons.mark_email_unread_outlined,
                        title: AppLocalizations.of(context)!.transmissionEmpty,
                        message: AppLocalizations.of(context)!.transmissionEmptyMessage,
                        actionLabel: AppLocalizations.of(context)!.legacyEmptyCta,
                        onAction: () =>
                            context.push('/transmission/mots/nouveau'),
                      ),
                    ],
                  );
                }
                return ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 110),
                  itemCount: list.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (deathCase != null) ...[
                            _DeathAlert(
                              caseInfo: deathCase,
                              onAlive: () => _confirmAlive(context, ref),
                            ),
                            const SizedBox(height: 16),
                          ],
                          PageIntro(
                            eyebrow: 'Transmission',
                            title: 'Mes mots\npour demain',
                            subtitle:
                                '${list.length} message'
                                '${list.length > 1 ? 's' : ''} conservé'
                                '${list.length > 1 ? 's' : ''} et chiffré'
                                '${list.length > 1 ? 's' : ''} sur la plateforme.',
                          ),
                        ],
                      );
                    }
                    final message = list[index - 1];
                    return FadeSlideIn(
                      delay: Duration(milliseconds: 30 * index),
                      child: PressableScale(
                        onTap: () => _open(context, ref, message),
                        child: SurfaceCard(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.lock_outline_rounded,
                                    size: 19,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      message.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                  ),
                                  StatusPill(
                                    label: _statusLabel(context, message.status),
                                    tone: _statusTone(message.status),
                                  ),
                                  PopupMenuButton<String>(
                                    tooltip: 'Actions',
                                    icon: const Icon(
                                      Icons.more_horiz_rounded,
                                      size: 20,
                                    ),
                                    onSelected: (value) {
                                      if (value == 'cancel') {
                                        _cancel(context, ref, message);
                                      } else if (value == 'delete') {
                                        _delete(context, ref, message);
                                      }
                                    },
                                    itemBuilder: (_) => const [
                                      PopupMenuItem(
                                        value: 'cancel',
                                        child: Text('Annuler le message'),
                                      ),
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Supprimer'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${_modeLabel(context, message.deliveryMode)} · '
                                '${_date(message.deliveryDate)}',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                message.recipients.isEmpty
                                    ? 'Aucun destinataire'
                                    : 'Pour ${message.recipients.join(', ')}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// Carte d'accès depuis le profil.
class LegacyMessagesCard extends StatelessWidget {
  const LegacyMessagesCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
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
                  color: colors.secondaryContainer,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  Icons.mark_email_unread_outlined,
                  color: colors.onSecondaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.profileLegacyTitle,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      AppLocalizations.of(context)!.legacyCardSubtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              onPressed: () => context.push('/transmission/mots'),
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: Text(AppLocalizations.of(context)!.profileOpenMessages),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeathAlert extends StatelessWidget {
  const _DeathAlert({required this.caseInfo, required this.onAlive});

  final LegacyDeathCase caseInfo;
  final VoidCallback onAlive;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final date =
        '${caseInfo.graceEndsAt.day.toString().padLeft(2, '0')}/'
        '${caseInfo.graceEndsAt.month.toString().padLeft(2, '0')}/'
        '${caseInfo.graceEndsAt.year}';
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.error.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: colors.onErrorContainer,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  AppLocalizations.of(context)!.legacyDeathReported,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.onErrorContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Signalement de ${caseInfo.reporterName ?? 'un contact de confiance'}. '
            '${AppLocalizations.of(context)!.legacyAlivePrompt(date)}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.onErrorContainer,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onAlive,
              style: FilledButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: colors.onError,
              ),
              icon: const Icon(Icons.favorite_outline_rounded, size: 18),
              label: const Text('Je suis en vie'),
            ),
          ),
        ],
      ),
    );
  }
}
