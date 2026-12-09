/// Aperçu en lecture seule d'un document familial, dans une modale.
///
/// Utilisé depuis la liste des cercles et depuis les cartes du chat (D-44).
/// « Ouvrir dans l'éditeur » ouvre l'édition **dans une autre modale**,
/// sans changer de page.
library;

import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../ai/tts_button.dart';
import 'documents_repository.dart';

/// Ouvre la modale d'aperçu d'un [document] déjà chargé.
///
/// [onEdit] est appelé après la fermeture de l'aperçu ; l'appelant y ouvre
/// l'éditeur en modale (`showDocumentEditor`).
Future<void> showDocumentPreview(
  BuildContext context,
  FamilyDocument document, {
  VoidCallback? onEdit,
}) {
  return _showPreviewDialog(
    context,
    _DocumentPreview(document: document, onEdit: onEdit),
  );
}

/// Ouvre l'aperçu d'un document à partir de son identifiant.
///
/// Utilisé par les cartes du chat : le message ne porte que l'id, le titre
/// et le cercle. On charge le contenu à la demande, avec un état de
/// chargement et une erreur lisible dans la modale.
Future<void> showDocumentPreviewById(
  BuildContext context,
  String documentId, {
  VoidCallback? onEdit,
}) {
  return _showPreviewDialog(
    context,
    Consumer(
      builder: (context, ref, _) {
        final document = ref.watch(familyDocumentProvider(documentId));
        return document.when(
          loading: () => const SizedBox(
            height: 280,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => const _PreviewError(
            message: 'Impossible de charger ce document.',
          ),
          data: (value) => _DocumentPreview(document: value, onEdit: onEdit),
        );
      },
    ),
  );
}

Future<void> _showPreviewDialog(BuildContext context, Widget child) {
  return showDialog<void>(
    context: context,
    builder: (_) => Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: child,
    ),
  );
}

/// Message d'erreur compact affiché dans la modale.
class _PreviewError extends StatelessWidget {
  const _PreviewError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.description_outlined,
              size: 44,
              color: colors.error,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Fermer'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DocumentPreview extends StatefulWidget {
  const _DocumentPreview({required this.document, this.onEdit});

  final FamilyDocument document;
  final VoidCallback? onEdit;

  @override
  State<_DocumentPreview> createState() => _DocumentPreviewState();
}

class _DocumentPreviewState extends State<_DocumentPreview> {
  late final QuillController _controller;
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    final ops = widget.document.deltaOps;
    _controller = QuillController(
      document: ops.isEmpty ? Document() : Document.fromJson(ops),
      selection: const TextSelection.collapsed(offset: 0),
      readOnly: true,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String get _updatedLabel {
    final d = widget.document.updatedAt.toLocal();
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return 'Modifié le ${d.day}/${d.month}/${d.year} à $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final height = (MediaQuery.sizeOf(context).height * 0.72).clamp(
      320.0,
      620.0,
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: SizedBox(
        height: height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 8, 10),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.auto_stories_outlined,
                      size: 20,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.document.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _updatedLabel,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Fermer',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: colors.outlineVariant),
            Expanded(
              child: QuillEditor(
                controller: _controller,
                scrollController: _scrollController,
                focusNode: _focusNode,
                config: const QuillEditorConfig(
                  scrollable: true,
                  showCursor: false,
                  enableInteractiveSelection: true,
                  padding: EdgeInsets.fromLTRB(22, 18, 22, 18),
                  placeholder: 'Ce document est encore vide.',
                ),
              ),
            ),
            Divider(height: 1, color: colors.outlineVariant),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              // `Wrap` : les deux boutons passent à la ligne sur écran étroit.
              child: Wrap(
                alignment: WrapAlignment.end,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  TtsButton(
                    text: _controller.document.toPlainText(),
                    label: 'Écouter',
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Fermer'),
                  ),
                  if (widget.onEdit != null)
                    FilledButton.tonalIcon(
                      onPressed: () {
                        final edit = widget.onEdit!;
                        Navigator.pop(context);
                        // L'édition s'ouvre dans une AUTRE modale, une fois
                        // l'aperçu refermé : pas de changement de page.
                        WidgetsBinding.instance.addPostFrameCallback(
                          (_) => edit(),
                        );
                      },
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 42),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Modifier'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
