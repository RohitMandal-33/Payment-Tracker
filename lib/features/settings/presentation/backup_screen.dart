import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

import '../../../app/localization/l10n.dart';
import '../../../app/providers.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/backup/cloud_config.dart';
import '../../../core/backup/cloud_sync_service.dart';
import '../../../core/backup/local_backup_service.dart';
import '../../../core/backup/record_merger.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/common.dart';
import '../../../shared/widgets/dialogs.dart';

String syncErrorText(SyncException e, AppLocalizations l) => switch (e.code) {
  SyncErrorCode.offline => l.errorOffline,
  SyncErrorCode.signedOut => l.errorSignedOut,
  SyncErrorCode.server => l.errorServer,
  SyncErrorCode.integrity => l.errorIntegrity,
  SyncErrorCode.unknown => l.errorUnknown,
};

class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _authBusy = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _auth({required bool create}) async {
    final l = context.l10n;
    final email = _email.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      showSnack(context, l.invalidEmail, error: true);
      return;
    }
    if (_password.text.length < 8) {
      showSnack(context, l.passwordTooShort, error: true);
      return;
    }
    setState(() => _authBusy = true);
    final auth = ref.read(cloudAuthProvider);
    try {
      if (create) {
        final ready = await auth.signUp(email, _password.text);
        if (!mounted) return;
        if (!ready) {
          showSnack(context, l.accountCreated);
          return;
        }
      } else {
        await auth.signIn(email, _password.text);
      }
      _password.clear();
      // First sync pulls anything already in the account (restore on a new
      // phone) and then uploads this phone's records.
      await _runSync();
    } on AuthException catch (e) {
      if (mounted) showSnack(context, l.signInFailed(e.message), error: true);
    } catch (e) {
      if (mounted) showSnack(context, l.signInFailed(SyncException.from(e).code.name), error: true);
    } finally {
      if (mounted) setState(() => _authBusy = false);
    }
  }

  Future<void> _runSync({bool fullRestore = false}) async {
    final l = context.l10n;
    try {
      final report = await ref.read(syncControllerProvider.notifier).syncNow(fullRestore: fullRestore);
      if (!mounted || report == null) return;
      showSnack(
        context,
        fullRestore ? context.fmt.digits(l.restoreSucceeded(report.pulled.applied)) : l.backupSucceeded,
      );
    } on SyncException catch (e) {
      if (mounted) showSnack(context, l.lastBackupFailed(syncErrorText(e, l)), error: true);
    }
  }

  Future<void> _restoreFromCloud() async {
    final l = context.l10n;
    final ok = await confirmDialog(
      context,
      title: l.restoreFromCloud,
      message: l.restoreFromCloudMessage,
      confirmLabel: l.restore,
    );
    if (ok && mounted) await _runSync(fullRestore: true);
  }

  Future<void> _saveFile() async {
    final l = context.l10n;
    try {
      final doc = await ref.read(localBackupServiceProvider).export();
      final saved = await FilePicker.saveFile(
        fileName: doc.fileName,
        bytes: utf8.encode(doc.json),
        mimeType: 'application/json',
        dialogTitle: l.saveBackupFile,
      );
      if (saved != null && mounted) showSnack(context, l.backupFileSaved);
    } catch (_) {
      if (mounted) showSnack(context, l.exportFailed, error: true);
    }
  }

  Future<void> _shareFile() async {
    final l = context.l10n;
    try {
      final doc = await ref.read(localBackupServiceProvider).export();
      await ref.read(exportServiceProvider).shareBytes(utf8.encode(doc.json), doc.fileName, 'application/json');
    } catch (_) {
      if (mounted) showSnack(context, l.exportFailed, error: true);
    }
  }

  Future<void> _restoreFile() async {
    final l = context.l10n;
    final f = context.fmt;
    final service = ref.read(localBackupServiceProvider);
    final files = await FilePicker.pickFiles(type: FileType.any);
    if (files.isEmpty || !mounted) return;
    try {
      final content = utf8.decode(await files.first.readAsBytes());
      final preview = service.parse(content);
      if (!mounted) return;
      final ok = await confirmDialog(
        context,
        title: l.restoreFileTitle,
        message: f.digits(
          l.restoreFileSummary(
            f.dateTime(preview.createdAt),
            preview.counts['people'] ?? 0,
            preview.counts['payments'] ?? 0,
            preview.counts['business_expenses'] ?? 0,
          ),
        ),
        confirmLabel: l.restore,
      );
      if (!ok || !mounted) return;
      final result = await service.restore(preview);
      if (mounted) showSnack(context, context.fmt.digits(l.restoreSucceeded(result.applied)));
    } on BackupValidationException catch (e) {
      if (!mounted) return;
      final text = switch (e.problem) {
        BackupProblem.notABackup => l.backupErrorNotABackup,
        BackupProblem.newerVersion => l.backupErrorNewerVersion,
        BackupProblem.checksumMismatch || BackupProblem.countMismatch => l.backupErrorChecksum,
        BackupProblem.invalidRecord || BackupProblem.duplicateRecord => l.backupErrorInvalid,
      };
      showSnack(context, text, error: true);
    } on MergeIntegrityException {
      if (mounted) showSnack(context, l.restoreErrorIntegrity, error: true);
    } on FormatException {
      if (mounted) showSnack(context, l.backupErrorNotABackup, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final f = context.fmt;
    final theme = Theme.of(context);
    final auth = ref.watch(cloudAuthProvider);
    final user = ref.watch(cloudUserProvider).value;
    final pending = ref.watch(pendingBackupCountProvider).value ?? 0;
    final meta = ref.watch(syncMetadataProvider).value;
    final settings = ref.watch(settingsProvider).value;
    final syncState = ref.watch(syncControllerProvider);

    final lastError = SyncException.decode(meta?.lastError);
    final signedIn = user != null;

    // Overall status.
    late final IconData icon;
    late final Color color, background;
    late final String title;
    String? detail;
    if (signedIn && lastError != null) {
      icon = Icons.cloud_off_outlined;
      color = AppColors.danger;
      background = AppColors.dangerBg;
      title = l.lastBackupFailed(syncErrorText(lastError, l));
      if (meta?.lastSuccessfulBackupAt != null) detail = l.lastBackupAt(f.dateTime(meta!.lastSuccessfulBackupAt!));
      if (lastError.detail != null && lastError.detail!.isNotEmpty) {
        detail = [?detail, l.errorDetails(lastError.detail!)].join('\n');
      }
    } else if (signedIn && pending == 0 && meta?.lastSuccessfulBackupAt != null) {
      icon = Icons.cloud_done_outlined;
      color = AppColors.success;
      background = AppColors.successBg;
      title = l.backupAllSafe;
      detail = l.lastBackupAt(f.dateTime(meta!.lastSuccessfulBackupAt!));
    } else if (signedIn && pending > 0) {
      icon = Icons.cloud_upload_outlined;
      color = AppColors.warning;
      background = AppColors.warningBg;
      title = context.fmt.digits(l.pendingChanges(pending));
      if (meta?.lastSuccessfulBackupAt != null) detail = l.lastBackupAt(f.dateTime(meta!.lastSuccessfulBackupAt!));
    } else {
      icon = Icons.cloud_off_outlined;
      color = AppColors.warning;
      background = AppColors.warningBg;
      title = l.neverBackedUp;
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.backupTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          Card(
            color: background,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(icon, color: color, size: 34),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: theme.textTheme.titleMedium?.copyWith(color: color)),
                        if (detail != null) SelectableText(detail, style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SectionHeader(l.cloudBackup),
          if (!auth.isConfigured)
            InfoBanner(message: '${l.cloudNotConfigured}\n\n(${CloudConfig.diagnostic})')
          else if (!signedIn)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l.signInToBackup, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autocorrect: false,
                      decoration: InputDecoration(labelText: l.email, prefixIcon: const Icon(Icons.email_outlined)),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _password,
                      obscureText: true,
                      decoration: InputDecoration(labelText: l.password, prefixIcon: const Icon(Icons.key_outlined)),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _authBusy ? null : () => _auth(create: false),
                      child: _authBusy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                            )
                          : Text(l.signIn),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: _authBusy ? null : () => _auth(create: true),
                      child: Text(l.createAccount),
                    ),
                  ],
                ),
              ),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(l.signedInAs(user.email ?? ''), style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      key: const ValueKey('backup-now'),
                      onPressed: syncState.running ? null : _runSync,
                      icon: syncState.running
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                            )
                          : Icon(lastError != null ? Icons.refresh : Icons.cloud_upload_outlined),
                      label: Text(syncState.running ? l.backingUp : (lastError != null ? l.retry : l.backupNow)),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: syncState.running ? null : _restoreFromCloud,
                      icon: const Icon(Icons.cloud_download_outlined),
                      label: Text(l.restoreFromCloud),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l.autoBackup),
                      subtitle: Text(l.autoBackupDescription),
                      value: settings?.autoBackupEnabled ?? true,
                      onChanged: (v) => ref
                          .read(settingsRepositoryProvider)
                          .update(AppSettingsCompanion(autoBackupEnabled: Value(v))),
                    ),
                    TextButton.icon(
                      onPressed: () => ref.read(cloudAuthProvider).signOut(),
                      icon: const Icon(Icons.logout),
                      label: Text(l.signOut),
                    ),
                  ],
                ),
              ),
            ),
          SectionHeader(l.localBackup),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.localBackupDescription, style: theme.textTheme.bodyMedium),
                  if (meta?.lastLocalExportAt != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        l.lastFileBackup(f.dateTime(meta!.lastLocalExportAt!)),
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    key: const ValueKey('save-backup-file'),
                    onPressed: _saveFile,
                    icon: const Icon(Icons.save_alt),
                    label: Text(l.saveBackupFile),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _shareFile,
                    icon: const Icon(Icons.ios_share),
                    label: Text(l.shareBackupFile),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _restoreFile,
                    icon: const Icon(Icons.upload_file),
                    label: Text(l.restoreFromFile),
                  ),
                ],
              ),
            ),
          ),
          SectionHeader(l.autoBackupFileTitle),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.autoBackupFileBody, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 6),
                  ValueListenableBuilder<DateTime?>(
                    valueListenable: ref.watch(autoBackupServiceProvider).lastSaved,
                    builder: (context, last, _) => Text(
                      last == null ? l.autoBackupFileNone : l.autoBackupFileLast(f.dateTime(last)),
                      key: const ValueKey('auto-backup-last'),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
