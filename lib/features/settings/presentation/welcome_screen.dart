import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/ledger_tokens.dart';
import '../../../core/utils/formatters.dart';

/// First-run screen: language, how numbers and dates are shown, and the
/// evening reminder. Every choice can be changed later in Settings.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  bool _busy = false;

  Future<void> _start({required bool askNotifications}) async {
    setState(() => _busy = true);
    if (askNotifications) {
      await ref.read(reminderServiceProvider).requestPermission();
    }
    await ref.read(settingsRepositoryProvider).completeOnboarding();
    // The router's redirect moves to Home once the setting changes.
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider).value;
    final language = settings?.preferredLanguage ?? 'en';
    final numerals = settings?.numeralSystem ?? NumeralSystem.international;
    final calendar = settings?.calendarSystem ?? CalendarSystem.bs;
    final repo = ref.read(settingsRepositoryProvider);
    const cream = LedgerTokens.ledgerCream;

    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Text(text, style: theme.textTheme.titleMedium),
    );

    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              decoration: const BoxDecoration(
                color: LedgerTokens.forestGreen,
                border: Border(bottom: BorderSide(color: LedgerTokens.harvestGold, width: 3)),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.menu_book_rounded, size: 44, color: LedgerTokens.harvestGold),
                      const SizedBox(height: 12),
                      Text(l.welcomeTitle, style: theme.textTheme.headlineMedium?.copyWith(color: cream)),
                      const SizedBox(height: 2),
                      Text(l.appTitle, style: theme.textTheme.titleMedium?.copyWith(color: cream)),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  label(l.chooseLanguage),
                  Row(
                    children: [
                      _ChoiceCard(
                        keyName: 'lang-en',
                        label: 'English',
                        large: true,
                        selected: language == 'en',
                        onTap: () => repo.setLanguage('en'),
                      ),
                      const SizedBox(width: 12),
                      _ChoiceCard(
                        keyName: 'lang-ne',
                        label: 'नेपाली',
                        large: true,
                        selected: language == 'ne',
                        onTap: () => repo.setLanguage('ne'),
                      ),
                    ],
                  ),
                  label(l.numeralsLabel),
                  Row(
                    children: [
                      _ChoiceCard(
                        keyName: 'numerals-nepali',
                        label: l.numeralsNepali,
                        selected: numerals == NumeralSystem.nepali,
                        onTap: () => repo.setNumerals(NumeralSystem.nepali),
                      ),
                      const SizedBox(width: 12),
                      _ChoiceCard(
                        keyName: 'numerals-international',
                        label: l.numeralsInternational,
                        selected: numerals == NumeralSystem.international,
                        onTap: () => repo.setNumerals(NumeralSystem.international),
                      ),
                    ],
                  ),
                  label(l.calendarLabel),
                  Row(
                    children: [
                      _ChoiceCard(
                        keyName: 'calendar-bs',
                        label: l.calendarBs,
                        selected: calendar == CalendarSystem.bs,
                        onTap: () => repo.setCalendar(CalendarSystem.bs),
                      ),
                      const SizedBox(width: 12),
                      _ChoiceCard(
                        keyName: 'calendar-ad',
                        label: l.calendarAd,
                        selected: calendar == CalendarSystem.ad,
                        onTap: () => repo.setCalendar(CalendarSystem.ad),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l.displayPreview('${f.money(12500000)}  ·  ${f.fullDate(DateTime.now())}'),
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.notifications_active_outlined, color: AppColors.seed),
                              const SizedBox(width: 10),
                              Expanded(child: Text(l.remindersIntroTitle, style: theme.textTheme.titleMedium)),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(l.remindersIntroBody, style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    key: const ValueKey('welcome-allow'),
                    onPressed: _busy ? null : () => _start(askNotifications: true),
                    child: Text(l.allowNotifications),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    key: const ValueKey('welcome-skip'),
                    onPressed: _busy ? null : () => _start(askNotifications: false),
                    child: Text(l.notNow),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A large, plainly selected choice: Forest Green when chosen.
class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.keyName,
    required this.label,
    required this.selected,
    required this.onTap,
    this.large = false,
  });

  final String keyName;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final color = selected ? LedgerTokens.ledgerCream : AppColors.text;
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? AppColors.seed : AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(color: selected ? AppColors.seed : AppColors.fieldBorder, width: selected ? 2 : 1),
          ),
          child: InkWell(
            key: ValueKey(keyName),
            borderRadius: BorderRadius.circular(8),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: large ? 72 : 60),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (selected) ...[Icon(Icons.check_rounded, color: color, size: 20), const SizedBox(width: 4)],
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: AppFonts.sans,
                          locale: AppFonts.nepali,
                          fontSize: large ? 22 : 16,
                          height: 1.35,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
