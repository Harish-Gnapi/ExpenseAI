package com.expenseai.expense_tracker

import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import io.flutter.plugin.common.EventChannel
import org.json.JSONArray
import org.json.JSONObject

class AppNotificationListenerService : NotificationListenerService() {

    companion object {
        private const val PREFS_NAME = "pending_notifications"
        private const val PREFS_KEY  = "queue"

        var eventSink: EventChannel.EventSink? = null

        /** Called by MainActivity when Flutter EventChannel connects — flushes buffered items. */
        fun flushPendingToSink(context: Context, sink: EventChannel.EventSink) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val raw = prefs.getString(PREFS_KEY, null) ?: return
            try {
                val arr = JSONArray(raw)
                for (i in 0 until arr.length()) {
                    val obj = arr.getJSONObject(i)
                    val data = mapOf(
                        "package" to obj.getString("package"),
                        "title"   to obj.getString("title"),
                        "body"    to obj.getString("body"),
                        "time"    to obj.getLong("time")
                    )
                    sink.success(data)
                }
            } catch (_: Exception) { /* malformed JSON — discard */ }
            prefs.edit().remove(PREFS_KEY).apply()
        }

        private fun enqueue(context: Context, data: JSONObject) {
            val prefs: SharedPreferences =
                context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val arr = try {
                JSONArray(prefs.getString(PREFS_KEY, "[]"))
            } catch (_: Exception) { JSONArray() }
            arr.put(data)
            // Keep at most 200 buffered items to bound storage
            val trimmed = if (arr.length() > 200) {
                val t = JSONArray()
                for (i in arr.length() - 200 until arr.length()) t.put(arr.get(i))
                t
            } else arr
            prefs.edit().putString(PREFS_KEY, trimmed.toString()).apply()
        }
    }

    // ── START_STICKY: if the OS kills the service it will be restarted ────────
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        super.onStartCommand(intent, flags, startId)
        return START_STICKY
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        sbn?.let {
            val extras = it.notification?.extras
            val title   = extras?.getString("android.title") ?: ""
            val text    = extras?.getCharSequence("android.text")?.toString() ?: ""
            val pkg     = it.packageName
            val time    = System.currentTimeMillis()

            val sink = eventSink
            if (sink != null) {
                // Flutter is running — deliver immediately
                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    sink.success(
                        mapOf("package" to pkg, "title" to title, "body" to text, "time" to time)
                    )
                }
            } else {
                // Flutter is not running — buffer to SharedPreferences
                val obj = JSONObject().apply {
                    put("package", pkg)
                    put("title",   title)
                    put("body",    text)
                    put("time",    time)
                }
                enqueue(applicationContext, obj)
            }
        }
    }

    override fun onNotificationRemoved(sbn: StatusBarNotification?) {}
}
