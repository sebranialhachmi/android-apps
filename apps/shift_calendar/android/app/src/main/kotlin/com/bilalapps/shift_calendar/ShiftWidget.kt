package com.bilalapps.shift_calendar

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.graphics.Color
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar

/**
 * ودجت الشاشة الرئيسية: دوام اليوم والأيام الأربعة التالية.
 * التطبيق يحفظ الشهرين القادمين، والودجت يختار اليوم بنفسه فيبقى صحيحًا دون فتح التطبيق.
 */
class ShiftWidget : HomeWidgetProvider() {
    private val dayNames = arrayOf("الأحد", "الإثنين", "الثلاثاء", "الأربعاء", "الخميس", "الجمعة", "السبت")

    private fun ymd(c: Calendar) =
        String.format("%04d-%02d-%02d", c.get(Calendar.YEAR), c.get(Calendar.MONTH) + 1, c.get(Calendar.DAY_OF_MONTH))

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        val byDate = HashMap<String, JSONObject>()
        try {
            val arr = JSONArray(widgetData.getString("days", "[]") ?: "[]")
            for (i in 0 until arr.length()) {
                val o = arr.getJSONObject(i)
                byDate[o.getString("d")] = o
            }
        } catch (e: Exception) {
            // نعرض القيم الافتراضية
        }
        val today = byDate[ymd(Calendar.getInstance())]
        val title = if (today == null) {
            "افتح التطبيق لتحديث التقويم"
        } else {
            val label = today.optString("l")
            if (label == "راحة") "اليوم راحة" else "اليوم دوام $label"
        }
        val time = today?.optString("h") ?: ""
        val cellIds = intArrayOf(R.id.c1, R.id.c2, R.id.c3, R.id.c4)
        val nameIds = intArrayOf(R.id.n1, R.id.n2, R.id.n3, R.id.n4)
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName) ?: Intent()
        val pending = PendingIntent.getActivity(context, 0, launch, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.shift_widget)
            views.setTextViewText(R.id.w_title, title)
            views.setTextViewText(R.id.w_time, if (time.isEmpty()) "" else "يبدأ $time")
            val c = Calendar.getInstance()
            for (i in 0 until 4) {
                c.add(Calendar.DAY_OF_MONTH, 1)
                val o = byDate[ymd(c)]
                views.setTextViewText(nameIds[i], if (i == 0) "غدًا" else dayNames[c.get(Calendar.DAY_OF_WEEK) - 1])
                views.setTextViewText(cellIds[i], o?.optString("x") ?: "-")
                try {
                    views.setInt(cellIds[i], "setBackgroundColor", Color.parseColor(o?.optString("c") ?: "#55FFFFFF"))
                } catch (e: Exception) {
                    // لون غير صالح: نترك الخلفية
                }
            }
            views.setOnClickPendingIntent(R.id.widget_root, pending)
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
