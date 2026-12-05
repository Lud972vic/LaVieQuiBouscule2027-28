/// Conversion d'un document Quill (Delta JSON) vers Markdown.
///
/// Les pièces jointes « document » de « Mes mots pour demain » sont
/// stockées en Delta JSON pour rester éditables. À l'export, on les
/// convertit en Markdown lisible : titres, gras, italique, listes,
/// citations, liens et blocs de code.
///
/// ⚠️ Markdown ne représente pas la couleur, l'alignement ni la taille
/// de police : ces attributs sont volontairement ignorés.
library;

import 'dart:convert';

/// Convertit une chaîne JSON (`{"ops":[...]}` ou liste brute) en Markdown.
/// Retourne `null` si le JSON n'est pas un Delta valide.
String? tryQuillJsonToMarkdown(String source) {
  try {
    final decoded = jsonDecode(source);
    final ops = decoded is Map<String, dynamic> ? decoded['ops'] : decoded;
    if (ops is! List) return null;
    return quillDeltaToMarkdown(ops);
  } on FormatException {
    return null;
  }
}

/// Convertit une liste d'opérations Delta Quill en Markdown.
String quillDeltaToMarkdown(List<dynamic> ops) {
  final lines = <_MdLine>[];
  var current = _MdLine();

  for (final raw in ops) {
    if (raw is! Map) continue;
    final insert = raw['insert'];
    final attributes = (raw['attributes'] as Map?)?.cast<String, dynamic>() ??
        const <String, dynamic>{};

    if (insert is String) {
      final parts = insert.split('\n');
      for (var i = 0; i < parts.length; i++) {
        if (parts[i].isNotEmpty) current.add(parts[i], attributes);
        if (i < parts.length - 1) {
          current.block = attributes;
          lines.add(current);
          current = _MdLine();
        }
      }
    } else if (insert is Map) {
      final image = insert['image'];
      final video = insert['video'];
      if (image is String) {
        current.add('![image]($image)', const {});
      } else if (video is String) {
        current.add('[Vidéo]($video)', const {});
      } else {
        current.add('[embed]', const {});
      }
    }
  }
  if (!current.isEmpty) lines.add(current);

  return lines.map(_renderLine).join('\n');
}

class _MdLine {
  final StringBuffer _buffer = StringBuffer();
  Map<String, dynamic> block = const {};

  bool get isEmpty => _buffer.isEmpty;

  void add(String text, Map<String, dynamic> attributes) {
    _buffer.write(_inline(text, attributes));
  }

  @override
  String toString() => _buffer.toString();
}

String _inline(String text, Map<String, dynamic> attributes) {
  if (text.trim().isEmpty) return text;
  if (attributes['code'] == true) {
    final ticks = text.contains('`') ? '``' : '`';
    return '$ticks$text$ticks';
  }

  var out = _escape(text);
  if (attributes['bold'] == true) out = '**$out**';
  if (attributes['italic'] == true) out = '*$out*';
  if (attributes['strike'] == true) out = '~~$out~~';
  if (attributes['underline'] == true) out = '<u>$out</u>';

  final link = attributes['link'];
  if (link is String && link.isNotEmpty) out = '[$out]($link)';
  return out;
}

String _escape(String text) {
  return text.replaceAllMapped(
    RegExp(r'([\\`*_\[\]])'),
    (match) => '\\${match[1]}',
  );
}

String _renderLine(_MdLine line) {
  final text = line.toString();
  final attributes = line.block;
  if (text.trim().isEmpty && attributes.isEmpty) return '';

  final indent = (attributes['indent'] as num?)?.toInt() ?? 0;
  final prefix = '  ' * indent;

  if (attributes['code-block'] != null) {
    return '    $prefix$text';
  }
  if (attributes['blockquote'] == true) {
    return '$prefix> $text';
  }
  final header = attributes['header'];
  if (header is num) {
    return '$prefix${'#' * header.toInt()} $text';
  }
  return switch (attributes['list']) {
    'bullet' => '$prefix- $text',
    'ordered' => '${prefix}1. $text',
    'checked' => '$prefix- [x] $text',
    'unchecked' => '$prefix- [ ] $text',
    _ => '$prefix$text',
  };
}
