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

import '../../ui/app_motion.dart';
import '../../ui/brand.dart';
import 'legacy_document_export.dart';
import 'legacy_messages_repository.dart';

class LegacyInboxScreen extends ConsumerWidget {
  const LegacyInboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final messages = ref.watch(receivedLegacyMessagesProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(fallbackLocation: '/transmission/mots'),
        ),
        leadingWidth: 64,
        title: const Text('Messages reçus'),
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: RefreshIndicator(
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
                    padding: const EdgeInsets.all(20),
                    children: const [
                      PageIntro(
                        eyebrow: 'Transmission',
                        title: 'Des mots\nqui vous attendent',
                        subtitle:
                            'Les messages qui vous sont destinés apparaîtront '
                            'ici le jour de leur libération.',
                      ),
                      SizedBox(height: 24),
                      EmptyState(
                        icon: Icons.inbox_outlined,
                        title: 'Aucun message reçu',
                        message:
                            'Rien pour l’instant. Vous serez notifié dès qu’un '
                            'message vous sera remis.',
                      ),
                    ],
                  );
                }
                return ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
                  itemCount: list.length + 1,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return PageIntro(
                        eyebrow: 'Transmission',
                        title: 'Messages\nreçus',
                        subtitle:
                            '${list.length} message'
                            '${list.length > 1 ? 's' : ''} libéré'
                            '${list.length > 1 ? 's' : ''} pour vous.',
                      );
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
                        child: SurfaceCard(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .secondaryContainer,
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: Icon(
                                  Icons.mark_email_read_outlined,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSecondaryContainer,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      message.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    Text(
                                      'De ${message.authorName} · '
                                      '${_dateLabel(message.deliveryDate)}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right_rounded),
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

  static String _dateLabel(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';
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
                      'LE DERNIER MESSAGE',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Messages reçus',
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
                          : 'Les mots qui vous sont confiés arriveront ici.',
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
                    ? 'Ouvrir mes messages reçus'
                    : 'Voir mes messages reçus',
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
