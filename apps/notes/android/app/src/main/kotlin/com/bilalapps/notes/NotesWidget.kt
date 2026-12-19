package com.bilalapps.notes

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider
import org.json.JSONArray

/** ودجت الشاشة الرئيسية: أول أربع ملاحظات (المثبّتة أولًا). */
class NotesWidget : HomeWidgetProvider() {
    private val rows = intArrayOf(R.id.n0, R.id.n1, R.id.n2, R.id.n3)
    private val titles = intArrayOf(R.id.n0_t, R.id.n1_t, R.id.n2_t, R.id.n3_t)
    private val bodies = intArrayOf(R.id.n0_b, R.id.n1_b, R.id.n2_b, R.id.n3_b)

    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray, widgetData: SharedPreferences) {
        val json = widgetData.getString("notes", "[]") ?: "[]"
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName) ?: Intent()
        val pending = PendingIntent.getActivity(context, 0, launch, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.notes_widget)
            var count = 0
            try {
                val arr = JSONArray(json)
                count = minOf(arr.length(), rows.size)
                for (i in 0 until count) {
                    val n = arr.getJSONObject(i)
                    views.setViewVisibility(rows[i], View.VISIBLE)
                    views.setTextViewText(titles[i], n.optString("t"))
                    views.setTextViewText(bodies[i], n.optString("b"))
                }
            } catch (e: Exception) {
                count = 0
            }
            for (i in count until rows.size) views.setViewVisibility(rows[i], View.GONE)
            views.setViewVisibility(R.id.w_empty, if (count == 0) View.VISIBLE else View.GONE)
            views.setOnClickPendingIntent(R.id.widget_root, pending)
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
