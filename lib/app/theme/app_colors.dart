import 'package:flutter/material.dart';

import '../../shared/models/enums.dart';
import 'ledger_tokens.dart';

/// Semantic colours used by widgets, all drawn from [LedgerTokens].
///
/// Money direction is never shown by colour alone: every amount that carries
/// a meaning also has a sign (+ / −), an icon or marker, and a word.
class AppColors {
  AppColors._();

  // ---- surfaces and text ----
  static const seed = LedgerTokens.forestGreen;
  static const primaryDark = LedgerTokens.greenInk;
  static const background = LedgerTokens.ledgerCream;
  static const surface = LedgerTokens.paperWhite;
  static const softCream = LedgerTokens.softCream;

  /// Decorative rules and card outlines.
  static const border = LedgerTokens.paperLines;

  /// Borders of inputs and controls.
  static const fieldBorder = LedgerTokens.fieldBorder;
  static const text = LedgerTokens.ledgerInk;
  static const textMuted = LedgerTokens.secondaryInk;

  // ---- money direction: marker (bars, icons) and ink (text) ----

  /// Money confirmed in: cash, bank, cleared cheques.
  static const inMarker = LedgerTokens.forestGreen;
  static const inInk = LedgerTokens.greenInk;
  static const inWash = LedgerTokens.greenWash;

  /// Value that is not money yet: sales value, pending cheques.
  static const valueMarker = LedgerTokens.harvestGold;
  static const valueInk = LedgerTokens.goldInk;
  static const valueWash = LedgerTokens.goldWash;

  /// Money out (person payments, expenses) and things needing attention.
  static const outMarker = LedgerTokens.terracotta;
  static const outInk = LedgerTokens.terracottaInk;
  static const outWash = LedgerTokens.terracottaWash;

  /// Neutral, cancelled or voided.
  static const neutralWash = LedgerTokens.neutralWash;

  // ---- older names, mapped onto the ledger palette ----
  static const advance = LedgerTokens.goldInk;
  static const advanceBg = LedgerTokens.goldWash;
  static const normal = LedgerTokens.ledgerInk;
  static const normalBg = LedgerTokens.neutralWash;
  static const expense = LedgerTokens.terracottaInk;
  static const expenseBg = LedgerTokens.terracottaWash;
  static const danger = LedgerTokens.terracottaInk;
  static const dangerBg = LedgerTokens.terracottaWash;
  static const warning = LedgerTokens.goldInk;
  static const warningBg = LedgerTokens.goldWash;
  static const success = LedgerTokens.greenInk;
  static const successBg = LedgerTokens.greenWash;

  /// Person categories differ by icon and label, not by colour.
  static Color category(PersonCategory c) => LedgerTokens.ledgerInk;

  static Color categoryBg(PersonCategory c) => LedgerTokens.softCream;

  static Color type(PaymentType t) => t == PaymentType.advance ? advance : normal;
  static Color typeBg(PaymentType t) => t == PaymentType.advance ? advanceBg : normalBg;
}
