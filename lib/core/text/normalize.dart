const _from = 'áàäâéèëêíìïîóòöôúùüûñ';
const _to = 'aaaaeeeeiiiioooouuuun';

/// Lower case, without accents or double spaces, to search and sort the way
/// people type.
String normalizeText(String text) {
  final buffer = StringBuffer();
  for (final char in text.trim().toLowerCase().split('')) {
    final i = _from.indexOf(char);
    buffer.write(i < 0 ? char : _to[i]);
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ');
}
