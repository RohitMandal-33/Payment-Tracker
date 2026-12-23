import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/formatters.dart';
import '../features/settings/presentation/lock_screen.dart';
import 'app_coordinator.dart';
import 'app_lock.dart';
import 'localization/generated/app_localizations.dart';
import 'providers.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class App extends ConsumerStatefulWidget {
  const App({super.key});

  @override
  ConsumerState<App> createState() => _AppState();
}

class _AppState extends ConsumerState<App> with WidgetsBindingObserver {
  StreamSubscription<DateTime>? _taps;
  StreamSubscription<String>? _opens;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ref.listenManual<bool>(
      settingsProvider.select((s) => s.value?.pinEnabled ?? false),
      (_, hide) => _hideInRecents(hide),
      fireImmediately: true,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(appCoordinatorProvider).start();
      final reminders = ref.read(reminderServiceProvider);
      final router = ref.read(routerProvider);
      _taps = reminders.taps.listen((day) => router.go('/reports?day=${_key(day)}'));
      _opens = reminders.opens.listen(router.push<void>);
      final open = reminders.launchRoute;
      if (open != null) unawaited(router.push<void>(open));
      final launch = reminders.launchDay;
      if (launch != null) router.go('/reports?day=${_key(launch)}');
    });
  }

  static int _key(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_taps?.cancel());
    unawaited(_opens?.cancel());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final lock = ref.read(lockStateProvider.notifier);
    switch (state) {
      case AppLifecycleState.paused:
        lock.onPaused();
        ref.read(appCoordinatorProvider).onPaused();
      case AppLifecycleState.resumed:
        unawaited(lock.onResumed());
        ref.read(appCoordinatorProvider).onResume();
      default:
        break;
    }
  }

  static const _settingsChannel = MethodChannel('business_payment_register/settings');

  /// With the app PIN on, hide the last screen in Android's recent apps.
  void _hideInRecents(bool hide) {
    unawaited(_settingsChannel.invokeMethod<void>('setHideInRecents', hide).catchError((Object _) {}));
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(settingsProvider.select((s) => s.value?.preferredLanguage)) ?? 'en';
    final numerals =
        ref.watch(settingsProvider.select((s) => s.value?.numeralSystem)) ?? NumeralSystem.international;
    final calendar = ref.watch(settingsProvider.select((s) => s.value?.calendarSystem)) ?? CalendarSystem.bs;
    final sun = ref.watch(settingsProvider.select((s) => s.value?.sunMode)) ?? false;
    final hide = ref.watch(settingsProvider.select((s) => s.value?.hideAmounts)) ?? false;
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(sun: sun),
      routerConfig: router,
      locale: Locale(language),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => FormatPrefs(
        numerals: numerals,
        calendar: calendar,
        hideAmounts: hide,
        child: AppLockGate(
          lockScreen: const LockScreen(),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}
