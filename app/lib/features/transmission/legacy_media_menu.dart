/// Menu de création de pièces jointes pour « Mes mots pour demain » :
/// fichier, photo, vidéo, audio en direct et document Quill.
///
/// Chaque résultat est renvoyé sous forme de [LegacyMediaDraft] ; le
/// composeur se charge de le chiffrer avant l'envoi.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:record/record.dart';

class LegacyMediaDraft {
  const LegacyMediaDraft({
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

Future<LegacyMediaDraft?> showLegacyMediaMenu(BuildContext context) {
  return showModalBottomSheet<LegacyMediaDraft>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.attach_file_rounded),
              title: const Text('Fichier'),
              onTap: () async {
                final draft = await _pickFile();
                if (sheet.mounted) Navigator.pop(sheet, draft);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Prendre une photo'),
              onTap: () async {
                final draft = await _pickCamera(video: false);
                if (sheet.mounted) Navigator.pop(sheet, draft);
              },
            ),
            ListTile(
              leading: const Icon(Icons.videocam_outlined),
              title: const Text('Filmer une vidéo'),
              onTap: () async {
                final draft = await _pickCamera(video: true);
                if (sheet.mounted) Navigator.pop(sheet, draft);
              },
            ),
            ListTile(
              leading: const Icon(Icons.mic_none_rounded),
              title: const Text('Enregistrer un audio'),
              onTap: () async {
                final draft = await showDialog<LegacyMediaDraft>(
                  context: sheet,
                  builder: (_) => const _AudioCaptureDialog(),
                );
                if (sheet.mounted) Navigator.pop(sheet, draft);
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_note_rounded),
              title: const Text('Créer un document (Quill)'),
              onTap: () async {
                final draft = await _createQuillDocument(sheet);
                if (sheet.mounted) Navigator.pop(sheet, draft);
              },
            ),
          ],
        ),
      ),
    ),
  );
}

Future<LegacyMediaDraft?> _pickFile() async {
  final files = await FilePicker.pickFiles(type: FileType.any);
  final file = files.firstOrNull;
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  final ext = file.name.contains('.')
      ? file.name.split('.').last.toLowerCase()
      : '';
  final kind = _kindFor(ext);
  return LegacyMediaDraft(
    bytes: bytes,
    name: file.name,
    mime: _mimeFor(ext),
    kind: kind,
  );
}

Future<LegacyMediaDraft?> _pickCamera({required bool video}) async {
  final picker = ImagePicker();
  final file = video
      ? await picker.pickVideo(source: ImageSource.camera)
      : await picker.pickImage(source: ImageSource.camera);
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  final ext = file.name.contains('.')
      ? file.name.split('.').last.toLowerCase()
      : (video ? 'mp4' : 'jpg');
  return LegacyMediaDraft(
    bytes: bytes,
    name: file.name,
    mime: video ? 'video/mp4' : (ext == 'png' ? 'image/png' : 'image/jpeg'),
    kind: video ? 'video' : 'image',
  );
}

Future<LegacyMediaDraft?> _createQuillDocument(BuildContext context) async {
  final title = TextEditingController();
  final controller = QuillController.basic();
  final scroll = ScrollController();
  final focus = FocusNode();
  final height = MediaQuery.sizeOf(context).height * 0.75;

  final ok = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: SizedBox(
        height: height,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: title,
                      autofocus: true,
                      decoration: const InputDecoration(
                        hintText: 'Titre du document',
                        isDense: true,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Fermer',
                    onPressed: () => Navigator.pop(dialogContext, false),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            QuillSimpleToolbar(
              controller: controller,
              config: const QuillSimpleToolbarConfig(
                multiRowsDisplay: true,
                showFontFamily: false,
                showFontSize: false,
                showSearchButton: false,
                showSubscript: false,
                showSuperscript: false,
                showInlineCode: false,
                showCodeBlock: false,
                showColorButton: false,
                showBackgroundColorButton: false,
                showClearFormat: false,
                showLink: true,
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: QuillEditor(
                controller: controller,
                scrollController: scroll,
                focusNode: focus,
                config: const QuillEditorConfig(
                  scrollable: true,
                  expands: true,
                  placeholder: 'Écrivez votre document…',
                  padding: EdgeInsets.all(16),
                ),
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: const Text('Annuler'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    child: const Text('Ajouter'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  final delta = jsonEncode({'ops': controller.document.toDelta().toJson()});
  final name = '${title.text.trim().isEmpty ? 'document' : title.text.trim()}.quill.json';
  title.dispose();
  controller.dispose();
  scroll.dispose();
  focus.dispose();
  if (ok != true) return null;
  return LegacyMediaDraft(
    bytes: Uint8List.fromList(utf8.encode(delta)),
    name: name,
    mime: 'application/json',
    kind: 'document',
  );
}

String _kindFor(String ext) {
  if (const ['jpg', 'jpeg', 'png', 'gif', 'webp', 'heic'].contains(ext)) {
    return 'image';
  }
  if (const ['mp4', 'mov', 'webm', 'm4v'].contains(ext)) return 'video';
  if (const ['mp3', 'm4a', 'ogg', 'wav', 'aac'].contains(ext)) return 'audio';
  if (const ['pdf', 'doc', 'docx', 'txt', 'md'].contains(ext)) {
    return 'document';
  }
  return 'file';
}

String _mimeFor(String ext) => switch (ext) {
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

class _AudioCaptureDialog extends StatefulWidget {
  const _AudioCaptureDialog();

  @override
  State<_AudioCaptureDialog> createState() => _AudioCaptureDialogState();
}

class _AudioCaptureDialogState extends State<_AudioCaptureDialog> {
  final _recorder = AudioRecorder();
  Timer? _timer;
  bool _recording = false;
  bool _busy = false;
  int _seconds = 0;

  @override
  void dispose() {
    _timer?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      if (_recording) {
        _timer?.cancel();
        final url = await _recorder.stop();
        if (!mounted) return;
        setState(() => _recording = false);
        if (url == null || url.isEmpty) return;
        final response = await http.get(Uri.parse(url));
        if (response.statusCode != 200) throw Exception('Audio illisible');
        if (!mounted) return;
        Navigator.pop(
          context,
          LegacyMediaDraft(
            bytes: response.bodyBytes,
            name: 'vocal-${DateTime.now().millisecondsSinceEpoch}.m4a',
            mime: 'audio/mp4',
            kind: 'audio',
          ),
        );
        return;
      }
      if (!await _recorder.hasPermission()) {
        throw Exception('Accès au micro refusé');
      }
      AudioEncoder? encoder;
      for (final candidate in const [
        AudioEncoder.opus,
        AudioEncoder.aacLc,
        AudioEncoder.wav,
      ]) {
        if (await _recorder.isEncoderSupported(candidate)) {
          encoder = candidate;
          break;
        }
      }
      if (encoder == null) throw Exception('Aucun codec audio supporté');
      await _recorder.start(
        RecordConfig(encoder: encoder, bitRate: 48000, sampleRate: 44100),
        path: 'legacy-audio',
      );
      if (!mounted) return;
      setState(() {
        _recording = true;
        _seconds = 0;
      });
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _seconds++);
      });
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Enregistrement impossible : $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mm = (_seconds ~/ 60).toString().padLeft(2, '0');
    final ss = (_seconds % 60).toString().padLeft(2, '0');
    return AlertDialog(
      title: const Text('Enregistrer un audio'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _recording ? Icons.mic_rounded : Icons.mic_none_rounded,
            size: 44,
            color: _recording
                ? Theme.of(context).colorScheme.error
                : Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 10),
          Text(
            _recording ? '$mm:$ss' : 'Appuyez pour démarrer',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () async {
            if (_recording) {
              _timer?.cancel();
              await _recorder.stop();
            }
            if (context.mounted) Navigator.pop(context);
          },
          child: const Text('Annuler'),
        ),
        FilledButton.icon(
          onPressed: _busy ? null : _toggle,
          icon: Icon(
            _recording ? Icons.stop_rounded : Icons.fiber_manual_record,
          ),
          label: Text(_recording ? 'Arrêter' : 'Enregistrer'),
        ),
      ],
    );
  }
}
