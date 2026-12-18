import 'package:flutter/painting.dart';

/// Colour tokens: a light grey page, white cards, mint, teal and deep teal,
/// with gold and terracotta kept for value and money going out.
///
/// Base palette colours are for marker bars, chips, icons and illustration.
/// Text and figures use the text-safe inks, which measure at least 4.5:1 on
/// the page and on white (WCAG relative luminance).
abstract final class LedgerTokens {
  // Brand palette: fills, marker bars, icons, illustration.
  static const ledgerCream = Color(0xFFEDEDED);
  static const softCream = Color(0xFFD9F1E3);
  static const paperLines = Color(0xFFD9DCDA);
  static const ledgerInk = Color(0xFF2B2F2D);

  /// Decorative and disabled elements only, never text.
  static const mutedInk = Color(0xFF7A7F7C);
  static const forestGreen = Color(0xFF1F6E5E);
  static const harvestGold = Color(0xFFD5A43B);
  static const terracotta = Color(0xFFB65F45);

  // The app palette: light grey page, mint, teal and deep teal.
  static const mint = Color(0xFF72CE97);
  static const teal = Color(0xFF31A085);
  static const tealDeep = Color(0xFF185A4D);

  /// Text on mint and teal fills (7.6:1 on mint, 4.5:1 on teal).
  static const mintInk = Color(0xFF0F2E27);

  // Home action fills, matched to how each entry's money reads in the
  // ledger: gold for sales value, terracotta for money paid out, slate for
  // business costs. White text passes 4.5:1 on terracotta and slate.
  static const actionGold = Color(0xFFE0B04A);
  static const actionTerracotta = Color(0xFF9E4A33);
  static const actionSlate = Color(0xFF4F6190);

  // Text-safe inks.
  static const greenInk = Color(0xFF185A4D);
  static const goldInk = Color(0xFF654902);
  static const terracottaInk = Color(0xFF85351F);
  static const secondaryInk = Color(0xFF5A5F5C);

  /// Borders of inputs and controls (3.5:1 on white; controls need 3:1).
  static const fieldBorder = Color(0xFF858A87);
  static const paperWhite = Color(0xFFFFFFFF);

  // Status chip washes.
  static const goldWash = Color(0xFFEAD6AC);
  static const greenWash = Color(0xFFD9F1E3);
  static const terracottaWash = Color(0xFFE7CFBF);
  static const neutralWash = Color(0xFFE1E3E2);
}
