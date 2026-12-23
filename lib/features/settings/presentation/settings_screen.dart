import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/database/app_database.dart';
import '../../../core/notifications/reminder_content.dart';
import '../../../core/utils/date_ranges.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/dialogs.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> with WidgetsBindingObserver {
  bool? _notificationsAllowed;
  bool _biometricAvailable = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshPermissions();
  }

  Future<void> _refreshPermissions() async {
    final allowed = await ref.read(reminderServiceProvider).areEnabled();
    final bio = await ref.read(biometricServiceProvider).isAvailable();
    if (mounted) {
      setState(() {
        _notificationsAllowed = allowed;
        _biometricAvailable = bio;
      });
    }
  }

  Future<void> _toggleReminder(bool on) async {
    if (on) {
      final granted = await ref.read(reminderServiceProvider).requestPermission();
      if (mounted) setState(() => _notificationsAllowed = granted);
    }
    await ref.read(settingsRepositoryProvider).setReminder(enabled: on);
  }

  Future<void> _pickTime(AppSettingsData s) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: s.reminderMinutes ~/ 60, minute: s.reminderMinutes % 60),
    );
    if (picked != null) {
      await ref.read(settingsRepositoryProvider).setReminder(minutes: picked.hour * 60 + picked.minute);
    }
  }

  Future<void> _showNow() async {
    final l = context.l10n;
    final f = context.fmt;
    final today = dateOnly(DateTime.now());
    final report = await ref.read(reportsRepositoryProvider).loadReport(DateRange.day(today));
    final content = buildReminderContent(report, l, f.money);
    if (!await ref.read(reminderServiceProvider).requestPermissionOrOpenSettings()) {
      if (mounted) showSnack(context, l.notificationsBlocked, error: true);
      return;
    }
    await ref.read(reminderServiceProvider).showNow(content, today, l);
  }

  Future<void> _toggleBiometric(bool on) async {
    final l = context.l10n;
    if (on) {
      if (!_biometricAvailable) {
        showSnack(context, l.fingerprintUnavailable, error: true);
        return;
      }
      final ok = await ref.read(biometricServiceProvider).authenticate(l.unlockReason);
      if (!ok) return;
    }
    await ref.read(settingsRepositoryProvider).update(AppSettingsCompanion(biometricEnabled: Value(on)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final settings = ref.watch(settingsProvider).value;
    if (settings == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final time = TimeOfDay(hour: settings.reminderMinutes ~/ 60, minute: settings.reminderMinutes % 60);
    final pending = ref.watch(pendingBackupCountProvider).value ?? 0;

    Widget card(List<Widget> children) => Card(child: Column(children: children));

    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          SectionHeader(l.language),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SegmentedButton<String>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 'en', label: Text('English')),
                  ButtonSegment(value: 'ne', label: Text('नेपाली')),
                ],
                selected: {settings.preferredLanguage},
                onSelectionChanged: (s) => ref.read(settingsRepositoryProvider).setLanguage(s.first),
              ),
            ),
          ),
          SectionHeader(l.displaySection),
          card([
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.numeralsLabel, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  SegmentedButton<NumeralSystem>(
                    key: const ValueKey('numerals-setting'),
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: NumeralSystem.nepali, label: Text(l.numeralsNepali, textAlign: TextAlign.center)),
                      ButtonSegment(
                        value: NumeralSystem.international,
                        label: Text(l.numeralsInternational, textAlign: TextAlign.center),
                      ),
                    ],
                    selected: {settings.numeralSystem},
                    onSelectionChanged: (s) => ref.read(settingsRepositoryProvider).setNumerals(s.first),
                  ),
                  const SizedBox(height: 16),
                  Text(l.calendarLabel, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  SegmentedButton<CalendarSystem>(
                    key: const ValueKey('calendar-setting'),
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(value: CalendarSystem.bs, label: Text(l.calendarBs, textAlign: TextAlign.center)),
                      ButtonSegment(value: CalendarSystem.ad, label: Text(l.calendarAd, textAlign: TextAlign.center)),
                    ],
                    selected: {settings.calendarSystem},
                    onSelectionChanged: (s) => ref.read(settingsRepositoryProvider).setCalendar(s.first),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    l.displayPreview('${f.revealed.money(12500000)}  ·  ${f.fullDate(DateTime.now())}'),
                    key: const ValueKey('display-preview'),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const Divider(),
            SwitchListTile(
              key: const ValueKey('sun-mode-switch'),
              secondary: const Icon(Icons.wb_sunny_outlined),
              title: Text(l.sunMode),
              subtitle: Text(l.sunModeHelp),
              value: settings.sunMode,
              onChanged: (on) => ref.read(settingsRepositoryProvider).setSunMode(on),
            ),
            const Divider(),
            SwitchListTile(
              key: const ValueKey('hide-amounts-switch'),
              secondary: const Icon(Icons.visibility_off_outlined),
              title: Text(l.hideAmounts),
              subtitle: Text(l.hideAmountsHelp),
              value: settings.hideAmounts,
              onChanged: (on) => ref.read(settingsRepositoryProvider).setHideAmounts(on),
            ),
          ]),
          SectionHeader(l.reminderSection),
          card([
            SwitchListTile(
              key: const ValueKey('reminder-switch'),
              title: Text(l.dailyReminder),
              subtitle: Text(l.reminderDescription),
              value: settings.reminderEnabled,
              onChanged: _toggleReminder,
            ),
            if (settings.reminderEnabled) ...[
              const Divider(),
              ListTile(
                leading: const Icon(Icons.access_time),
                title: Text(l.reminderTime),
                trailing: Text(
                  MaterialLocalizations.of(context).formatTimeOfDay(time),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                onTap: () => _pickTime(settings),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.notifications_active_outlined),
                title: Text(l.sendTestReminder),
                onTap: _showNow,
              ),
            ],
          ]),
          if (settings.reminderEnabled && _notificationsAllowed == false)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: InfoBanner(
                message: l.notificationsBlocked,
                icon: Icons.notifications_off_outlined,
                onTap: () => ref.read(reminderServiceProvider).requestPermissionOrOpenSettings().then((_) => _refreshPermissions()),
              ),
            ),
          SectionHeader(l.securitySection),
          card([
            ListTile(
              leading: const Icon(Icons.lock_outline),
              title: Text(l.appPin),
              subtitle: Text(settings.pinEnabled ? l.appPinOn : l.appPinOff),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                if (!settings.pinEnabled) {
                  context.push<void>('/settings/pin?mode=create');
                } else {
                  showModalBottomSheet<void>(
                    context: context,
                    builder: (ctx) => SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListTile(
                            leading: const Icon(Icons.edit_outlined),
                            title: Text(l.changePin),
                            onTap: () {
                              Navigator.pop(ctx);
                              context.push<void>('/settings/pin?mode=change');
                            },
                          ),
                          ListTile(
                            leading: const Icon(Icons.lock_open, color: AppColors.danger),
                            title: Text(l.removePin, style: const TextStyle(color: AppColors.danger)),
                            onTap: () {
                              Navigator.pop(ctx);
                              context.push<void>('/settings/pin?mode=remove');
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                }
              },
            ),
            const Divider(),
            SwitchListTile(
              secondary: const Icon(Icons.fingerprint),
              title: Text(l.fingerprintUnlock),
              subtitle: settings.pinEnabled ? null : Text(l.fingerprintNeedsPin),
              value: settings.biometricEnabled,
              onChanged: settings.pinEnabled ? _toggleBiometric : null,
            ),
          ]),
          SectionHeader(l.backupSection),
          card([
            ListTile(
              key: const ValueKey('open-backup'),
              leading: Icon(pending > 0 ? Icons.cloud_upload_outlined : Icons.cloud_done_outlined),
              title: Text(l.backupTitle),
              subtitle: pending > 0 ? Text(f.digits(l.pendingChanges(pending))) : null,
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push<void>('/settings/backup'),
            ),
          ]),
          SectionHeader(l.dataSection),
          card([
            ListTile(
              key: const ValueKey('open-products'),
              leading: const Icon(Icons.grass),
              title: Text(l.productsTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push<void>('/settings/products'),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.category_outlined),
              title: Text(l.expenseCategoriesTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push<void>('/settings/categories'),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.delete_sweep_outlined),
              title: Text(l.deletedRecords),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push<void>('/settings/deleted'),
            ),
          ]),
          SectionHeader(l.about),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.appTitle, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(l.aboutText, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: 6),
                  Text(l.version('1.2.0'), style: Theme.of(context).textTheme.bodySmall),
                  Text(f.dateTime(DateTime.now()), style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
