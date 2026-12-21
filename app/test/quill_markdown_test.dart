/// Vérifie la conversion des documents Quill (Delta JSON) en Markdown.
///
/// Les pièces jointes doivent être téléchargées en `.md` lisible, pas en
/// JSON brut, tout en conservant titres, gras, italique, listes et liens.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lavie_quibouscule/features/documents/quill_markdown.dart';
import 'package:lavie_quibouscule/features/transmission/legacy_document_export.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Delta Quill converti en Markdown avec mise en forme', () {
    final source = jsonEncode({
      'ops': [
        {'insert': 'Titre'},
        {
          'insert': '\n',
          'attributes': {'header': 1},
        },
        {'insert': 'Un '},
        {
          'insert': 'mot',
          'attributes': {'bold': true},
        },
        {'insert': ' et '},
        {
          'insert': 'italique',
          'attributes': {'italic': true},
        },
        {'insert': '.'},
        {'insert': '\n'},
        {'insert': 'élément'},
        {
          'insert': '\n',
          'attributes': {'list': 'bullet'},
        },
        {'insert': 'premier'},
        {
          'insert': '\n',
          'attributes': {'list': 'ordered'},
        },
        {'insert': 'citation'},
        {
          'insert': '\n',
          'attributes': {'blockquote': true},
        },
        {
          'insert': 'lien',
          'attributes': {'link': 'https://example.com'},
        },
        {'insert': '\n'},
      ],
    });

    final markdown = tryQuillJsonToMarkdown(source);

    expect(markdown, isNotNull);
    expect(markdown, contains('# Titre'));
    expect(markdown, contains('Un **mot** et *italique*.'));
    expect(markdown, contains('- élément'));
    expect(markdown, contains('1. premier'));
    expect(markdown, contains('> citation'));
    expect(markdown, contains('[lien](https://example.com)'));
  });

  test('un document Quill est exporté en .md', () {
    final bytes = Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          'ops': [
            {'insert': 'Bonjour'},
            {'insert': '\n'},
          ],
        }),
      ),
    );

    final exported = LegacyDocumentExport.toMarkdown(
      bytes: bytes,
      fileName: 'ma lettre.quill.json',
      kind: 'document',
    );

    expect(exported, isNotNull);
    expect(exported!.fileName, 'ma lettre.md');
    expect(exported.mimeType, 'text/markdown');
    expect(utf8.decode(exported.bytes), 'Bonjour');
  });

  test('un document Quill est exporté en PDF', () async {
    final bytes = Uint8List.fromList(
      utf8.encode(
        jsonEncode({
          'ops': [
            {'insert': 'Bonjour'},
            {
              'insert': '\n',
              'attributes': {'header': 1},
            },
            {'insert': 'Un '},
            {
              'insert': 'mot',
              'attributes': {'bold': true},
            },
            {'insert': '\n'},
          ],
        }),
      ),
    );

    final exported = await LegacyDocumentExport.toPdf(
      bytes: bytes,
      fileName: 'ma lettre.quill.json',
      kind: 'document',
    );

    expect(exported, isNotNull);
    expect(exported!.fileName, 'ma lettre.pdf');
    expect(exported.mimeType, 'application/pdf');
    expect(exported.bytes.length, greaterThan(4));
    expect(utf8.decode(exported.bytes.sublist(0, 4)), '%PDF');
  });

  test('un fichier non Quill reste inchangé', () {
    final exported = LegacyDocumentExport.toMarkdown(
      bytes: Uint8List.fromList(utf8.encode('hello')),
      fileName: 'notes.txt',
      kind: 'document',
    );
    expect(exported, isNull);
  });
}
