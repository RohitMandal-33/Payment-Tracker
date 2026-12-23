import 'package:flutter/material.dart';

/// Colour tokens: a light grey page, white cards, mint, teal and deep teal,
/// gold for "Add", green for money in and red for money out or overdue.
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

  // Money direction. The green and red stay apart for colour-blind readers
  // too, and amounts always carry a sign as well.
  static const moneyIn = Color(0xFF14692F);
  static const moneyOut = Color(0xFFE2604F);

  // The app palette: light grey page, mint, teal and deep teal.
  static const mint = Color(0xFF72CE97);
  static const teal = Color(0xFF31A085);
  static const tealDeep = Color(0xFF185A4D);

  /// Text on mint and teal fills (7.6:1 on mint, 4.5:1 on teal).
  static const mintInk = Color(0xFF0F2E27);

  /// Gold belongs to "Add" and to sales; slate marks business costs. Both
  /// are fills for small icons and buttons, not text colours.
  static const actionGold = Color(0xFFE0B04A);
  static const actionSlate = Color(0xFF4F6190);

  // Text-safe inks.
  static const greenInk = Color(0xFF185A4D);
  static const goldInk = Color(0xFF654902);
  static const moneyOutInk = Color(0xFFB3261E);
  static const secondaryInk = Color(0xFF5A5F5C);

  /// Borders of inputs and controls (3.5:1 on white; controls need 3:1).
  static const fieldBorder = Color(0xFF858A87);
  static const paperWhite = Color(0xFFFFFFFF);

  // Status chip washes.
  static const goldWash = Color(0xFFEAD6AC);
  static const greenWash = Color(0xFFD9F1E3);
  static const moneyOutWash = Color(0xFFF9DEDC);

  /// Lighter still, for whole rows in a list: money out or owed, and money
  /// received.
  static const moneyOutTint = Color(0xFFFDEFEE);
  static const moneyInTint = Color(0xFFEBF7F0);
  static const neutralWash = Color(0xFFE1E3E2);
}

/// The green top bar is the same height on every page. With tabs, the title
/// row and the tab row share it; without, the title sits in the middle.
abstract final class AppBarSize {
  static const height = 112.0;
  static const titleRow = height - kTextTabBarHeight;
}

/// The app's three corner styles.
abstract final class AppRadius {
  /// Inputs, buttons, tiles and other controls.
  static const control = Radius.circular(14);

  /// Cards, sheets, dialogs and the green header.
  static const card = Radius.circular(20);

  /// A record on a card of its own, such as one payment.
  static const record = Radius.circular(28);

  /// Chips, filter pills, the Add button and progress bars.
  static const pill = Radius.circular(999);

  static const controlAll = BorderRadius.all(control);
  static const cardAll = BorderRadius.all(card);
  static const recordAll = BorderRadius.all(record);
  static const pillAll = BorderRadius.all(pill);
}
