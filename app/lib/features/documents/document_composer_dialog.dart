/// Éditeur riche en modale pour créer un document depuis le chat (D-44).
///
/// Le document est d'abord enregistré dans le cercle (table `documents`),
/// puis partagé dans la conversation via la carte liée (D-41). On ne
/// duplique jamais le contenu : le message ne porte qu'un `document_id`.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'documents_repository.dart';

/// Ouvre la modale de création d'un document pour [circleId].
///
/// Retourne `true` si un document a été créé et partagé dans le chat.
Future<bool> showDocumentComposer(
  BuildContext context,
  WidgetRef ref, {
  required String circleId,
}) async {
  final created = await showDialog<bool>(
    context: context,
    builder: (_) => _DocumentComposerDialog(circleId: circleId),
  );
  if (created == true) {
    // Le nouveau document et sa carte de chat doivent apparaître.
    ref.invalidate(circleDocumentsProvider(circleId));
  }
  return created == true;
}

class _DocumentComposerDialog extends ConsumerStatefulWidget {
  const _DocumentComposerDialog({required this.circleId});

  final String circleId;

  @override
  ConsumerState<_DocumentComposerDialog> createState() =>
      _DocumentComposerDialogState();
}

class _DocumentComposerDialogState
    extends ConsumerState<_DocumentComposerDialog> {
  final _titleController = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();
  late final QuillController _quillController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _quillController = QuillController.basic();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    _quillController.dispose();
    super.dispose();
  }

  String _serialize() {
    final delta = _quillController.document.toDelta();
    return jsonEncode({'ops': delta.toJson()});
  }

  Future<void> _publish() async {
    if (_saving) return;
    final title = _titleController.text.trim().isEmpty
        ? 'Sans titre'
        : _titleController.text.trim();
    setState(() => _saving = true);
    try {
      final repo = ref.read(documentsRepositoryProvider);
      final id = await repo.createDocument(
        circleId: widget.circleId,
        title: title,
        contentJson: _serialize(),
      );
      await repo.shareInCircleChat(id);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Création du document impossible. Réessayez.'),
        ),
      );
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final height = math.min(MediaQuery.sizeOf(context).height * 0.82, 720.0);

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: SizedBox(
          height: height,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 8, 6),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: colors.primaryContainer.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.edit_note_rounded,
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
                            'Nouveau document',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            'Il sera ajouté au cercle et partagé dans la discussion.',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Fermer',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: _saving
                          ? null
                          : () => Navigator.pop(context, false),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
                child: TextField(
                  controller: _titleController,
                  autofocus: true,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'Titre du document',
                    isDense: true,
                    prefixIcon: Icon(Icons.title_rounded),
                  ),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Container(
                color: colors.surfaceContainerLow,
                child: QuillSimpleToolbar(
                  controller: _quillController,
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
              ),
              Divider(height: 1, color: colors.outlineVariant),
              Expanded(
                child: QuillEditor(
                  controller: _quillController,
                  scrollController: _scrollController,
                  focusNode: _focusNode,
                  config: const QuillEditorConfig(
                    scrollable: true,
                    expands: true,
                    placeholder: 'Écrivez ici…',
                    padding: EdgeInsets.fromLTRB(20, 14, 20, 14),
                  ),
                ),
              ),
              Divider(height: 1, color: colors.outlineVariant),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                // `Wrap` plutôt que `Row` : sur un écran très étroit, les
                // deux boutons passent à la ligne au lieu de déborder.
                child: Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    TextButton(
                      onPressed: _saving
                          ? null
                          : () => Navigator.pop(context, false),
                      child: const Text('Annuler'),
                    ),
                    FilledButton.icon(
                      onPressed: _saving ? null : _publish,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                      ),
                      icon: _saving
                          ? const SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.send_rounded, size: 18),
                      label: Text(_saving ? 'Publication…' : 'Publier'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
