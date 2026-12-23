/// A short reference for a record, like a bank or wallet reference number:
/// the first seven characters of its id, in capitals. The same record has
/// the same reference on screen, in PDF and in Excel, so a printed line can
/// be matched to the app.
String refCode(String id) {
  final compact = id.replaceAll('-', '').toUpperCase();
  return compact.length <= 7 ? compact : compact.substring(0, 7);
}

/// [search] as the start of a reference number, in lower case, when it could
/// be one: six or seven letters and digits such as "4BFD3B2", optionally
/// after "Ref." or "Ref. no.". Shorter text would match many records by
/// chance, so it is not treated as a reference.
String? refSearchPrefix(String search) {
  final s = search.trim().replaceFirst(RegExp(r'^ref\.?\s*(no\.?)?\s*', caseSensitive: false), '');
  if (!RegExp(r'^[0-9a-fA-F]{6,7}$').hasMatch(s)) return null;
  return s.toLowerCase();
}

/// Whether [search] is the reference number (or its first six characters)
/// of the record with [id].
bool matchesRef(String id, String search) {
  final prefix = refSearchPrefix(search);
  return prefix != null && refCode(id).toLowerCase().startsWith(prefix);
}
