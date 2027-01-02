package com.mcanererdem.zikirmatik

import android.content.Context
import android.content.Intent
import es.antonborri.home_widget.HomeWidgetPlugin
import java.util.UUID

object WidgetActionGuard {
    const val ACTION_INCREMENT = "INCREMENT_COUNTER"
    const val ACTION_RESET = "RESET_COUNTER"
    const val EXTRA_TOKEN = "widget_action_token"
    const val PREF_TOKEN = "widget_action_token"

    fun isCountAction(action: String?): Boolean {
        return action == ACTION_INCREMENT || action == ACTION_RESET
    }

    fun ensureToken(context: Context): String {
        val data = HomeWidgetPlugin.getData(context)
        val existing = data.getString(PREF_TOKEN, null)
        if (!existing.isNullOrEmpty()) return existing
        val created = UUID.randomUUID().toString()
        data.edit().putString(PREF_TOKEN, created).apply()
        return created
    }

    fun shouldApplyCountAction(context: Context, intent: Intent): Boolean {
        if (!isCountAction(intent.action)) return false
        val expected = HomeWidgetPlugin.getData(context).getString(PREF_TOKEN, null)
        val token = intent.getStringExtra(EXTRA_TOKEN)
        if (expected.isNullOrEmpty() || token.isNullOrEmpty()) return false
        return token == expected
    }
}
