import 'dart:convert';

import 'package:file_saver/file_saver.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ui/brand.dart';
import 'documents_repository.dart';
import 'quill_pdf.dart';

/// Éditeur de document familial (texte riche via flutter_quill).
///
/// Route : `/documents/:documentId` — `documentId == 'new'` crée un
/// document dans [circleId] ; sinon charge et met à jour l'existant.
/// Le contenu est sérialisé en JSON Delta (`{"ops":[...]}`) avant
/// d'être stocké en JSONB.
class DocumentEditorScreen extends ConsumerStatefulWidget {
  const DocumentEditorScreen({
    super.key,
    required this.circleId,
    required this.documentId,
  });

  final String circleId;
  final String documentId;

  bool get isNew => documentId == 'new';

  @override
  ConsumerState<DocumentEditorScreen> createState() =>
      _DocumentEditorScreenState();
}

class _DocumentEditorScreenState
    extends ConsumerState<DocumentEditorScreen> {
  final _titleController = TextEditingController();
  final _scrollController = ScrollController();
  final _focusNode = FocusNode();
  late QuillController _quillController;
  bool _saving = false;
  bool _loading = true;

  /// Id réel du document. `null` tant qu'un nouveau document n'a pas été
  /// enregistré ; après une première sauvegarde, les suivantes mettent à
  /// jour la même ligne au lieu d'en créer une nouvelle.
  String? _documentId;

  @override
  void initState() {
    super.initState();
    _quillController = QuillController.basic();
    _documentId = widget.isNew ? null : widget.documentId;
    if (_documentId == null) {
      _loading = false;
    } else {
      _loadDocument();
    }
  }

  Future<void> _loadDocument() async {
    try {
      final doc = await ref
          .read(documentsRepositoryProvider)
          .fetchDocument(_documentId!);
      if (!mounted) return;
      _titleController.text = doc.title;
      // Charge le Delta stocké dans un nouveau contrôleur (l'ancien,
      // encore vide, est détruit — l'éditeur n'est pas encore affiché
      // car `_loading` vaut true).
      // `FamilyDocument.deltaOps` extrait la LISTE des ops attendue par
      // `Document.fromJson` (et non la map `{"ops": [...]}` stockée).
      _quillController.dispose();
      _quillController = QuillController(
        document: doc.deltaOps.isEmpty
            ? Document()
            : Document.fromJson(doc.deltaOps),
        selection: const TextSelection.collapsed(offset: 0),
        readOnly: false,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Document introuvable.')),
        );
        _leave();
      }
      return;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Ferme l'éditeur sans supposer qu'une page existe en dessous.
  ///
  /// Sur le web, l'écran peut être ouvert directement par URL : `pop()`
  /// échouerait alors (rien à dépiler) et le bouton Enregistrer semblerait
  /// cassé après une sauvegarde pourtant réussie.
  void _leave() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      context.go('/circles/${widget.circleId}/documents');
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

  /// Enregistre le document et retourne son id, ou `null` en cas d'échec.
  ///
  /// Un nouveau document reçoit son id à la première sauvegarde ; l'état
  /// `_documentId` évite qu'un second enregistrement crée un doublon.
  Future<String?> _persist() async {
    if (_saving) return null;
    final title = _titleController.text.trim().isEmpty
        ? 'Sans titre'
        : _titleController.text.trim();
    setState(() => _saving = true);
    try {
      final repo = ref.read(documentsRepositoryProvider);
      final String id;
      if (_documentId == null) {
        id = await repo.createDocument(
          circleId: widget.circleId,
          title: title,
          contentJson: _serialize(),
        );
        _documentId = id;
      } else {
        id = _documentId!;
        await repo.updateDocument(
          documentId: id,
          title: title,
          contentJson: _serialize(),
        );
      }
      ref.invalidate(circleDocumentsProvider(widget.circleId));
      return id;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Enregistrement impossible.')));
      }
      return null;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _save() async {
    final id = await _persist();
    if (id != null && mounted) _leave();
  }

  /// Enregistre d'abord les dernières modifications, puis publie une carte
  /// du document dans le chat du cercle (décision D-41).
  Future<void> _share() async {
    final id = await _persist();
    if (id == null || !mounted) return;
    try {
      await ref.read(documentsRepositoryProvider).shareInCircleChat(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Document partagé dans le chat du cercle.'),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Partage dans le chat impossible.')),
        );
      }
    }
  }

  Future<void> _delete() async {
    final documentId = _documentId;
    if (documentId == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le document ?'),
        content: Text(
          '« ${_titleController.text.trim().isEmpty ? 'Sans titre' : _titleController.text.trim()} » sera définitivement supprimé pour tous les membres du cercle.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref
          .read(documentsRepositoryProvider)
          .deleteDocument(documentId);
      ref.invalidate(circleDocumentsProvider(widget.circleId));
      if (mounted) _leave();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Suppression impossible.')));
      }
    }
  }

  Future<void> _exportPdf() async {
    final title = _titleController.text.trim().isEmpty
        ? 'Document'
        : _titleController.text.trim();
    try {
      final source = jsonEncode(_quillController.document.toDelta().toJson());
      final pdf = await tryQuillJsonToPdf(source, title: title);
      if (pdf == null) {
        throw const FormatException('Delta invalide');
      }
      await FileSaver.instance.saveFile(
        name: title
            .replaceAll(RegExp(r'[\\/:*?"<>|]'), '')
            .replaceAll(' ', '_'),
        bytes: pdf,
        fileExtension: 'pdf',
        mimeType: MimeType.pdf,
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Export PDF impossible.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: SoftBackButton(
            fallbackLocation: '/circles/${widget.circleId}/documents',
          ),
        ),
        leadingWidth: 64,
        title: Text(
          _documentId == null ? 'Nouveau document' : 'Modifier le document',
        ),
        actions: [
          IconButton(
            tooltip: 'Télécharger en PDF',
            onPressed: _saving || _loading ? null : _exportPdf,
            icon: const Icon(Icons.picture_as_pdf_outlined),
          ),
          IconButton(
            tooltip: 'Partager dans le chat du cercle',
            onPressed: _saving || _loading ? null : _share,
            icon: const Icon(Icons.forum_outlined),
          ),
          if (_documentId != null)
            IconButton(
              tooltip: 'Supprimer le document',
              onPressed: _delete,
              icon: Icon(
                Icons.delete_outline_rounded,
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.tonalIcon(
              onPressed: _saving || _loading ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_rounded, size: 18),
              label: const Text('Enregistrer'),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Titre du document.
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
                  child: TextField(
                    controller: _titleController,
                    textInputAction: TextInputAction.done,
                    decoration: const InputDecoration(
                      hintText: 'Titre du document',
                      isDense: true,
                    ),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                // Barre d'outils Quill.
                Container(
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  child: QuillSimpleToolbar(
                    controller: _quillController,
                    config: const QuillSimpleToolbarConfig(
                      showFontFamily: false,
                      showFontSize: false,
                      showSearchButton: false,
                      showSubscript: false,
                      showSuperscript: false,
                      showInlineCode: false,
                      showCodeBlock: false,
                      showColorButton: false,
                      showBackgroundColorButton: false,
                      showLink: true,
                    ),
                  ),
                ),
                const Divider(height: 1),
                // Zone d'édition.
                Expanded(
                  child: AppBackground(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: QuillEditor(
                        controller: _quillController,
                        scrollController: _scrollController,
                        focusNode: _focusNode,
                        config: const QuillEditorConfig(
                          placeholder: 'Écrivez ici…',
                          padding: EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
