import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../app/localization/generated/app_localizations.dart';
import '../../features/reports/domain/report_models.dart';
import '../database/app_database.dart';
import '../utils/date_ranges.dart';
import 'reminder_content.dart';

/// Schedules the daily evening summary.
///
/// Android cannot run our code at 8 PM without a background service, so
/// instead every time the data changes the summary for each of the next
/// [daysAhead] days is computed from the local database and scheduled as one
/// notification per day. Each day has a fixed ID (yyyymmdd), so rescheduling
/// replaces rather than duplicates. The plugin's boot receiver restores the
/// schedule after the phone restarts.
class ReminderService {
  ReminderService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  final _taps = StreamController<DateTime>.broadcast();
  final _opens = StreamController<String>.broadcast();
  bool _ready = false;

  static const daysAhead = 14;
  static const _payloadPrefix = 'daily-summary:';
  static const channelId = 'daily_summary';
  static const _duePrefix = 'due:';
  static const _dueChannelId = 'due_reminders';

  /// The hour customer and cheque reminders are shown.
  static const dueHour = 9;

  /// ID of the "show today's summary now" notification. Not a yyyymmdd
  /// value, so it never clashes with a scheduled day.
  static const _testId = 1;

  /// Emits the day whose summary notification was tapped.
  Stream<DateTime> get taps => _taps.stream;

  /// The day of the notification that launched the app, if any.
  DateTime? launchDay;

  /// Emits the screen to open when a customer or cheque reminder is tapped.
  Stream<String> get opens => _opens.stream;

  /// The screen for the reminder that launched the app, if any.
  String? launchRoute;

  Future<void> initialize() async {
    try {
      tzdata.initializeTimeZones();
      try {
        final info = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(info.identifier));
      } catch (_) {
        tz.setLocalLocation(tz.getLocation('Asia/Kathmandu'));
      }
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_stat_notify'),
        ),
        onDidReceiveNotificationResponse: (response) {
          final day = _dayFromPayload(response.payload);
          if (day != null) _taps.add(day);
          final route = _routeFromPayload(response.payload);
          if (route != null) _opens.add(route);
        },
      );
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        launchDay = _dayFromPayload(launch!.notificationResponse?.payload);
        launchRoute = _routeFromPayload(launch.notificationResponse?.payload);
      }
      _ready = true;
    } catch (e) {
      debugPrint('Notifications unavailable: $e');
    }
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  Future<bool> areEnabled() async {
    if (!_ready) return false;
    return await _android?.areNotificationsEnabled() ?? false;
  }

  /// Shows the Android 13+ permission prompt. Returns whether allowed.
  Future<bool> requestPermission() async {
    if (!_ready) return false;
    return await _android?.requestNotificationsPermission() ?? false;
  }

  static const _settingsChannel = MethodChannel('business_payment_register/settings');

  /// For an explicit "allow notifications" tap. Android shows its prompt
  /// only a limited number of times; after that the request is refused
  /// without showing anything. When notifications are still off after
  /// asking, this opens the app's notification settings so the owner can
  /// switch them on there. Returns whether they are allowed now.
  Future<bool> requestPermissionOrOpenSettings() async {
    if (await areEnabled()) return true;
    if (await requestPermission()) return true;
    await openNotificationSettings();
    return false;
  }

  /// Opens this app's notification settings page.
  Future<void> openNotificationSettings() async {
    try {
      await _settingsChannel.invokeMethod<void>('openNotificationSettings');
    } on PlatformException catch (e) {
      debugPrint('Could not open notification settings: $e');
    } on MissingPluginException catch (e) {
      debugPrint('Could not open notification settings: $e');
    }
  }

  Future<void> reschedule({
    required AppSettingsData settings,
    required Future<PeriodReport> Function(DateRange day) loadDay,
    required AppLocalizations l,
    required String Function(int paisa) money,
  }) async {
    if (!_ready) return;
    final pending = await _plugin.pendingNotificationRequests();
    for (final p in pending) {
      if (p.payload?.startsWith(_payloadPrefix) ?? false) {
        await _plugin.cancel(id: p.id);
      }
    }
    if (!settings.reminderEnabled) return;

    final canExact = await _android?.canScheduleExactNotifications() ?? false;
    final mode = canExact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    final now = tz.TZDateTime.now(tz.local);
    final hour = settings.reminderMinutes ~/ 60;
    final minute = settings.reminderMinutes % 60;

    for (var i = 0; i < daysAhead; i++) {
      final day = DateTime(now.year, now.month, now.day + i);
      final fireAt = tz.TZDateTime(tz.local, day.year, day.month, day.day, hour, minute);
      if (!fireAt.isAfter(now)) continue;
      final content = buildReminderContent(await loadDay(DateRange.day(day)), l, money);
      try {
        await _plugin.zonedSchedule(
          id: idForDay(day),
          scheduledDate: fireAt,
          notificationDetails: _details(l, content),
          androidScheduleMode: mode,
          title: content.title,
          body: content.body,
          payload: '$_payloadPrefix${idForDay(day)}',
        );
      } catch (e) {
        debugPrint('Could not schedule reminder for $day: $e');
      }
    }
  }

  /// Replaces every scheduled customer and cheque reminder with [due].
  /// Ones whose time has passed are skipped.
  Future<void> rescheduleDue(List<DueReminder> due, AppLocalizations l) async {
    if (!_ready) return;
    for (final p in await _plugin.pendingNotificationRequests()) {
      if (p.payload?.startsWith(_duePrefix) ?? false) await _plugin.cancel(id: p.id);
    }
    final canExact = await _android?.canScheduleExactNotifications() ?? false;
    final now = tz.TZDateTime.now(tz.local);
    for (final d in due) {
      final fireAt = tz.TZDateTime(tz.local, d.day.year, d.day.month, d.day.day, dueHour);
      if (!fireAt.isAfter(now)) continue;
      try {
        await _plugin.zonedSchedule(
          id: idForRecord(d.recordId),
          scheduledDate: fireAt,
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              _dueChannelId,
              l.dueChannelName,
              channelDescription: l.dueChannelDescription,
              importance: Importance.high,
              priority: Priority.high,
              styleInformation: BigTextStyleInformation(d.body, contentTitle: d.title),
            ),
          ),
          androidScheduleMode: canExact
              ? AndroidScheduleMode.exactAllowWhileIdle
              : AndroidScheduleMode.inexactAllowWhileIdle,
          title: d.title,
          body: d.body,
          payload: '$_duePrefix${d.route}',
        );
      } catch (e) {
        debugPrint('Could not schedule a due reminder: $e');
      }
    }
  }

  /// A steady ID above every yyyymmdd day ID, so the two never clash.
  static int idForRecord(String recordId) {
    var hash = 0;
    for (final unit in recordId.codeUnits) {
      hash = (hash * 31 + unit) & 0x3fffffff;
    }
    return 100000000 + hash;
  }

  static String? _routeFromPayload(String? payload) =>
      payload != null && payload.startsWith('$_duePrefix/') ? payload.substring(_duePrefix.length) : null;

  /// Shows a day's summary immediately (used by "Show today's summary now").
  Future<void> showNow(ReminderContent content, DateTime day, AppLocalizations l) async {
    if (!_ready) return;
    await _plugin.show(
      id: _testId,
      title: content.title,
      body: content.body,
      notificationDetails: _details(l, content),
      payload: '$_payloadPrefix${idForDay(day)}',
    );
  }

  NotificationDetails _details(AppLocalizations l, ReminderContent content) => NotificationDetails(
    android: AndroidNotificationDetails(
      channelId,
      l.reminderChannelName,
      channelDescription: l.reminderChannelDescription,
      importance: Importance.high,
      priority: Priority.high,
      styleInformation: BigTextStyleInformation(content.body, contentTitle: content.title),
    ),
  );

  static int idForDay(DateTime d) => d.year * 10000 + d.month * 100 + d.day;

  static DateTime? _dayFromPayload(String? payload) {
    if (payload == null || !payload.startsWith(_payloadPrefix)) return null;
    final v = int.tryParse(payload.substring(_payloadPrefix.length));
    if (v == null) return null;
    return DateTime(v ~/ 10000, (v ~/ 100) % 100, v % 100);
  }

  void dispose() {
    _taps.close();
    _opens.close();
  }
}
