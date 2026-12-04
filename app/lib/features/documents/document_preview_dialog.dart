/// Aperçu en lecture seule d'un document familial, dans une modale.
///
/// Utilisé depuis la liste des cercles (D-44) : chaque cercle affiche ses
/// documents récents et un appui ouvre cet aperçu sans quitter la page.
/// Le bouton « Ouvrir dans l'éditeur » bascule vers l'écran complet.
library;

import 'package:flutter_quill/flutter_quill.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'documents_repository.dart';

/// Ouvre la modale d'aperçu d'un [document].
Future<void> showDocumentPreview(
  BuildContext context,
  FamilyDocument document,
) {
  return showDialog<void>(
    context: context,
    builder: (_) => Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
      child: _DocumentPreview(document: document),
    ),
  );
}

class _DocumentPreview extends StatefulWidget {
  const _DocumentPreview({required this.document});

  final FamilyDocument document;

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
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Fermer'),
                  ),
                  FilledButton.tonalIcon(
                    onPressed: () {
                      // On garde le routeur avant de fermer : après le pop,
                      // le contexte de la modale n'est plus utilisable.
                      final router = GoRouter.of(context);
                      Navigator.pop(context);
                      router.push(
                        '/circles/${widget.document.circleId}/documents/'
                        '${widget.document.id}',
                      );
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Ouvrir dans l’éditeur'),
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
