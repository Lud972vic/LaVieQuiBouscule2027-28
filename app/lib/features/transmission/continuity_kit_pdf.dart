/// Génération des deux PDF du kit de continuité (D-38 / D-54).
///
/// Chaque PDF contient une part de 32 octets de la clé des messages
/// différés. Les deux parts se combinent par XOR. La plateforme ne
/// conserve pas les parts : elles ne vivent que dans ces PDF.
library;

import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../documents/pdf_text.dart';

Future<Uint8List> buildContinuityKitPdf({
  required String ownerName,
  required String contactName,
  required String otherContactName,
  required String partLabel,
  required String shareBase64,
  required int version,
  required DateTime createdAt,
}) async {
  final document = pw.Document(
    title: 'Kit de continuité - part $partLabel',
    author: 'La vie qui bouscule',
    creator: 'La vie qui bouscule',
  );
  final date =
      '${createdAt.day.toString().padLeft(2, '0')}/'
      '${createdAt.month.toString().padLeft(2, '0')}/${createdAt.year}';

  document.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(48),
      footer: (context) => pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          '${context.pageNumber} / ${context.pagesCount}',
          style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey500),
        ),
      ),
      build: (_) => [
        pw.Text(
          'Kit de continuité',
          style: pw.TextStyle(fontSize: 26, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          'Part $partLabel - ${pdfSafe(ownerName)}',
          style: const pw.TextStyle(fontSize: 14, color: PdfColors.grey700),
        ),
        pw.Text(
          'Version $version · générée le $date',
          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
        ),
        pw.SizedBox(height: 14),
        pw.Container(
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(
            color: PdfColors.orange50,
            border: pw.Border.all(color: PdfColors.orange200),
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Text(
            'Document confidentiel. Cette part est destinée à '
            '${pdfSafe(contactName)}. '
            'Elle ne permet pas, seule, de lire les messages. '
            "Ne la transmettez jamais avec l'autre part dans le même message.",
            style: const pw.TextStyle(fontSize: 10, height: 1.4),
          ),
        ),
        pw.SizedBox(height: 18),
        pw.Text(
          'Votre part',
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 6),
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(12),
          color: PdfColors.grey100,
          child: pw.Text(
            shareBase64,
            style: pw.TextStyle(font: pw.Font.courier(), fontSize: 11),
          ),
        ),
        pw.SizedBox(height: 6),
        pw.Text(
          "Part $partLabel sur 2. L'autre part est détenue par "
          '${pdfSafe(otherContactName)}.',
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
        ),
        pw.SizedBox(height: 22),
        pw.Text(
          'Procédure de libération',
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 6),
        _paragraph(
          "1. Après 90 jours d'indisponibilité de la plateforme et "
          "présentation d'un document officiel (jugement de liquidation, "
          'dissolution ou attestation équivalente), réunissez les deux parts.',
        ),
        _paragraph(
          '2. Décodez les deux codes Base64. Chaque part fait 32 octets.',
        ),
        _paragraph(
          '3. Combinez les deux parts par XOR, octet par octet, pour '
          'retrouver la clé de 32 octets. Encodez-la en Base64.',
        ),
        _paragraph(
          "4. Ouvrez l'archive kit-donnees-chiffrees-v$version.zip, "
          'déchiffrez manifest.enc avec cette clé, puis les fichiers '
          'pieces-jointes/*.enc avec les enveloppes du manifeste.',
        ),
        _paragraph(
          '5. Pour les messages « au décès », un acte de décès est exigé, '
          'suivi de 14 jours de grâce, comme en fonctionnement normal.',
        ),
        pw.SizedBox(height: 18),
        pw.Text(
          'À conserver',
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
        ),
        _bullet('Gardez ce PDF hors ligne, dans un lieu sûr.'),
        _bullet('Ne photographiez pas les deux parts ensemble.'),
        _bullet(
          'Si vous perdez cette part, le propriétaire doit régénérer le kit '
          'et vous remettre une nouvelle part.',
        ),
        _bullet(
          'La plateforme ne détient pas cette part et ne peut pas la '
          'reconstituer seule.',
        ),
        pw.SizedBox(height: 24),
        pw.Divider(),
        pw.Text(
          'La vie qui bouscule - transmettre les souvenirs, pas les perdre.',
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
        ),
      ],
    ),
  );

  return document.save();
}

pw.Widget _paragraph(String text) {
  return pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 5),
    child: pw.Text(text, style: const pw.TextStyle(fontSize: 10, height: 1.4)),
  );
}

pw.Widget _bullet(String text) {
  return pw.Padding(
    padding: const pw.EdgeInsets.only(bottom: 4),
    child: pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: 12,
          child: pw.Text('-', style: const pw.TextStyle(fontSize: 10)),
        ),
        pw.Expanded(
          child: pw.Text(
            text,
            style: const pw.TextStyle(fontSize: 10, height: 1.4),
          ),
        ),
      ],
    ),
  );
}
