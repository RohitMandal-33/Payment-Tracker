/// A short reference for a record, like a bank or wallet reference number:
/// the first seven characters of its id, in capitals. The same record has
/// the same reference on screen, in PDF and in Excel, so a printed line can
/// be matched to the app.
String refCode(String id) {
  final compact = id.replaceAll('-', '').toUpperCase();
  return compact.length <= 7 ? compact : compact.substring(0, 7);
}
