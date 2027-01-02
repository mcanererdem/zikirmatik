package com.mcanererdem.zikirmatik

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin
import com.mcanererdem.zikirmatik.R

class ZikrWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        // Count actions are handled only by the non-exported action receiver.
    }

    fun updateWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int
    ) {
        val widgetData = HomeWidgetPlugin.getData(context)
        val counter = widgetData.getInt("counter", 0)
        val labelToday = widgetData.getString("label_today", null) ?: "Bugün"
        val labelTotal = widgetData.getString("label_total", null) ?: "Toplam"
        val labelStreak = widgetData.getString("label_streak", null) ?: "Seri"
        val labelTitle = widgetData.getString("label_title", null) ?: "Tasbih Counter"
        val token = WidgetActionGuard.ensureToken(context)

        val views = RemoteViews(context.packageName, R.layout.zikr_widget)
        views.setTextViewText(R.id.widget_title, labelTitle)
        views.setTextViewText(R.id.widget_counter, counter.toString())

        val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE

        val incIntent = Intent(context, ZikrWidgetActionReceiver::class.java).apply {
            action = WidgetActionGuard.ACTION_INCREMENT
            putExtra(WidgetActionGuard.EXTRA_TOKEN, token)
        }
        val incPending = PendingIntent.getBroadcast(context, 100, incIntent, flags)
        views.setOnClickPendingIntent(R.id.widget_increment, incPending)

        val resetIntent = Intent(context, ZikrWidgetActionReceiver::class.java).apply {
            action = WidgetActionGuard.ACTION_RESET
            putExtra(WidgetActionGuard.EXTRA_TOKEN, token)
        }
        val resetPending = PendingIntent.getBroadcast(context, 101, resetIntent, flags)
        views.setOnClickPendingIntent(R.id.widget_reset, resetPending)

        appWidgetManager.updateAppWidget(appWidgetId, views)
    }
}
