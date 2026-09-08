package com.expenseai.expense_tracker

import android.content.Context
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import io.flutter.plugin.common.EventChannel
import org.json.JSONArray
import org.json.JSONObject
import java.util.UUID

class AppNotificationListenerService : NotificationListenerService() {
    companion object {
        var eventSink: EventChannel.EventSink? = null
        private var failed=false
        @Synchronized fun setAccount(context: Context, account: String?) {
            val widgetPrefs=context.getSharedPreferences("FlutterSharedPreferences",Context.MODE_PRIVATE)
            val widgetLegacy=JSONObject()
            val editor=widgetPrefs.edit()
            for (key in listOf("today_spend","monthly_spend","budget_remaining","budget_percent","top_category")) {
                for (prefix in listOf("flutter.","widget_")) {
                    val name="$prefix$key"
                    if (widgetPrefs.contains(name)) {
                        widgetLegacy.put(name,widgetPrefs.all[name])
                        editor.remove(name)
                    }
                }
            }
            if (widgetLegacy.length()>0) {
                SecureNativeStore.write(context,"legacy_widget",widgetLegacy)
                check(editor.commit())
            }
            val prefs=context.getSharedPreferences("pending_notifications",Context.MODE_PRIVATE)
            val old=prefs.getString("queue",null)
            if (old!=null) {
                SecureNativeStore.write(context,"legacy_quarantine",JSONObject().put("queue",old))
                check(prefs.edit().remove("queue").commit())
            }
            val prior=SecureNativeStore.read(context,"session").optString("account","")
            SecureNativeStore.write(context,"session",JSONObject().put("account",account?:""))
            if (prior!=(account?:"")) {
                SecureNativeStore.write(context,"widget",JSONObject())
                ExpenseWidget.updateAllWidgets(context)
            }
        }
        @Synchronized fun flushPendingToSink(context: Context,sink: EventChannel.EventSink) {
            try {
                val account=SecureNativeStore.read(context,"session").optString("account","")
                if (account.isEmpty()) return
                val queue=SecureNativeStore.read(context,"inbox_$account").optJSONArray("queue")?:JSONArray()
                for (i in 0 until queue.length()) {
                    val item=queue.getJSONObject(i)
                    sink.success(mapOf("id" to item.getString("id"),"account" to account,
                        "package" to item.getString("package"),"title" to item.getString("title"),
                        "body" to item.getString("body"),"time" to item.getLong("time")))
                }
            } catch (_: Exception) { failed=true }
        }
        @Synchronized fun acknowledge(context: Context,account: String,id: String) {
            val state=SecureNativeStore.read(context,"inbox_$account")
            val queue=state.optJSONArray("queue")?:JSONArray()
            val remaining=JSONArray()
            for (i in 0 until queue.length()) {
                val item=queue.getJSONObject(i)
                if (item.getString("id")!=id) remaining.put(item)
            }
            SecureNativeStore.write(context,"inbox_$account",state.put("queue",remaining))
        }
        @Synchronized fun health(context: Context): Boolean {
            val account=SecureNativeStore.read(context,"session").optString("account","")
            return failed || SecureNativeStore.read(context,"legacy_quarantine").has("queue") ||
                (account.isNotEmpty() && SecureNativeStore.read(context,"inbox_$account").optBoolean("overflow",false))
        }
    }
    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        if (sbn==null) return
        val title=sbn.notification.extras.getString("android.title")?:""
        val body=sbn.notification.extras.getCharSequence("android.text")?.toString()?:""
        val text="$title $body"
        if (Regex("(?i)\\b(otp|verification code|one.time.password|passcode)\\b").containsMatchIn(text)) return
        if (!Regex("(?i)(₹|INR|Rs\\.?)\\s*[0-9]").containsMatchIn(text)) return
        if (!Regex("(?i)\\b(paid|debited|credited|spent|payment|purchase|withdrawn|received|refund)\\b").containsMatchIn(text)) return
        try {
            synchronized(Companion) {
                val account=SecureNativeStore.read(this,"session").optString("account","")
                if (account.isEmpty()) return
                val state=SecureNativeStore.read(this,"inbox_$account")
                val queue=state.optJSONArray("queue")?:JSONArray()
                if (queue.length()>=200) {
                    SecureNativeStore.write(this,"inbox_$account",state.put("overflow",true))
                    return
                }
                queue.put(JSONObject().put("id",UUID.randomUUID().toString()).put("package",sbn.packageName)
                    .put("title",title.take(500)).put("body",body.take(4000)).put("time",sbn.postTime))
                SecureNativeStore.write(this,"inbox_$account",state.put("queue",queue))
            }
            android.os.Handler(android.os.Looper.getMainLooper()).post {
                eventSink?.let { flushPendingToSink(applicationContext,it) }
            }
        } catch (_: Exception) { failed=true }
    }
}
