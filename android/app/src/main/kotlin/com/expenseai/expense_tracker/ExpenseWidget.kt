package com.expenseai.expense_tracker

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.widget.RemoteViews

/**
 * ExpenseAI — Small home-screen widget (2×1)
 * Shows today's spending only.
 */
class ExpenseWidget : AppWidgetProvider() {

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
        if (intent.action == ACTION_WIDGET_CLICK) {
            // Open app main activity
            val launchIntent = context.packageManager
                .getLaunchIntentForPackage(context.packageName)
            launchIntent?.flags =
                Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            if (launchIntent != null) context.startActivity(launchIntent)
        }
    }

    companion object {
        const val ACTION_WIDGET_CLICK = "com.expenseai.expense_tracker.WIDGET_CLICK"

        fun updateAllWidgets(context: Context) {
            val manager = AppWidgetManager.getInstance(context)

            // Refresh Small widget
            val smallComponent = ComponentName(context, ExpenseWidget::class.java)
            manager.getAppWidgetIds(smallComponent).forEach {
                updateWidget(context, manager, it)
            }

            // Refresh Medium widget
            val mediumComponent =
                ComponentName(context, ExpenseWidgetMedium::class.java)
            manager.getAppWidgetIds(mediumComponent).forEach {
                ExpenseWidgetMedium.updateWidget(context, manager, it)
            }

            // Refresh Large widget
            val largeComponent =
                ComponentName(context, ExpenseWidgetLarge::class.java)
            manager.getAppWidgetIds(largeComponent).forEach {
                ExpenseWidgetLarge.updateWidget(context, manager, it)
            }
        }

        fun updateWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs = getPrefs(context)
            val todaySpend = prefs.getString("widget_today_spend", "₹0") ?: "₹0"
            val isDark = isSystemDark(context)

            val views = RemoteViews(context.packageName, R.layout.widget_small)

            // Set today's spend
            views.setTextViewText(R.id.tv_today_spend, todaySpend)
            views.setTextViewText(R.id.tv_today_label, "Today")

            // Apply theme colors
            val bgColor = if (isDark) Color.parseColor("#CC0C1126") else Color.parseColor("#CCFFFFFF")
            val textColor = if (isDark) Color.WHITE else Color.parseColor("#1A1A2E")
            val subColor = if (isDark) Color.parseColor("#99FFFFFF") else Color.parseColor("#66000000")

            views.setInt(R.id.widget_root, "setBackgroundColor", bgColor)
            views.setTextColor(R.id.tv_today_spend, textColor)
            views.setTextColor(R.id.tv_today_label, subColor)

            // Click to open app
            val clickIntent = Intent(context, ExpenseWidget::class.java).apply {
                action = ACTION_WIDGET_CLICK
            }
            val pendingIntent = PendingIntent.getBroadcast(
                context, 0, clickIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }

        class WidgetValues(private val data: org.json.JSONObject) {
            fun getString(key: String, fallback: String): String =
                data.optString(key.removePrefix("widget_"), "—")
        }
        fun getPrefs(context: Context): WidgetValues = WidgetValues(try {
            SecureNativeStore.read(context,"widget")
        } catch (_: Exception) { org.json.JSONObject() })

        fun isSystemDark(context: Context): Boolean {
            val uiMode = context.resources.configuration.uiMode and
                    android.content.res.Configuration.UI_MODE_NIGHT_MASK
            return uiMode == android.content.res.Configuration.UI_MODE_NIGHT_YES
        }
    }
}

/**
 * ExpenseAI — Medium home-screen widget (3×2)
 * Shows today's spending + remaining budget.
 */
class ExpenseWidgetMedium : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        fun updateWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs = ExpenseWidget.getPrefs(context)
            val todaySpend = prefs.getString("widget_today_spend", "₹0") ?: "₹0"
            val budgetRemaining = prefs.getString("widget_budget_remaining", "₹0") ?: "₹0"
            val budgetPercent = prefs.getString("widget_budget_percent", "0%") ?: "0%"
            val isDark = ExpenseWidget.isSystemDark(context)

            val views = RemoteViews(context.packageName, R.layout.widget_medium)

            views.setTextViewText(R.id.tv_today_spend, todaySpend)
            views.setTextViewText(R.id.tv_budget_remaining, budgetRemaining)
            views.setTextViewText(R.id.tv_budget_percent, budgetPercent)

            val textColor = if (isDark) Color.WHITE else Color.parseColor("#1A1A2E")
            val subColor = if (isDark) Color.parseColor("#99FFFFFF") else Color.parseColor("#66000000")

            views.setTextColor(R.id.tv_today_spend, textColor)
            views.setTextColor(R.id.tv_today_label, subColor)
            views.setTextColor(R.id.tv_budget_remaining, textColor)
            views.setTextColor(R.id.tv_budget_label, subColor)
            views.setTextColor(R.id.tv_budget_percent, subColor)

            // Click to open app
            val launchIntent = context.packageManager
                .getLaunchIntentForPackage(context.packageName)
            launchIntent?.flags =
                Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            val pendingIntent = PendingIntent.getActivity(
                context, 0, launchIntent ?: Intent(),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}

/**
 * ExpenseAI — Large home-screen widget (4×3)
 * Shows spending + budget + top category.
 */
class ExpenseWidgetLarge : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, appWidgetId)
        }
    }

    companion object {
        fun updateWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            appWidgetId: Int
        ) {
            val prefs = ExpenseWidget.getPrefs(context)
            val todaySpend = prefs.getString("widget_today_spend", "₹0") ?: "₹0"
            val monthlySpend = prefs.getString("widget_monthly_spend", "₹0") ?: "₹0"
            val budgetRemaining = prefs.getString("widget_budget_remaining", "₹0") ?: "₹0"
            val topCategory = prefs.getString("widget_top_category", "—") ?: "—"
            val budgetPercent = prefs.getString("widget_budget_percent", "0%") ?: "0%"
            val isDark = ExpenseWidget.isSystemDark(context)

            val views = RemoteViews(context.packageName, R.layout.widget_large)

            views.setTextViewText(R.id.tv_today_spend, todaySpend)
            views.setTextViewText(R.id.tv_monthly_spend, monthlySpend)
            views.setTextViewText(R.id.tv_budget_remaining, budgetRemaining)
            views.setTextViewText(R.id.tv_top_category, topCategory)
            views.setTextViewText(R.id.tv_budget_percent, budgetPercent)

            val textColor = if (isDark) Color.WHITE else Color.parseColor("#1A1A2E")
            val subColor = if (isDark) Color.parseColor("#99FFFFFF") else Color.parseColor("#66000000")
            val accentColor = Color.parseColor("#7C3AED")

            views.setTextColor(R.id.tv_today_spend, textColor)
            views.setTextColor(R.id.tv_monthly_spend, textColor)
            views.setTextColor(R.id.tv_budget_remaining, accentColor)
            views.setTextColor(R.id.tv_top_category, textColor)

            // Click to open app
            val launchIntent = context.packageManager
                .getLaunchIntentForPackage(context.packageName)
            launchIntent?.flags =
                Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            val pendingIntent = PendingIntent.getActivity(
                context, 0, launchIntent ?: Intent(),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root, pendingIntent)

            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
