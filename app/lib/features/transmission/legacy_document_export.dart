/// Export des pièces jointes « document Quill » en Markdown.
///
/// Le contenu reste stocké en Delta JSON (chiffré) pour l'édition et
/// l'aperçu. Au téléchargement, on le convertit en `.md` afin que
/// l'utilisateur n'ait pas un fichier JSON brut.
library;

import 'dart:convert';
import 'dart:typed_data';

import '../documents/quill_markdown.dart';
import '../documents/quill_pdf.dart';

class LegacyDocumentExport {
  const LegacyDocumentExport._();

  static const _suffix = '.quill.json';

  static bool isQuillDocument(String kind, String fileName) {
    return kind == 'document' && fileName.toLowerCase().endsWith(_suffix);
  }

  /// Nom lisible affiché dans l'interface (sans le suffixe interne).
  static String displayName(String kind, String fileName) {
    if (!isQuillDocument(kind, fileName)) return fileName;
    return '${fileName.substring(0, fileName.length - _suffix.length)}.pdf';
  }

  /// Convertit le document en PDF. Retourne `null` si ce n'est pas un
  /// document Quill ou si le JSON est illisible.
  static Future<
    ({Uint8List bytes, String fileName, String mimeType})?
  > toPdf({
    required Uint8List bytes,
    required String fileName,
    required String kind,
  }) async {
    if (!isQuillDocument(kind, fileName)) return null;
    final base = fileName.substring(0, fileName.length - _suffix.length);
    final pdf = await tryQuillJsonToPdf(
      utf8.decode(bytes, allowMalformed: true),
      title: base,
    );
    if (pdf == null) return null;
    return (
      bytes: pdf,
      fileName: '$base.pdf',
      mimeType: 'application/pdf',
    );
  }

  /// Convertit le document en Markdown. Retourne `null` si ce n'est pas
  /// un document Quill ou si le JSON est illisible.
  static ({Uint8List bytes, String fileName, String mimeType})? toMarkdown({
    required Uint8List bytes,
    required String fileName,
    required String kind,
  }) {
    if (!isQuillDocument(kind, fileName)) return null;
    final markdown = tryQuillJsonToMarkdown(
      utf8.decode(bytes, allowMalformed: true),
    );
    if (markdown == null) return null;
    final base = fileName.substring(0, fileName.length - _suffix.length);
    return (
      bytes: Uint8List.fromList(utf8.encode(markdown)),
      fileName: '$base.md',
      mimeType: 'text/markdown',
    );
  }
}
