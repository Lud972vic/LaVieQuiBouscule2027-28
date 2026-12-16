/// Génération d'un PDF à partir d'un document Quill (Delta JSON).
///
/// Le Delta est d'abord converti en Markdown (voir `quill_markdown.dart`),
/// puis mis en page avec le package `pdf`. L'utilisateur obtient un
/// document lisible et imprimable au lieu d'un JSON technique.
///
/// ⚠️ Les couleurs et alignements Quill ne sont pas repris ; les titres,
/// le gras, l'italique, les listes, les citations et les liens le sont.
library;

import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'pdf_text.dart';
import 'quill_markdown.dart';

/// Convertit un Delta JSON en PDF. Retourne `null` si le JSON est invalide.
Future<Uint8List?> tryQuillJsonToPdf(
  String source, {
  String? title,
}) async {
  final markdown = tryQuillJsonToMarkdown(source);
  if (markdown == null) return null;

  final theme = pw.ThemeData.withFont(
    base: pw.Font.ttf(
      await rootBundle.load('assets/fonts/Lato-Regular.ttf'),
    ),
    bold: pw.Font.ttf(
      await rootBundle.load('assets/fonts/Lato-Bold.ttf'),
    ),
    italic: pw.Font.ttf(
      await rootBundle.load('assets/fonts/Lato-Italic.ttf'),
    ),
    boldItalic: pw.Font.ttf(
      await rootBundle.load('assets/fonts/Lato-BoldItalic.ttf'),
    ),
  );

  final document = pw.Document(
    title: title,
    author: 'La vie qui bouscule',
    creator: 'La vie qui bouscule',
    theme: theme,
  );

  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(48, 48, 48, 56),
      footer: (context) => pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          '${context.pageNumber} / ${context.pagesCount}',
          style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey500),
        ),
      ),
      build: (_) => _buildBlocks(markdown),
    ),
  );

  return document.save();
}

List<pw.Widget> _buildBlocks(String markdown) {
  final lines = markdown.split('\n');
  final widgets = <pw.Widget>[];

  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    if (line.trim().isEmpty) {
      widgets.add(pw.SizedBox(height: 8));
      continue;
    }

    if (line.startsWith('    ')) {
      final code = <String>[];
      while (i < lines.length && lines[i].startsWith('    ')) {
        code.add(lines[i].substring(4));
        i++;
      }
      i--;
      widgets.add(
        pw.Container(
          width: double.infinity,
          color: PdfColors.grey100,
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(
            pdfSafe(code.join('\n')),
            style: pw.TextStyle(font: pw.Font.courier(), fontSize: 9),
          ),
        ),
      );
      widgets.add(pw.SizedBox(height: 8));
      continue;
    }

    final header = RegExp(r'^(#{1,6})\s+(.*)$').firstMatch(line);
    if (header != null) {
      final level = header.group(1)!.length;
      final size = switch (level) {
        1 => 24.0,
        2 => 19.0,
        3 => 16.0,
        _ => 13.0,
      };
      widgets.add(
        pw.Padding(
          padding: pw.EdgeInsets.only(top: level == 1 ? 6 : 12, bottom: 4),
          child: _rich(
            header.group(2)!,
            pw.TextStyle(fontSize: size, fontWeight: pw.FontWeight.bold),
          ),
        ),
      );
      continue;
    }

    final quote = RegExp(r'^\s*>\s?(.*)$').firstMatch(line);
    if (quote != null) {
      widgets.add(
        pw.Container(
          decoration: const pw.BoxDecoration(
            border: pw.Border(
              left: pw.BorderSide(color: PdfColors.grey400, width: 3),
            ),
          ),
          padding: const pw.EdgeInsets.only(left: 10, top: 3, bottom: 3),
          child: _rich(
            quote.group(1)!,
            pw.TextStyle(
              fontSize: 10,
              fontStyle: pw.FontStyle.italic,
              color: PdfColors.grey700,
            ),
          ),
        ),
      );
      widgets.add(pw.SizedBox(height: 6));
      continue;
    }

    final bullet = RegExp(r'^(\s*)[-*]\s+(.*)$').firstMatch(line);
    if (bullet != null) {
      final indent = bullet.group(1)!.length;
      widgets.add(
        pw.Padding(
          padding: pw.EdgeInsets.only(left: indent * 10.0, bottom: 3),
          child: _listRow('•', bullet.group(2)!),
        ),
      );
      continue;
    }

    final ordered = RegExp(r'^(\s*)(\d+)\.\s+(.*)$').firstMatch(line);
    if (ordered != null) {
      final indent = ordered.group(1)!.length;
      widgets.add(
        pw.Padding(
          padding: pw.EdgeInsets.only(left: indent * 10.0, bottom: 3),
          child: _listRow('${ordered.group(2)}.', ordered.group(3)!),
        ),
      );
      continue;
    }

    widgets.add(
      pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 5),
        child: _rich(line, const pw.TextStyle(fontSize: 11)),
      ),
    );
  }

  return widgets;
}

pw.Widget _listRow(String marker, String text) {
  return pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.SizedBox(
        width: 18,
        child: pw.Text(
          marker,
          style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700),
        ),
      ),
      pw.Expanded(
        child: _rich(text, const pw.TextStyle(fontSize: 11)),
      ),
    ],
  );
}

pw.Widget _rich(String text, pw.TextStyle style) {
  return pw.RichText(
    text: pw.TextSpan(
      style: style,
      children: _inlineSpans(pdfSafe(text)),
    ),
  );
}

final _inlinePattern = RegExp(
  r'(\*\*[^*]+\*\*|\*[^*]+\*|~~[^~]+~~|<u>[^<]+</u>|\[[^\]]+\]\([^)]+\)|`[^`]+`)',
);

List<pw.InlineSpan> _inlineSpans(String text) {
  final spans = <pw.InlineSpan>[];
  var index = 0;

  for (final match in _inlinePattern.allMatches(text)) {
    if (match.start > index) {
      spans.add(pw.TextSpan(text: _unescape(text.substring(index, match.start))));
    }
    final token = match.group(0)!;
    spans.add(_styledToken(token));
    index = match.end;
  }
  if (index < text.length) {
    spans.add(pw.TextSpan(text: _unescape(text.substring(index))));
  }
  return spans;
}

pw.InlineSpan _styledToken(String token) {
  if (token.startsWith('**')) {
    return pw.TextSpan(
      text: _unescape(token.substring(2, token.length - 2)),
      style: const pw.TextStyle(fontWeight: pw.FontWeight.bold),
    );
  }
  if (token.startsWith('~~')) {
    return pw.TextSpan(
      text: _unescape(token.substring(2, token.length - 2)),
      style: const pw.TextStyle(decoration: pw.TextDecoration.lineThrough),
    );
  }
  if (token.startsWith('<u>')) {
    return pw.TextSpan(
      text: _unescape(token.substring(3, token.length - 4)),
      style: const pw.TextStyle(decoration: pw.TextDecoration.underline),
    );
  }
  if (token.startsWith('[')) {
    final link = RegExp(r'^\[([^\]]+)\]\(([^)]+)\)$').firstMatch(token);
    if (link != null) {
      return pw.TextSpan(
        text: '${_unescape(link.group(1)!)} (${link.group(2)})',
        style: const pw.TextStyle(
          color: PdfColors.blue800,
          decoration: pw.TextDecoration.underline,
        ),
      );
    }
  }
  if (token.startsWith('`')) {
    return pw.TextSpan(
      text: token.substring(1, token.length - 1),
      style: pw.TextStyle(font: pw.Font.courier(), fontSize: 9),
    );
  }
  return pw.TextSpan(
    text: _unescape(token.substring(1, token.length - 1)),
    style: const pw.TextStyle(fontStyle: pw.FontStyle.italic),
  );
}

String _unescape(String text) {
  return text.replaceAllMapped(
    RegExp(r'\\([\\`*_\[\]])'),
    (match) => match[1]!,
  );
}
