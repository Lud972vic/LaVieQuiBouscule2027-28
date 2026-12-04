/// Éditeur riche en modale : création et modification d'un document.
///
/// - `showDocumentComposer` : crée un document depuis le chat puis le
///   partage dans la discussion (D-44).
/// - `showDocumentEditor` : modifie un document existant, notamment
///   depuis l'aperçu en modale du chat ou de la liste des cercles.
///
/// Le contenu est stocké en Delta Quill JSONB ; le message du chat ne
/// porte qu'un `document_id` (D-41), jamais une copie.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import 'documents_repository.dart';

/// Ouvre la modale de création d'un document pour [circleId].
///
/// Retourne `true` si un document a été créé (et partagé dans le chat).
Future<bool> showDocumentComposer(
  BuildContext context,
  WidgetRef ref, {
  required String circleId,
}) {
  return _showEditor(
    context,
    ref,
    circleId: circleId,
    shareAfterCreate: true,
  );
}

/// Ouvre la modale de modification d'un document existant.
Future<bool> showDocumentEditor(
  BuildContext context,
  WidgetRef ref, {
  required String circleId,
  required String documentId,
}) {
  return _showEditor(
    context,
    ref,
    circleId: circleId,
    documentId: documentId,
  );
}

Future<bool> _showEditor(
  BuildContext context,
  WidgetRef ref, {
  required String circleId,
  String? documentId,
  bool shareAfterCreate = false,
}) async {
  final saved = await showDialog<bool>(
    context: context,
    builder: (_) => _DocumentEditorDialog(
      circleId: circleId,
      documentId: documentId,
      shareAfterCreate: shareAfterCreate,
    ),
  );
  if (saved == true) {
    ref.invalidate(circleDocumentsProvider(circleId));
    if (documentId != null) {
      ref.invalidate(familyDocumentProvider(documentId));
    }
  }
  return saved == true;
}

class _DocumentEditorDialog extends ConsumerStatefulWidget {
  const _DocumentEditorDialog({
    required this.circleId,
    this.documentId,
    this.shareAfterCreate = false,
  });

  final String circleId;
  final String? documentId;
  final bool shareAfterCreate;

  @override
  ConsumerState<_DocumentEditorDialog> createState() =>
      _DocumentEditorDialogState();
}

class _DocumentEditorDialogState
    extends ConsumerState<_DocumentEditorDialog> {
  final _titleController = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();
  late QuillController _quillController;
  late String? _documentId;
  late bool _loading;
  bool _saving = false;

  bool get _editing => widget.documentId != null;

  @override
  void initState() {
    super.initState();
    _quillController = QuillController.basic();
    _documentId = widget.documentId;
    _loading = _editing;
    if (_editing) _load();
  }

  Future<void> _load() async {
    try {
      final document = await ref
          .read(documentsRepositoryProvider)
          .fetchDocument(widget.documentId!);
      if (!mounted) return;
      _titleController.text = document.title;
      _quillController.dispose();
      _quillController = QuillController(
        document: document.deltaOps.isEmpty
            ? Document()
            : Document.fromJson(document.deltaOps),
        selection: const TextSelection.collapsed(offset: 0),
        readOnly: false,
      );
      setState(() => _loading = false);
    } catch (error) {
      debugPrint('load document failed: $error');
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context, false);
      messenger.showSnackBar(
        const SnackBar(content: Text('Impossible de charger ce document.')),
      );
    }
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

  Future<void> _save() async {
    if (_saving || _loading) return;
    final typedTitle = _titleController.text.trim();
    final bodyText = _quillController.document.toPlainText().trim();
    // Titre facultatif : à défaut, la première ligne du texte sert de titre.
    final title = typedTitle.isNotEmpty ? typedTitle : _autoTitle(bodyText);

    final messenger = ScaffoldMessenger.of(context);
    if (title.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Ajoutez un titre ou un peu de texte avant d’enregistrer.'),
        ),
      );
      return;
    }

    final repo = ref.read(documentsRepositoryProvider);
    setState(() => _saving = true);

    // Modification d'un document existant.
    if (_documentId != null) {
      try {
        await repo.updateDocument(
          documentId: _documentId!,
          title: title,
          contentJson: _serialize(),
        );
        if (!mounted) return;
        Navigator.pop(context, true);
      } catch (error) {
        debugPrint('updateDocument failed: $error');
        if (!mounted) return;
        messenger.showSnackBar(
          SnackBar(content: Text(_errorMessage('Enregistrement', error))),
        );
        setState(() => _saving = false);
      }
      return;
    }

    // Création d'un nouveau document.
    final String id;
    try {
      id = await repo.createDocument(
        circleId: widget.circleId,
        title: title,
        contentJson: _serialize(),
      );
      _documentId = id;
    } catch (error) {
      debugPrint('createDocument failed: $error');
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(_errorMessage('Création', error))),
      );
      setState(() => _saving = false);
      return;
    }

    // Partage dans le chat : si seul le partage échoue, le document reste
    // enregistré dans le cercle.
    if (widget.shareAfterCreate) {
      try {
        await repo.shareInCircleChat(id);
      } catch (error) {
        debugPrint('shareInCircleChat failed: $error');
        if (!mounted) return;
        Navigator.pop(context, true);
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Document enregistré dans le cercle, mais partage dans le chat '
              'impossible.',
            ),
          ),
        );
        return;
      }
    }

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  /// Première ligne du texte, coupée à 60 caractères, comme titre de repli.
  String _autoTitle(String text) {
    if (text.isEmpty) return '';
    final first = text.split('\n').first.trim();
    return first.length > 60 ? '${first.substring(0, 60)}…' : first;
  }

  String _errorMessage(String action, Object error) {
    final detail = error is PostgrestException ? error.message : null;
    return detail == null || detail.isEmpty
        ? '$action du document impossible. Réessayez.'
        : '$action impossible : $detail';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final height = math.min(MediaQuery.sizeOf(context).height * 0.82, 720.0);
    final actionLabel = _editing
        ? 'Enregistrer'
        : widget.shareAfterCreate
            ? 'Publier'
            : 'Créer';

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
                        _editing
                            ? Icons.edit_outlined
                            : Icons.edit_note_rounded,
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
                            _editing
                                ? 'Modifier le document'
                                : 'Nouveau document',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            _editing
                                ? 'Les modifications sont enregistrées dans le cercle.'
                                : widget.shareAfterCreate
                                    ? 'Il sera ajouté au cercle et partagé dans la discussion.'
                                    : 'Il sera ajouté aux documents du cercle.',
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
                  autofocus: !_editing,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'Titre du document (facultatif)',
                    isDense: true,
                    prefixIcon: Icon(Icons.title_rounded),
                  ),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (_loading)
                const Expanded(
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...[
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
              ],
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
                      onPressed: _saving || _loading ? null : _save,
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
                          : Icon(
                              _editing
                                  ? Icons.check_rounded
                                  : Icons.send_rounded,
                              size: 18,
                            ),
                      label: Text(
                        _saving
                            ? 'Enregistrement…'
                            : actionLabel,
                      ),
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
