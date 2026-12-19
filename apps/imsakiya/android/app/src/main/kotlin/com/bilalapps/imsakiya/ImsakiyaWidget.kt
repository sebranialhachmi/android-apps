package com.bilalapps.imsakiya

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import java.util.Calendar

/**
 * ودجت الشاشة الرئيسية: الإمساك والإفطار لليوم.
 * التطبيق يحفظ جدول الثلاثين يومًا كاملًا، والودجت يختار سطر اليوم بنفسه،
 * فيبقى صحيحًا حتى لو لم يُفتح التطبيق كل يوم.
 */
class ImsakiyaWidget : HomeWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        val city = widgetData.getString("city", "") ?: ""
        val table = widgetData.getString("table", "[]") ?: "[]"
        val start = widgetData.getString("start", "") ?: ""
        val now = Calendar.getInstance()
        val today = String.format("%04d-%02d-%02d", now.get(Calendar.YEAR), now.get(Calendar.MONTH) + 1, now.get(Calendar.DAY_OF_MONTH))
        var title = "إمساكية رمضان"
        var imsak = "--"
        var iftar = "--"
        try {
            val arr = JSONArray(table)
            for (i in 0 until arr.length()) {
                val row = arr.getJSONObject(i)
                if (row.getString("d") == today) {
                    title = "اليوم ${i + 1} من رمضان"
                    imsak = row.getString("i")
                    iftar = row.getString("m")
                    break
                }
            }
            if (imsak == "--" && start.isNotEmpty() && today < start) {
                val p = start.split("-")
                val s = Calendar.getInstance()
                s.set(p[0].toInt(), p[1].toInt() - 1, p[2].toInt(), 0, 0, 0)
                val t = Calendar.getInstance()
                t.set(now.get(Calendar.YEAR), now.get(Calendar.MONTH), now.get(Calendar.DAY_OF_MONTH), 0, 0, 0)
                val days = ((s.timeInMillis - t.timeInMillis + 43200000L) / 86400000L).toInt()
                title = if (days == 1) "رمضان غدًا بإذن الله" else "باقي $days يومًا على رمضان"
                imsak = widgetData.getString("today_imsak", "--") ?: "--"
                iftar = widgetData.getString("today_maghrib", "--") ?: "--"
            } else if (imsak == "--") {
                title = "عيد مبارك"
            }
        } catch (e: Exception) {
            // نعرض القيم الافتراضية
        }
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName) ?: Intent()
        val pending = PendingIntent.getActivity(context, 0, launch, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.imsakiya_widget).apply {
                setTextViewText(R.id.w_title, title)
                setTextViewText(R.id.w_city, city)
                setTextViewText(R.id.w_imsak, imsak)
                setTextViewText(R.id.w_iftar, iftar)
                setOnClickPendingIntent(R.id.widget_root, pending)
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
