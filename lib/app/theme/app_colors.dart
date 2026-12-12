import 'package:flutter/material.dart';

import '../../shared/models/enums.dart';

class AppColors {
  AppColors._();

  static const seed = Color(0xFF0B6E4F);
  static const primaryDark = Color(0xFF07513A);
  static const background = Color(0xFFF3F6F4);
  static const surface = Colors.white;
  static const border = Color(0xFFDDE5E1);
  static const textMuted = Color(0xFF5B6B64);

  static const advance = Color(0xFFB45309);
  static const advanceBg = Color(0xFFFEF3C7);
  static const normal = Color(0xFF1D4ED8);
  static const normalBg = Color(0xFFDBEAFE);
  static const expense = Color(0xFF6D28D9);
  static const expenseBg = Color(0xFFEDE9FE);
  static const danger = Color(0xFFB91C1C);
  static const dangerBg = Color(0xFFFEE2E2);
  static const warning = Color(0xFF92400E);
  static const warningBg = Color(0xFFFFF7ED);
  static const success = Color(0xFF15803D);
  static const successBg = Color(0xFFDCFCE7);

  static Color category(PersonCategory c) => switch (c) {
    PersonCategory.driver => const Color(0xFF0369A1),
    PersonCategory.labour => const Color(0xFFC2410C),
    PersonCategory.client => const Color(0xFF7E22CE),
    PersonCategory.employee => const Color(0xFF15803D),
  };

  static Color categoryBg(PersonCategory c) => switch (c) {
    PersonCategory.driver => const Color(0xFFE0F2FE),
    PersonCategory.labour => const Color(0xFFFFEDD5),
    PersonCategory.client => const Color(0xFFF3E8FF),
    PersonCategory.employee => const Color(0xFFDCFCE7),
  };

  static Color type(PaymentType t) => t == PaymentType.advance ? advance : normal;
  static Color typeBg(PaymentType t) => t == PaymentType.advance ? advanceBg : normalBg;
}
