import 'package:flutter/painting.dart';

/// Mithila Harvest Ledger colour tokens (master prompt v2, §3.1).
///
/// Base palette colours are for marker bars, chips, icons and illustration.
/// Text and figures use the text-safe inks, which measure at least 7:1 on
/// Ledger Cream and 8:1 on Paper White (WCAG relative luminance).
abstract final class LedgerTokens {
  // Brand palette: fills, marker bars, icons, illustration.
  static const ledgerCream = Color(0xFFF3EBDD);
  static const softCream = Color(0xFFE8D8B6);
  static const paperLines = Color(0xFFD9CFBD);
  static const ledgerInk = Color(0xFF34372C);

  /// Decorative and disabled elements only, never text (4.2:1 on cream).
  static const mutedInk = Color(0xFF786F60);
  static const forestGreen = Color(0xFF315B42);
  static const harvestGold = Color(0xFFD5A43B);
  static const terracotta = Color(0xFFB65F45);

  // Text-safe inks.
  static const greenInk = Color(0xFF28523A);
  static const goldInk = Color(0xFF654902);
  static const terracottaInk = Color(0xFF85351F);
  static const secondaryInk = Color(0xFF665D4F);

  /// Borders of inputs and controls (3.6:1 on cream; controls need 3:1).
  static const fieldBorder = Color(0xFF837A6A);
  static const paperWhite = Color(0xFFFFFDF8);

  // Status chip washes.
  static const goldWash = Color(0xFFEAD6AC);
  static const greenWash = Color(0xFFD4D4C4);
  static const terracottaWash = Color(0xFFE7CFBF);
  static const neutralWash = Color(0xFFE2DACB);
}
