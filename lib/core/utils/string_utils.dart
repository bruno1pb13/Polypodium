extension StringNormalization on String {
  /// Normalizes a string by converting it to lowercase and removing accents/diacritics.
  String normalize() {
    var str = toLowerCase();
    const withDia = 'àáâãäåòóôõöøèéêëìíîïùúûüÿñç·/_,:;';
    const diagFree = 'aaaaaaooooooeeeeiiiiuuuuync------';

    for (int i = 0; i < withDia.length; i++) {
      str = str.replaceAll(withDia[i], diagFree[i]);
    }

    return str;
  }

  /// Key for name searches: lowercase, without accents, and with hyphens,
  /// apostrophes and repeated spaces read as one space, so "costela de adao"
  /// finds "Costela-de-adão".
  String searchKey() {
    const from = 'àáâãäåòóôõöøèéêëìíîïùúûüÿñç';
    const to = 'aaaaaaooooooeeeeiiiiuuuuync';
    final out = StringBuffer();
    var space = false;
    for (final rune in toLowerCase().runes) {
      if (rune >= 0x61 && rune <= 0x7a) {
        if (space && out.isNotEmpty) out.write(' ');
        space = false;
        out.writeCharCode(rune);
        continue;
      }
      var char = String.fromCharCode(rune);
      // Combining accents, from decomposed text.
      if (rune >= 0x300 && rune <= 0x36f) continue;
      if (" -'’`\t_".contains(char)) {
        space = true;
        continue;
      }
      final i = from.indexOf(char);
      if (i >= 0) char = to[i];
      if (space && out.isNotEmpty) out.write(' ');
      space = false;
      out.write(char);
    }
    return out.toString();
  }
}
