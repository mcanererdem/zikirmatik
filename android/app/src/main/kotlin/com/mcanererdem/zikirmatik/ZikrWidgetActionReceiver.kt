package com.mcanererdem.zikirmatik

import android.appwidget.AppWidgetManager
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import es.antonborri.home_widget.HomeWidgetPlugin

class ZikrWidgetActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (!WidgetActionGuard.shouldApplyCountAction(context, intent)) {
            return
        }
        when (intent.action) {
            WidgetActionGuard.ACTION_INCREMENT -> increment(context)
            WidgetActionGuard.ACTION_RESET -> reset(context)
        }
    }

    private fun increment(context: Context) {
        val data = HomeWidgetPlugin.getData(context)
        val cur = data.getInt("counter", 0)
        val today = data.getInt("today_count", 0)
        val total = data.getInt("total_count", 0)
        val pending = data.getInt("widget_pending_delta", 0)
        data.edit()
            .putInt("counter", cur + 1)
            .putInt("today_count", today + 1)
            .putInt("total_count", total + 1)
            .putInt("widget_pending_delta", pending + 1)
            .apply()
        refreshWidgets(context)
    }

    private fun reset(context: Context) {
        val data = HomeWidgetPlugin.getData(context)
        data.edit()
            .putInt("counter", 0)
            .putBoolean("widget_pending_reset", true)
            .apply()
        refreshWidgets(context)
    }

    private fun refreshWidgets(context: Context) {
        val appWidgetManager = AppWidgetManager.getInstance(context)
        val ids = appWidgetManager.getAppWidgetIds(
            ComponentName(context, ZikrWidgetProvider::class.java)
        )
        val provider = ZikrWidgetProvider()
        for (appWidgetId in ids) {
            provider.updateWidget(context, appWidgetManager, appWidgetId)
        }
    }
}
