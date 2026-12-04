/// Composeur « Mes mots pour demain ».
///
/// Route : `/transmission/mots/nouveau`. Le texte est chiffré localement
/// avant l'enregistrement ; les métadonnées (date, mode, destinataires)
/// restent lisibles pour organiser la transmission.
library;

import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../ui/brand.dart';
import 'legacy_messages_repository.dart';

class LegacyComposerScreen extends ConsumerStatefulWidget {
  const LegacyComposerScreen({super.key});

  @override
  ConsumerState<LegacyComposerScreen> createState() =>
      _LegacyComposerScreenState();
}

class _LegacyComposerScreenState extends ConsumerState<LegacyComposerScreen> {
  final _titleController = TextEditingController();
  final _textController = TextEditingController();
  DateTime _date = DateTime.now().add(const Duration(days: 30));
  String _mode = 'scheduled';
  final _selected = <String>{};
  final _attachments = <_PendingAttachment>[];
  bool _saving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _textController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(now) ? _date : now.add(const Duration(days: 1)),
      firstDate: now.add(const Duration(days: 1)),
      lastDate: DateTime(now.year + 50),
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _pickAttachment() async {
    final files = await FilePicker.pickFiles(type: FileType.any);
    final file = files.firstOrNull;
    if (file == null || !mounted) return;
    final bytes = await file.readAsBytes();
    final ext = file.name.contains('.')
        ? file.name.split('.').last.toLowerCase()
        : '';
    final kind = const ['jpg', 'jpeg', 'png', 'gif', 'webp', 'heic']
            .contains(ext)
        ? 'image'
        : const ['mp4', 'mov', 'webm', 'm4v'].contains(ext)
            ? 'video'
            : const ['mp3', 'm4a', 'ogg', 'wav', 'aac'].contains(ext)
                ? 'audio'
                : const ['pdf', 'doc', 'docx', 'txt', 'md'].contains(ext)
                    ? 'document'
                    : 'file';
    final mime = switch (ext) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'gif' => 'image/gif',
      'webp' => 'image/webp',
      'heic' => 'image/heic',
      'mp4' => 'video/mp4',
      'mov' => 'video/quicktime',
      'webm' => 'video/webm',
      'mp3' => 'audio/mpeg',
      'm4a' => 'audio/mp4',
      'ogg' => 'audio/ogg',
      'wav' => 'audio/wav',
      'pdf' => 'application/pdf',
      'txt' || 'md' => 'text/plain',
      _ => 'application/octet-stream',
    };
    setState(() => _attachments.add(
          _PendingAttachment(
            bytes: bytes,
            name: file.name,
            mime: mime,
            kind: kind,
          ),
        ));
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final text = _textController.text.trim();
    if (title.isEmpty || text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ajoutez un titre et un message.')),
      );
      return;
    }
    if (_selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choisissez au moins un destinataire.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final envelope = await ref.read(legacyCryptoProvider).encrypt(text);
      final repo = ref.read(legacyMessagesRepositoryProvider);
      final messageId = await repo.create(
        title: title,
        contentEnvelope: envelope,
        deliveryMode: _mode,
        deliveryDate: _date,
        recipientIds: _selected.toList(),
      );
      final crypto = ref.read(legacyCryptoProvider);
      for (final attachment in _attachments) {
        final encrypted = await crypto.encryptFile(attachment.bytes);
        await repo.uploadEncryptedAttachment(
          messageId: messageId,
          encryptedBytes: encrypted.cipherBytes,
          fileName: attachment.name,
          mimeType: attachment.mime,
          kind: attachment.kind,
          envelope: encrypted.envelope,
        );
      }
      if (!mounted) return;
      ref.invalidate(myLegacyMessagesProvider);
      Navigator.pop(context, true);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Enregistrement impossible : $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final options = ref.watch(legacyRecipientOptionsProvider);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 8),
          child: SoftBackButton(fallbackLocation: '/transmission/mots'),
        ),
        leadingWidth: 64,
        title: const Text('Nouveau message'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.lock_rounded, size: 18),
              label: Text(_saving ? 'Scellement…' : 'Sceller'),
            ),
          ),
        ],
      ),
      body: AppBackground(
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              PageIntro(
                eyebrow: 'Transmission',
                title: 'Un mot\npour demain',
                subtitle:
                    'Il sera remis à la date choisie, ou après votre décès. '
                    'Le texte est chiffré avant d’être conservé.',
              ),
              const SizedBox(height: 16),
              SurfaceCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.lock_outline_rounded, color: colors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'La clé est conservée de façon chiffrée par la '
                        'plateforme pour permettre la récupération sur un '
                        'autre appareil. L’équipe s’interdit de lire vos '
                        'messages ; aucun écran d’administration ne le permet.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Titre du message',
                  hintText: 'Ex. Pour le jour de ton mariage',
                  prefixIcon: Icon(Icons.title_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _textController,
                minLines: 8,
                maxLines: 20,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Votre message',
                  alignLabelWithHint: true,
                  hintText: 'Écrivez ce que vous voulez transmettre…',
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _pickAttachment,
                icon: const Icon(Icons.attach_file_rounded, size: 18),
                label: Text(
                  _attachments.isEmpty
                      ? 'Ajouter une pièce jointe'
                      : 'Ajouter une pièce jointe (${_attachments.length})',
                ),
              ),
              if (_attachments.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (var i = 0; i < _attachments.length; i++)
                      InputChip(
                        label: Text(_attachments[i].name),
                        onDeleted: () =>
                            setState(() => _attachments.removeAt(i)),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              SurfaceCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quand le remettre ?',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 10),
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: 'scheduled',
                          label: Text('À une date'),
                          icon: Icon(Icons.event_outlined, size: 18),
                        ),
                        ButtonSegment(
                          value: 'on_death',
                          label: Text('Au décès'),
                          icon: Icon(Icons.spa_outlined, size: 18),
                        ),
                      ],
                      selected: {_mode},
                      onSelectionChanged: (value) =>
                          setState(() => _mode = value.first),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.event_outlined, size: 18),
                      label: Text(
                        'Date : ${_date.day.toString().padLeft(2, '0')}/'
                        '${_date.month.toString().padLeft(2, '0')}/'
                        '${_date.year}',
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _mode == 'on_death'
                          ? 'La date sert de garde-fou : le message pourra '
                              'aussi être remis après un décès documenté.'
                          : 'Le message sera remis à cette date.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Destinataires',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              options.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(12),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, _) => Text(
                  'Impossible de charger les membres des cercles.',
                  style: TextStyle(color: colors.error),
                ),
                data: (list) {
                  if (list.isEmpty) {
                    return Text(
                      'Aucun membre disponible. Invitez d’abord des proches '
                      'dans un cercle.',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    );
                  }
                  return Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final option in list)
                        FilterChip(
                          label: Text('${option.name} · ${option.circleName}'),
                          selected: _selected.contains(option.userId),
                          onSelected: (selected) => setState(() {
                            if (selected) {
                              _selected.add(option.userId);
                            } else {
                              _selected.remove(option.userId);
                            }
                          }),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class _PendingAttachment {
  const _PendingAttachment({
    required this.bytes,
    required this.name,
    required this.mime,
    required this.kind,
  });

  final Uint8List bytes;
  final String name;
  final String mime;
  final String kind;
}
