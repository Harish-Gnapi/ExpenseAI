package com.expenseai.expense_tracker

import android.content.Intent
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    companion object {
        private const val METHOD_CHANNEL = "com.expenseai.expense_tracker/notifications"
        private const val EVENT_CHANNEL  = "com.expenseai.expense_tracker/notification_stream"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    if (events != null) {
                        // Deliver any notifications buffered while Flutter was not running
                        AppNotificationListenerService.flushPendingToSink(applicationContext, events)
                    }
                    AppNotificationListenerService.eventSink = events
                }
                override fun onCancel(arguments: Any?) {
                    AppNotificationListenerService.eventSink = null
                }
            })

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setAccount" -> try {
                        AppNotificationListenerService.setAccount(applicationContext,call.argument<String>("account"))
                        result.success(null)
                    } catch (_: Exception) { result.error("secure_storage_unavailable","Secure storage unavailable",null) }
                    "acknowledge" -> try {
                        AppNotificationListenerService.acknowledge(applicationContext,
                            call.argument<String>("account")!!,call.argument<String>("id")!!)
                        result.success(null)
                    } catch (_: Exception) { result.error("ack_failed","Acknowledgement failed",null) }
                    "captureHealth" -> try {
                        result.success(AppNotificationListenerService.health(applicationContext))
                    } catch (_: Exception) { result.success(true) }
                    "updateWidget" -> try {
                        val account=call.argument<String>("account")
                        check(account==SecureNativeStore.read(applicationContext,"session").optString("account"))
                        val values=call.argument<Map<String,String>>("values")!!
                        SecureNativeStore.write(applicationContext,"widget",org.json.JSONObject(values))
                        val legacy=getSharedPreferences("FlutterSharedPreferences",MODE_PRIVATE).edit()
                        for (key in values.keys) { legacy.remove("flutter.$key"); legacy.remove("widget_$key") }
                        check(legacy.commit())
                        ExpenseWidget.updateAllWidgets(applicationContext)
                        result.success(null)
                    } catch (_: Exception) { result.error("widget_unavailable","Widget unavailable",null) }
                    "isPermissionGranted" -> result.success(isNotificationListenerEnabled())
                    "requestPermission" -> {
                        startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun isNotificationListenerEnabled(): Boolean {
        val flat = Settings.Secure.getString(
            contentResolver,
            "enabled_notification_listeners"
        ) ?: return false
        return flat.contains(packageName)
    }
}
