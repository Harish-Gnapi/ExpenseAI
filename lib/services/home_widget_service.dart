import 'package:flutter/services.dart';
import 'supabase_service.dart';
import '../data/local/database_key_store.dart';

/// Bridges Flutter data to Android home screen widgets.
///
/// The Kotlin AppWidgetProviders read SharedPreferences with the
/// "flutter." prefix that Flutter's shared_preferences plugin uses.
/// No third-party home_widget package needed — the widget auto-refreshes
/// every 30 min via updatePeriodMillis in widget_info_*.xml.
class HomeWidgetService {
  HomeWidgetService._();

  /// No-op initializer kept for API compatibility with main.dart call.
  static Future<void> initialize() async {}

  /// Persists spend/budget data so the Android widget can read it.
  static Future<void> updateWidgets({
    required double todaySpend,
    required double monthlySpend,
    required double monthlyBudget,
    required String topCategory,
    String? expectedUserId,
  }) async {
    final budgetRemaining = monthlyBudget - monthlySpend;
    final budgetPercent = monthlyBudget > 0
        ? ((monthlySpend / monthlyBudget) * 100)
              .clamp(0, 100)
              .toStringAsFixed(0)
        : '0';

    final user = SupabaseService.client.auth.currentUser?.id;
    if (user == null || (expectedUserId != null && expectedUserId != user)) return;
    try {
      await const MethodChannel(
        'com.expenseai.expense_tracker/notifications',
      ).invokeMethod('updateWidget', {
        'account': databaseAccountId(user),
        'values': {
          'today_spend': '₹${todaySpend.toStringAsFixed(0)}',
          'monthly_spend': '₹${monthlySpend.toStringAsFixed(0)}',
          'budget_remaining': '₹${budgetRemaining.toStringAsFixed(0)}',
          'budget_percent': '$budgetPercent%',
          'top_category': topCategory,
        },
      });
    } catch (_) {
      /* Optional widget cannot block ledger use. */
    }
  }
}
