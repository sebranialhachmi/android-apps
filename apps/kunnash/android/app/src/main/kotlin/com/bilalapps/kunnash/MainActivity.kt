package com.bilalapps.kunnash

import android.content.ComponentName
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/// قناة صغيرة لإعدادات البطارية: بعض الهواتف (هونر، شاومي، هواوي...) تؤخر تذكيرات
/// التطبيقات المغلقة حتى تُفتح، إلا إذا جُعل التطبيق «غير مقيّد» في البطارية.
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kunnash/battery").setMethodCallHandler { call, result ->
            when (call.method) {
                "isIgnoringBatteryOptimizations" -> {
                    val pm = getSystemService(POWER_SERVICE) as PowerManager
                    result.success(Build.VERSION.SDK_INT < 23 || pm.isIgnoringBatteryOptimizations(packageName))
                }
                "openBatterySettings" -> result.success(openFirst(listOf(
                    Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS),
                    Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName")),
                )))
                "openAppSettings" -> result.success(openFirst(listOf(
                    Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName")),
                )))
                "manufacturer" -> result.success(Build.MANUFACTURER ?: "")
                "info" -> result.success(mapOf("maker" to (Build.MANUFACTURER ?: ""), "brand" to (Build.BRAND ?: ""), "model" to (Build.MODEL ?: ""), "sdk" to Build.VERSION.SDK_INT, "release" to (Build.VERSION.RELEASE ?: "")))
                // صفحة «تشغيل التطبيقات» / «التشغيل التلقائي» حسب نوع الهاتف: بدونها لا يستطيع التذكير إيقاظ التطبيق المغلق.
                "openAutostart" -> result.success(openFirst(autostartIntents() + listOf(
                    Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.parse("package:$packageName")),
                )))
                else -> result.notImplemented()
            }
        }
    }

    private fun component(pkg: String, cls: String) = Intent().setComponent(ComponentName(pkg, cls))

    private fun autostartIntents(): List<Intent> = listOf(
        // هونر (MagicOS)
        component("com.hihonor.systemmanager", "com.hihonor.systemmanager.startupmgr.ui.StartupNormalAppListActivity"),
        component("com.hihonor.systemmanager", "com.hihonor.systemmanager.appcontrol.activity.StartupAppControlActivity"),
        // هواوي (EMUI/HarmonyOS)
        component("com.huawei.systemmanager", "com.huawei.systemmanager.startupmgr.ui.StartupNormalAppListActivity"),
        component("com.huawei.systemmanager", "com.huawei.systemmanager.appcontrol.activity.StartupAppControlActivity"),
        component("com.huawei.systemmanager", "com.huawei.systemmanager.optimize.process.ProtectActivity"),
        // شاومي
        component("com.miui.securitycenter", "com.miui.permcenter.autostart.AutoStartManagementActivity"),
        // أوبو وريلمي ووان بلس
        component("com.coloros.safecenter", "com.coloros.safecenter.permission.startup.StartupAppListActivity"),
        component("com.coloros.safecenter", "com.coloros.safecenter.startupapp.StartupAppListActivity"),
        component("com.oplus.safecenter", "com.oplus.safecenter.permission.startup.StartupAppListActivity"),
        // فيفو
        component("com.vivo.permissionmanager", "com.vivo.permissionmanager.activity.BgStartUpManagerActivity"),
        component("com.iqoo.secure", "com.iqoo.secure.ui.phoneoptimize.AddWhiteListActivity"),
    )

    private fun openFirst(intents: List<Intent>): Boolean {
        for (i in intents) {
            try {
                i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                startActivity(i)
                return true
            } catch (_: Exception) {
            }
        }
        return false
    }
}
