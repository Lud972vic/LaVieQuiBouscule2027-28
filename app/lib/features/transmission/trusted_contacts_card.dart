/// Carte « Contacts de confiance » du profil (Phase 7, D-49).
///
/// Deux parts A/B. Le contact rattaché à un compte reçoit une invitation
/// à accepter ou refuser ; les contacts externes restent « en attente ».
library;

import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../../ui/brand.dart';
import '../premium/premium_gate.dart';
import 'trusted_contacts_repository.dart';

class TrustedContactsCard extends ConsumerStatefulWidget {
  const TrustedContactsCard({super.key});

  @override
  ConsumerState<TrustedContactsCard> createState() =>
      _TrustedContactsCardState();
}

class _TrustedContactsCardState extends ConsumerState<TrustedContactsCard> {
  String? _busyId;

  Future<void> _designate(String slot, TrustedContactInfo? existing) async {
    if (!await ensurePremium(context, ref)) return;
    if (!mounted) return;
    final name = TextEditingController(text: existing?.displayName);
    final email = TextEditingController(text: existing?.email);
    final relationship = TextEditingController(text: existing?.relationship);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.health_and_safety_outlined, size: 34),
        title: Text(existing == null
            ? AppLocalizations.of(context)!.contactsDesignateTitle
            : AppLocalizations.of(context)!.contactsReplaceTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AppLocalizations.of(context)!.contactsPartHint(slot.toUpperCase()),
              style: Theme.of(dialogContext).textTheme.bodySmall?.copyWith(
                color: Theme.of(dialogContext).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: name,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nom du contact',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'E-mail',
                prefixIcon: Icon(Icons.mail_outline_rounded),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: relationship,
              decoration: InputDecoration(
                labelText: AppLocalizations.of(context)!.contactRelationshipLabel,
                hintText: AppLocalizations.of(context)!.contactsExample,
                prefixIcon: const Icon(Icons.link_rounded),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(AppLocalizations.of(context)!.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(AppLocalizations.of(context)!.contactsDesignate),
          ),
        ],
      ),
    );
    final draft = (
      name: name.text.trim(),
      email: email.text.trim(),
      relationship: relationship.text.trim(),
    );
    name.dispose();
    email.dispose();
    relationship.dispose();
    if (confirmed != true || draft.name.isEmpty || !draft.email.contains('@')) {
      return;
    }

    setState(() => _busyId = slot);
    try {
      await ref.read(trustedContactsRepositoryProvider).designate(
            slot: slot,
            name: draft.name,
            email: draft.email,
            relationship: draft.relationship.isEmpty
                ? null
                : draft.relationship,
          );
      if (!mounted) return;
      ref.invalidate(myTrustedContactsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.contactsDesignated)),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is PostgrestException
                  ? error.message
                  : AppLocalizations.of(context)!.contactsDesignationError,
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _remove(TrustedContactInfo contact) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.contactsRemoveTitle),
        content: Text(
          AppLocalizations.of(context)!.contactsRemoveBody(contact.displayName, contact.slot.toUpperCase()),
        ),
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
            child: Text(AppLocalizations.of(context)!.contactsRemove),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref.read(trustedContactsRepositoryProvider).remove(contact.id);
      ref.invalidate(myTrustedContactsProvider);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.contactsRemoveError)),
        );
      }
    }
  }

  Future<void> _reportDeath(TrustedContactDesignation designation) async {
    final certificate = await showDialog<_CertificateDraft>(
      context: context,
      builder: (_) => _DeathReportDialog(ownerName: designation.ownerName),
    );
    if (certificate == null || !mounted) return;

    setState(() => _busyId = 'death-${designation.id}');
    try {
      final count = await ref
          .read(trustedContactsRepositoryProvider)
          .reportDeath(
            ownerId: designation.ownerId,
            certificateBytes: certificate.bytes,
            fileName: certificate.fileName,
            mimeType: certificate.mimeType,
            authority: certificate.authority,
            reference: certificate.reference,
            issuedOn: certificate.issuedOn,
          );
      if (!mounted) return;
      ref.invalidate(myDesignationsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.contactsDeathReported(designation.ownerName, count),
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is PostgrestException
                  ? error.message
                  : AppLocalizations.of(context)!.contactsDeathReportError,
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _respond(TrustedContactInfo invitation, bool accept) async {
    setState(() => _busyId = invitation.id);
    try {
      await ref
          .read(trustedContactsRepositoryProvider)
          .respond(invitation.id, accept: accept);
      if (!mounted) return;
      ref.invalidate(trustedContactInvitationsProvider);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            accept
                ? AppLocalizations.of(context)!.contactsAcceptedMessage
                : AppLocalizations.of(context)!.contactsDeclinedMessage,
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.contactsResponseError)),
        );
      }
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  String _statusLabel(String status) => switch (status) {
        'accepted' => AppLocalizations.of(context)!.contactsAccepted,
        'declined' => AppLocalizations.of(context)!.contactsDeclined,
        _ => AppLocalizations.of(context)!.contactsPending,
      };

  PillTone _statusTone(String status) => switch (status) {
        'accepted' => PillTone.success,
        'declined' => PillTone.accent,
        _ => PillTone.neutral,
      };

  @override
  Widget build(BuildContext context) {
    final contacts = ref.watch(myTrustedContactsProvider);
    final invitations = ref.watch(trustedContactInvitationsProvider);
    final designations = ref.watch(myDesignationsProvider).value ??
        const <TrustedContactDesignation>[];
    final colors = Theme.of(context).colorScheme;
    final list = contacts.value ?? const <TrustedContactInfo>[];
    final pending = invitations.value ?? const <TrustedContactInfo>[];
    TrustedContactInfo? slot(String value) {
      for (final contact in list) {
        if (contact.slot == value) return contact;
      }
      return null;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final designation in designations) ...[
          _DesignationCard(
            designation: designation,
            busy: _busyId == 'death-${designation.id}',
            onReport: () => _reportDeath(designation),
          ),
          const SizedBox(height: 12),
        ],
        for (final invitation in pending) ...[
          SurfaceCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.health_and_safety_outlined,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'Contact de confiance',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${invitation.ownerName ?? 'Un proche'} vous désigne comme '
                  'contact de confiance (part ${invitation.slot.toUpperCase()}).',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton(
                        onPressed: _busyId == null
                            ? () => _respond(invitation, true)
                            : null,
                        child: const Text('Accepter'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _busyId == null
                            ? () => _respond(invitation, false)
                            : null,
                        child: const Text('Refuser'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        SurfaceCard(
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
                      color: colors.primaryContainer.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(
                      Icons.health_and_safety_outlined,
                      size: 21,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Contacts de confiance',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          AppLocalizations.of(context)!.contactsKitSubtitle,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                AppLocalizations.of(context)!.contactsKitHelp,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 12),
              for (final value in const ['a', 'b']) ...[
                _ContactSlot(
                  slot: value,
                  contact: slot(value),
                  busy: _busyId == value,
                  statusLabel: _statusLabel,
                  statusTone: _statusTone,
                  onDesignate: () => _designate(value, slot(value)),
                  onRemove: slot(value) == null
                      ? null
                      : () => _remove(slot(value)!),
                ),
                if (value == 'a') const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ContactSlot extends StatelessWidget {
  const _ContactSlot({
    required this.slot,
    required this.contact,
    required this.busy,
    required this.statusLabel,
    required this.statusTone,
    required this.onDesignate,
    required this.onRemove,
  });

  final String slot;
  final TrustedContactInfo? contact;
  final bool busy;
  final String Function(String) statusLabel;
  final PillTone Function(String) statusTone;
  final VoidCallback onDesignate;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 17,
            backgroundColor: colors.primaryContainer,
            foregroundColor: colors.onPrimaryContainer,
            child: Text(slot.toUpperCase()),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: contact == null
                ? Text(
                    'Part ${slot.toUpperCase()} — personne désignée',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        contact!.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        contact!.email ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
          ),
          if (contact != null)
            StatusPill(
              label: statusLabel(contact!.status),
              tone: statusTone(contact!.status),
            ),
          IconButton(
            tooltip: contact == null ? 'Désigner' : 'Remplacer',
            onPressed: busy ? null : onDesignate,
            icon: busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    contact == null
                        ? Icons.add_rounded
                        : Icons.edit_outlined,
                    size: 20,
                  ),
          ),
          if (contact != null)
            IconButton(
              tooltip: 'Retirer',
              onPressed: onRemove,
              icon: Icon(
                Icons.delete_outline_rounded,
                size: 19,
                color: colors.error,
              ),
            ),
        ],
      ),
    );
  }
}

class _DesignationCard extends StatelessWidget {
  const _DesignationCard({
    required this.designation,
    required this.busy,
    required this.onReport,
  });

  final TrustedContactDesignation designation;
  final bool busy;
  final VoidCallback onReport;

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
                  color: colors.errorContainer,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  Icons.health_and_safety_outlined,
                  color: colors.onErrorContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Vous êtes contact de confiance',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      'Pour ${designation.ownerName} · '
                      'part ${designation.slot.toUpperCase()}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'En cas de décès, vous pouvez déposer un acte officiel. '
            'La personne sera notifiée et disposera de 14 jours pour '
            'confirmer qu’elle est en vie.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: busy ? null : onReport,
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.error,
                side: BorderSide(
                  color: colors.error.withValues(alpha: 0.35),
                ),
              ),
              icon: busy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.description_outlined, size: 18),
              label: const Text('Signaler un décès'),
            ),
          ),
        ],
      ),
    );
  }
}

class _CertificateDraft {
  const _CertificateDraft({
    required this.bytes,
    required this.fileName,
    required this.mimeType,
    required this.authority,
    required this.reference,
    required this.issuedOn,
  });

  final Uint8List bytes;
  final String fileName;
  final String mimeType;
  final String authority;
  final String? reference;
  final DateTime? issuedOn;
}

class _DeathReportDialog extends StatefulWidget {
  const _DeathReportDialog({required this.ownerName});

  final String ownerName;

  @override
  State<_DeathReportDialog> createState() => _DeathReportDialogState();
}

class _DeathReportDialogState extends State<_DeathReportDialog> {
  final _authority = TextEditingController();
  final _reference = TextEditingController();
  _CertificateDraft? _certificate;
  DateTime? _issuedOn;
  bool _certified = false;

  @override
  void dispose() {
    _authority.dispose();
    _reference.dispose();
    super.dispose();
  }

  Future<void> _pickCertificate() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
      );
      if (files.isEmpty) return;
      final file = files.single;
      final bytes = await file.readAsBytes();
      final ext = (file.extension ?? 'pdf').toLowerCase();
      final mime = switch (ext) {
        'pdf' => 'application/pdf',
        'png' => 'image/png',
        _ => 'image/jpeg',
      };
      if (!mounted) return;
      setState(() {
        _certificate = _CertificateDraft(
          bytes: bytes,
          fileName: file.name,
          mimeType: mime,
          authority: '',
          reference: null,
          issuedOn: null,
        );
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible de lire ce fichier.')),
        );
      }
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      initialDate: _issuedOn ?? DateTime.now(),
    );
    if (picked != null && mounted) setState(() => _issuedOn = picked);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final ready = _certificate != null &&
        _certified &&
        _authority.text.trim().length >= 2;
    return AlertDialog(
      icon: Icon(
        Icons.health_and_safety_outlined,
        size: 34,
        color: colors.error,
      ),
      title: const Text('Signaler un décès'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Cette action est grave. Elle concerne ${widget.ownerName} '
                  'et ne doit être utilisée qu’en cas de décès réel. '
                  'Un acte officiel est obligatoire.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onErrorContainer,
                    height: 1.45,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'La personne sera notifiée immédiatement et disposera de '
                '14 jours pour répondre « Je suis en vie ». Sans réponse, '
                'ses messages « au décès » seront libérés.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: _pickCertificate,
                icon: const Icon(Icons.upload_file_outlined, size: 18),
                label: Text(
                  _certificate == null
                      ? 'Choisir l’acte officiel'
                      : 'Remplacer l’acte',
                ),
              ),
              if (_certificate != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline_rounded,
                      size: 18,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _certificate!.fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              TextField(
                controller: _authority,
                onChanged: (_) => setState(() {}),
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Autorité émettrice *',
                  hintText: 'Mairie, hôpital, notaire…',
                  prefixIcon: Icon(Icons.account_balance_outlined),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _reference,
                decoration: const InputDecoration(
                  labelText: 'Référence de l’acte (facultatif)',
                  prefixIcon: Icon(Icons.tag_rounded),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.event_outlined, size: 18),
                label: Text(
                  _issuedOn == null
                      ? 'Date de l’acte (facultatif)'
                      : 'Acte daté du '
                            '${_issuedOn!.day.toString().padLeft(2, '0')}/'
                            '${_issuedOn!.month.toString().padLeft(2, '0')}/'
                            '${_issuedOn!.year}',
                ),
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                value: _certified,
                onChanged: (value) =>
                    setState(() => _certified = value ?? false),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  'Je certifie être informé du décès de ${widget.ownerName} '
                  'et déposer un acte officiel.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppLocalizations.of(context)!.commonCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: colors.error),
          onPressed: ready
              ? () => Navigator.pop(
                  context,
                  _CertificateDraft(
                    bytes: _certificate!.bytes,
                    fileName: _certificate!.fileName,
                    mimeType: _certificate!.mimeType,
                    authority: _authority.text.trim(),
                    reference: _reference.text.trim().isEmpty
                        ? null
                        : _reference.text.trim(),
                    issuedOn: _issuedOn,
                  ),
                )
              : null,
          child: const Text('Déposer l’acte'),
        ),
      ],
    );
  }
}
