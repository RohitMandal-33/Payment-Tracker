import 'package:flutter/material.dart';

import 'ledger_tokens.dart';

/// Values that change between the normal light theme and sun mode
/// (घाम मोड): page colour and secondary text.
@immutable
class LedgerStyle extends ThemeExtension<LedgerStyle> {
  const LedgerStyle({
    required this.sun,
    required this.page,
    required this.surface,
    required this.rule,
    required this.secondaryText,
  });

  static const light = LedgerStyle(
    sun: false,
    page: LedgerTokens.ledgerCream,
    surface: LedgerTokens.paperWhite,
    rule: LedgerTokens.paperLines,
    secondaryText: LedgerTokens.secondaryInk,
  );

  /// Paper White page, secondary text promoted to Ledger Ink.
  static const sunMode = LedgerStyle(
    sun: true,
    page: LedgerTokens.paperWhite,
    surface: LedgerTokens.paperWhite,
    rule: LedgerTokens.paperLines,
    secondaryText: LedgerTokens.ledgerInk,
  );

  final bool sun;
  final Color page;
  final Color surface;
  final Color rule;
  final Color secondaryText;

  static LedgerStyle of(BuildContext context) => Theme.of(context).extension<LedgerStyle>() ?? light;

  @override
  LedgerStyle copyWith({bool? sun, Color? page, Color? surface, Color? rule, Color? secondaryText}) => LedgerStyle(
    sun: sun ?? this.sun,
    page: page ?? this.page,
    surface: surface ?? this.surface,
    rule: rule ?? this.rule,
    secondaryText: secondaryText ?? this.secondaryText,
  );

  @override
  LedgerStyle lerp(LedgerStyle? other, double t) {
    if (other == null) return this;
    return LedgerStyle(
      sun: t < 0.5 ? sun : other.sun,
      page: Color.lerp(page, other.page, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      rule: Color.lerp(rule, other.rule, t)!,
      secondaryText: Color.lerp(secondaryText, other.secondaryText, t)!,
    );
  }
}
