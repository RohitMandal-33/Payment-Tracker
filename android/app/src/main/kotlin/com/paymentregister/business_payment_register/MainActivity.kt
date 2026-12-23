package com.paymentregister.business_payment_register

import android.content.ActivityNotFoundException
import android.content.ContentUris
import android.content.ContentValues
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.provider.Settings
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// local_auth (fingerprint) needs a FragmentActivity.
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "business_payment_register/settings")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openNotificationSettings" -> {
                        openNotificationSettings()
                        result.success(null)
                    }
                    // With the app PIN on, the recent-apps screen shows a blank card
                    // instead of the last screen's amounts. Screenshots still work.
                    // Android 13 and later only.
                    "setHideInRecents" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            setRecentsScreenshotEnabled(call.arguments != true)
                        }
                        result.success(null)
                    }
                    // Opens the dialler or a drafted message. The owner presses
                    // call or send there, so no permission is needed.
                    "dial" -> result.success(
                        open(Intent(Intent.ACTION_DIAL, Uri.fromParts("tel", call.argument<String>("number")!!, null))),
                    )
                    "message" -> result.success(
                        open(
                            Intent(Intent.ACTION_SENDTO, Uri.fromParts("smsto", call.argument<String>("number")!!, null))
                                .putExtra("sms_body", call.argument<String>("body") ?: ""),
                        ),
                    )
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "business_payment_register/auto_backup")
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "save" -> result.success(
                            saveAutoBackup(
                                call.argument<String>("fileName")!!,
                                call.argument<ByteArray>("bytes")!!,
                                call.argument<Int>("keep") ?: 7,
                            ),
                        )
                        "latest" -> result.success(autoBackups().firstOrNull()?.modifiedMs)
                        else -> result.notImplemented()
                    }
                } catch (e: Exception) {
                    result.error("auto_backup_failed", e.message, null)
                }
            }
    }

    private class AutoBackupFile(val uri: Uri, val name: String, val modifiedMs: Long)

    // Download/Business Payment Register/. Files there stay on the phone even
    // if the app is uninstalled, and Android needs no permission to write them.
    private val autoBackupFolder = Environment.DIRECTORY_DOWNLOADS + "/Business Payment Register/"

    /** This app's automatic backup files, newest first. Android only lists the app's own files. */
    private fun autoBackups(): List<AutoBackupFile> {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return emptyList()
        val collection = MediaStore.Downloads.EXTERNAL_CONTENT_URI
        val found = mutableListOf<AutoBackupFile>()
        contentResolver.query(
            collection,
            arrayOf(
                MediaStore.MediaColumns._ID,
                MediaStore.MediaColumns.DISPLAY_NAME,
                MediaStore.MediaColumns.DATE_MODIFIED,
            ),
            "${MediaStore.MediaColumns.RELATIVE_PATH} = ? AND ${MediaStore.MediaColumns.DISPLAY_NAME} LIKE ?",
            arrayOf(autoBackupFolder, "auto-backup-%"),
            "${MediaStore.MediaColumns.DISPLAY_NAME} DESC",
        )?.use { c ->
            while (c.moveToNext()) {
                found += AutoBackupFile(
                    ContentUris.withAppendedId(collection, c.getLong(0)),
                    c.getString(1),
                    c.getLong(2) * 1000,
                )
            }
        }
        return found
    }

    /** Writes today's file (replacing an earlier copy from today) and keeps the newest [keep] days. */
    private fun saveAutoBackup(fileName: String, bytes: ByteArray, keep: Int): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return false
        val existing = autoBackups()
        val target = existing.firstOrNull { it.name == fileName }?.uri
            ?: contentResolver.insert(
                MediaStore.Downloads.EXTERNAL_CONTENT_URI,
                ContentValues().apply {
                    put(MediaStore.MediaColumns.DISPLAY_NAME, fileName)
                    put(MediaStore.MediaColumns.MIME_TYPE, "application/json")
                    put(MediaStore.MediaColumns.RELATIVE_PATH, autoBackupFolder)
                    put(MediaStore.MediaColumns.IS_PENDING, 1)
                },
            )
            ?: return false
        contentResolver.openOutputStream(target, "wt")?.use { it.write(bytes) } ?: return false
        contentResolver.update(
            target,
            ContentValues().apply { put(MediaStore.MediaColumns.IS_PENDING, 0) },
            null,
            null,
        )
        val keepNames = (existing.map { it.name } + fileName).distinct().sortedDescending().take(keep).toSet()
        existing.filter { it.name !in keepNames }.forEach { contentResolver.delete(it.uri, null, null) }
        return true
    }

    private fun open(intent: Intent): Boolean = try {
        startActivity(intent)
        true
    } catch (e: ActivityNotFoundException) {
        false
    }

    // Once Android stops showing the permission prompt, notifications can
    // only be switched on from the app's settings page.
    private fun openNotificationSettings() {
        val appDetails = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName"))
        val target = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
        } else {
            appDetails
        }
        try {
            startActivity(target)
        } catch (e: ActivityNotFoundException) {
            startActivity(appDetails)
        }
    }
}
