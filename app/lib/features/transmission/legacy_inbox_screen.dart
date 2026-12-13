/// Boîte de réception des messages différés libérés.
///
/// Route : `/transmission/mots/recus`. Un message n'apparaît ici qu'après
/// sa libération (date atteinte) et si l'utilisateur est destinataire.
/// Le texte et les pièces jointes sont déchiffrés avec la clé de l'auteur,
/// récupérée par RPC réservée aux destinataires d'un message libéré.
library;

import 'package:file_saver/file_saver.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

import '../../theme/app_theme.dart';
import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
import 'legacy_document_export.dart';
import 'legacy_messages_repository.dart';

class LegacyInboxScreen extends ConsumerStatefulWidget {
  const LegacyInboxScreen({super.key});

  static String _dateLabel(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';

  @override
  ConsumerState<LegacyInboxScreen> createState() => _LegacyInboxScreenState();
}

class _LegacyInboxScreenState extends ConsumerState<LegacyInboxScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.invalidate(receivedLegacyMessagesProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(receivedLegacyMessagesProvider);

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        backgroundColor: AppColors.ivory,
        foregroundColor: AppColors.green,
        surfaceTintColor: Colors.transparent,
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(fallbackLocation: '/transmission/mots'),
        ),
        leadingWidth: 64,
        title: Text(AppLocalizations.of(context)!.transmissionInbox),
      ),
      body: _InboxBackground(
        child: SafeArea(
          top: false,
          child: RefreshIndicator(
            color: AppColors.terracottaInk,
            backgroundColor: AppColors.ivoryStrong,
            onRefresh: () async =>
                ref.invalidate(receivedLegacyMessagesProvider),
            child: messages.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(20),
                child: SkeletonList(count: 3, padding: EdgeInsets.zero),
              ),
              error: (_, _) => Padding(
                padding: const EdgeInsets.all(20),
                child: ErrorState(
                  message: 'Impossible de charger les messages reçus.',
                  onRetry: () =>
                      ref.invalidate(receivedLegacyMessagesProvider),
                ),
              ),
              data: (list) {
                if (list.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                    children: const [
                      _InboxHero(count: 0),
                      SizedBox(height: 16),
                      _EmptyInbox(),
                    ],
                  );
                }
                return ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                  itemCount: list.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _InboxHero(count: list.length);
                    }
                    final message = list[index - 1];
                    return FadeSlideIn(
                      delay: Duration(milliseconds: 30 * index),
                      child: PressableScale(
                        onTap: () => showDialog<void>(
                          context: context,
                          builder: (_) =>
                              _ReceivedMessageDialog(message: message),
                        ),
                        child: _ReceivedMessageCard(message: message),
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

class _InboxBackground extends StatelessWidget {
  const _InboxBackground({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.ivoryStrong, AppColors.ivory, AppColors.sand],
        ),
      ),
      child: ClipRect(
        child: Stack(
          children: [
            const Positioned(
              top: -90,
              right: -70,
              child: _SoftOrb(size: 230, color: AppColors.terracottaSoft),
            ),
            const Positioned(
              bottom: -120,
              left: -80,
              child: _SoftOrb(size: 280, color: AppColors.sage),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

class _SoftOrb extends StatelessWidget {
  const _SoftOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withValues(alpha: 0.55), color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

class _InboxHero extends StatelessWidget {
  const _InboxHero({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final hasMessages = count > 0;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 12, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.ivoryStrong, AppColors.sage],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: AppColors.terracotta.withValues(alpha: 0.28),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.green.withValues(alpha: 0.10),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TRANSMISSION',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.terracottaInk,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Des mots\npour vous',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppColors.green,
                    height: 0.95,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  hasMessages
                      ? '$count message${count > 1 ? 's' : ''} '
                            'vous attend${count > 1 ? 'ent' : ''}.'
                      : AppLocalizations.of(context)!.inboxSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.muted,
                  ),
                ),
                if (hasMessages) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.terracottaSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '$count à découvrir',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.terracottaInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 4),
          SvgPicture.asset(
            'assets/illustrations/mailbox_j5kg.svg',
            height: 116,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }
}

class _ReceivedMessageCard extends StatelessWidget {
  const _ReceivedMessageCard({required this.message});

  final LegacyReceivedMessage message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.ivoryStrong,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.terracotta.withValues(alpha: 0.24),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.green.withValues(alpha: 0.07),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.terracottaSoft.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.mark_email_read_outlined,
              color: AppColors.terracottaInk,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'De ${message.authorName} · '
                  '${LegacyInboxScreen._dateLabel(message.deliveryDate)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: AppColors.sage,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.green,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyInbox extends StatelessWidget {
  const _EmptyInbox();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
      decoration: BoxDecoration(
        color: AppColors.ivoryStrong,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.terracotta.withValues(alpha: 0.20),
        ),
      ),
      child: Column(
        children: [
          SvgPicture.asset(
            'assets/illustrations/envelope_v79e.svg',
            height: 140,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: 12),
          Text(
            AppLocalizations.of(context)!.inboxEmptyTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.green,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppLocalizations.of(context)!.inboxEmptyMessage,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.muted,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

/// Carte d'accès aux messages reçus depuis le profil.
///
/// C'est la destination finale du produit : elle est volontairement
/// grande, illustrée et placée en haut du profil pour ne pas passer
/// inaperçue.
class LegacyInboxCard extends ConsumerWidget {
  const LegacyInboxCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final count = ref.watch(receivedLegacyMessagesProvider).value?.length;
    final hasMessages = count != null && count > 0;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.primaryContainer, colors.tertiaryContainer],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colors.primary.withValues(alpha: 0.18),
        ),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.10),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(20, 18, 14, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context)!.inboxEyebrow,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppLocalizations.of(context)!.transmissionInbox,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: colors.onPrimaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      hasMessages
                          ? '$count message${count > 1 ? 's' : ''} '
                                'vous attend${count > 1 ? 'ent' : ''}.'
                          : AppLocalizations.of(context)!.inboxSubtitle,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.onPrimaryContainer.withValues(
                          alpha: 0.78,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              SvgPicture.asset(
                'assets/illustrations/envelope_v79e.svg',
                height: 92,
                fit: BoxFit.contain,
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => context.push('/transmission/mots/recus'),
              icon: const Icon(Icons.mark_email_read_outlined, size: 19),
              label: Text(
                hasMessages
                    ? AppLocalizations.of(context)!.inboxButton
                    : AppLocalizations.of(context)!.inboxButton,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceivedMessageDialog extends ConsumerStatefulWidget {
  const _ReceivedMessageDialog({required this.message});

  final LegacyReceivedMessage message;

  @override
  ConsumerState<_ReceivedMessageDialog> createState() =>
      _ReceivedMessageDialogState();
}

class _ReceivedMessageDialogState
    extends ConsumerState<_ReceivedMessageDialog> {
  String? _text;
  String? _key;
  List<LegacyReceivedAttachment> _attachments = const [];
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = ref.read(legacyMessagesRepositoryProvider);
    try {
      final key = await repo.fetchReceivedKey(widget.message.id);
      final content = await repo.fetchReceivedContent(widget.message.id);
      final envelope =
          (content['content_envelope'] as Map?)?.cast<String, dynamic>();
      final attachments = (content['attachments'] as List? ?? const [])
          .map((raw) {
            final row = raw as Map<String, dynamic>;
            return LegacyReceivedAttachment(
              id: row['id'] as String,
              fileName: row['file_name'] as String,
              mimeType: row['mime_type'] as String,
              kind: row['kind'] as String,
              storagePath: row['storage_path'] as String,
              envelope: (row['envelope'] as Map).cast<String, dynamic>(),
            );
          })
          .toList();
      String? text;
      if (envelope != null && key != null) {
        text = await ref
            .read(legacyCryptoProvider)
            .decrypt(envelope, keyBase64: key);
      }
      if (!mounted) return;
      setState(() {
        _key = key;
        _text = text;
        _attachments = attachments;
        _loading = false;
        _failed = text == null && envelope != null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  IconData _attachmentIcon(String kind) => switch (kind) {
        'image' => Icons.image_outlined,
        'video' => Icons.videocam_outlined,
        'audio' => Icons.audio_file_outlined,
        'document' => Icons.description_outlined,
        _ => Icons.insert_drive_file_outlined,
      };

  Future<void> _download(LegacyReceivedAttachment attachment) async {
    final repo = ref.read(legacyMessagesRepositoryProvider);
    final cipher = await repo.downloadAttachment(
      LegacyAttachment(
        id: attachment.id,
        messageId: widget.message.id,
        fileName: attachment.fileName,
        mimeType: attachment.mimeType,
        kind: attachment.kind,
        sizeBytes: 0,
        storagePath: attachment.storagePath,
        envelope: attachment.envelope,
      ),
    );
    if (cipher == null || _key == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fichier introuvable.')),
        );
      }
      return;
    }
    final clear = await ref
        .read(legacyCryptoProvider)
        .decryptFile(attachment.envelope, cipher, keyBase64: _key);
    if (clear == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Déchiffrement impossible.')),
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
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.message.title),
      content: SizedBox(
        width: 520,
        child: _loading
            ? const SizedBox(
                height: 80,
                child: Center(child: CircularProgressIndicator()),
              )
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'De ${widget.message.authorName}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    if (_failed)
                      const Text(
                        'Le contenu n’a pas pu être déchiffré. '
                        'La clé de l’auteur est peut-être indisponible.',
                      )
                    else if (_text != null)
                      SelectableText(_text!),
                    if (_attachments.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        'Pièces jointes',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      for (final attachment in _attachments)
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
                          trailing: IconButton(
                            tooltip: 'Déchiffrer et télécharger',
                            onPressed: () => _download(attachment),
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
          onPressed: () => Navigator.pop(context),
          child: const Text('Fermer'),
        ),
      ],
    );
  }
}
