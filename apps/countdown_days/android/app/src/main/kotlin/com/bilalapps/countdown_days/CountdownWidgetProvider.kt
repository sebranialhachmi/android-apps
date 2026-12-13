package com.bilalapps.countdown_days

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.util.Calendar
import kotlin.math.roundToLong

/**
 * ويدجت الشاشة الرئيسية: يعرض اسم المناسبة المثبتة وعدد الأيام المتبقية.
 * يحسب الأيام هنا (وليس في Flutter) حتى يتحدث الرقم كل يوم دون فتح التطبيق.
 */
class CountdownWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val title = widgetData.getString("title", null) ?: "أضف مناسبة"
        val target = widgetData.getString("target", null)?.toLongOrNull()

        val count: String
        val unit: String
        if (target == null) {
            count = "—"
            unit = ""
        } else {
            val today = Calendar.getInstance().apply {
                set(Calendar.HOUR_OF_DAY, 0); set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 0); set(Calendar.MILLISECOND, 0)
            }.timeInMillis
            val days = ((target - today) / 86_400_000.0).roundToLong()
            when {
                days == 0L -> { count = "اليوم"; unit = "" }
                days < 0L -> { count = "${-days}"; unit = "يوم مضى" }
                days == 1L -> { count = "1"; unit = "يوم" }
                days <= 10L -> { count = "$days"; unit = "أيام" }
                else -> { count = "$days"; unit = "يومًا" }
            }
        }

        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.countdown_widget).apply {
                setTextViewText(R.id.widget_title, title)
                setTextViewText(R.id.widget_count, count)
                setTextViewText(R.id.widget_unit, unit)
                setOnClickPendingIntent(
                    R.id.widget_root,
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
                )
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
