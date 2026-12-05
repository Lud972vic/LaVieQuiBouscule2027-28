/// Normalise le texte pour les polices PDF standard (Helvetica/Courier).
///
/// Les polices intégrées ne couvrent pas certains caractères typographiques
/// (apostrophe courbe, tiret cadratin, puce, œ, €). On les remplace par des
/// équivalents ASCII pour éviter les carrés vides dans les PDF.
library;

String pdfSafe(String value) {
  return value
      .replaceAll('’', "'")
      .replaceAll('‘', "'")
      .replaceAll('“', '"')
      .replaceAll('”', '"')
      .replaceAll('—', '-')
      .replaceAll('–', '-')
      .replaceAll('•', '-')
      .replaceAll('…', '...')
      .replaceAll('œ', 'oe')
      .replaceAll('Œ', 'OE')
      .replaceAll('€', 'EUR')
      .replaceAll('\u00a0', ' ');
}
