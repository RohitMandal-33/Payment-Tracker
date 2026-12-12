import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';

/// First-run screen: choose a language and allow the evening reminder.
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
    final theme = Theme.of(context);
    final language = ref.watch(settingsProvider).value?.preferredLanguage ?? 'en';

    Widget languageCard(String code, String label) {
      final selected = language == code;
      return Expanded(
        child: Material(
          color: selected ? AppColors.seed : Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: selected ? AppColors.seed : AppColors.border, width: 1.6),
          ),
          child: InkWell(
            key: ValueKey('lang-$code'),
            borderRadius: BorderRadius.circular(16),
            onTap: () => ref.read(settingsRepositoryProvider).setLanguage(code),
            child: SizedBox(
              height: 72,
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: selected ? Colors.white : const Color(0xFF14201B)),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 16),
            const Icon(Icons.account_balance_wallet_outlined, size: 64, color: AppColors.seed),
            const SizedBox(height: 16),
            Text(l.welcomeTitle, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 4),
            Text(l.appTitle, style: theme.textTheme.titleMedium?.copyWith(color: AppColors.textMuted)),
            const SizedBox(height: 32),
            Text(l.chooseLanguage, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            Row(children: [languageCard('en', 'English'), const SizedBox(width: 12), languageCard('ne', 'नेपाली')]),
            const SizedBox(height: 32),
            Card(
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
            const SizedBox(height: 28),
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
    );
  }
}
