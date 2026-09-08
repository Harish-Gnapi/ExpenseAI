import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum DiagnosticCode {
  localStorageFailure,
  syncFailure,
  captureFailure,
  startupFailure,
  uncaughtFailure,
}

/// Accepts codes only: no exception messages, SQL, user IDs or financial payloads.
class DiagnosticsService {
  static bool enabled = false;
  static bool _available = false;
  static Future<void> initialize() async {
    enabled =
        (await SharedPreferences.getInstance()).getBool('diagnostics_opt_in') ??
        false;
    try {
      // Automatic uploads stay disabled; only explicit sanitized reports are sent.
      await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(false);
      await FirebaseCrashlytics.instance.deleteUnsentReports();
      _available = true;
    } catch (_) {
      _available = false;
    }
  }

  static Future<void> setEnabled(bool value) async {
    await (await SharedPreferences.getInstance()).setBool(
      'diagnostics_opt_in',
      value,
    );
    enabled = value;
    if (!value && _available)
      await FirebaseCrashlytics.instance.deleteUnsentReports();
  }

  static Future<void> record(DiagnosticCode code) async {
    if (!enabled || !_available) return;
    try {
      await FirebaseCrashlytics.instance.deleteUnsentReports();
      await FirebaseCrashlytics.instance.recordError(
        code.name,
        StackTrace.empty,
        reason: 'ExpenseAI sanitized diagnostic',
        printDetails: false,
      );
      if (enabled) await FirebaseCrashlytics.instance.sendUnsentReports();
    } catch (_) {
      /* Diagnostics must not affect financial operations. */
    }
  }
}
