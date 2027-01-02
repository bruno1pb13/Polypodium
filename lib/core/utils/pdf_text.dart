const _replacements = {
  '‘': "'",
  '’': "'",
  '“': '"',
  '”': '"',
  '–': '-',
  '—': '-',
  '…': '...',
};

/// [text] reduced to what the PDF's built-in (Latin-1) fonts can draw:
/// typographic punctuation becomes ASCII and anything else outside Latin-1
/// (emoji, other scripts) is dropped.
String pdfSafeText(String text) {
  final out = StringBuffer();
  for (final rune in text.runes) {
    final char = String.fromCharCode(rune);
    final replacement = _replacements[char];
    if (replacement != null) {
      out.write(replacement);
    } else if (rune >= 0x20 && rune <= 0xff && (rune < 0x7f || rune > 0x9f)) {
      out.write(char);
    }
  }
  return out.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
}
