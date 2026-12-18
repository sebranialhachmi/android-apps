package com.bilalapps.hadith_daily

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import java.util.Calendar

/**
 * ويدجت "حديث اليوم": يختار حديثًا بحسب تاريخ اليوم بنفس طريقة التطبيق (dayIndex في lib/hadith.dart)
 * من res/values/hadith.xml، فيتغيّر كل يوم دون فتح التطبيق ودون أي إذن.
 */
class HadithWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        val texts = context.resources.getStringArray(R.array.hadith_text)
        val sources = context.resources.getStringArray(R.array.hadith_source)
        val c = Calendar.getInstance()
        val key = c.get(Calendar.YEAR) * 372 + (c.get(Calendar.MONTH) + 1) * 31 + c.get(Calendar.DAY_OF_MONTH)
        val i = key % texts.size

        val open = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val pending = PendingIntent.getActivity(
            context, 0, open,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        for (id in ids) {
            val views = RemoteViews(context.packageName, R.layout.hadith_widget).apply {
                setTextViewText(R.id.widget_text, "«${texts[i]}»")
                setTextViewText(R.id.widget_source, sources[i])
                setOnClickPendingIntent(R.id.widget_root, pending)
            }
            manager.updateAppWidget(id, views)
        }
    }
}
