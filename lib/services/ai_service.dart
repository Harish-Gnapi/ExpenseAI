import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/expense.dart';
import '../utils/constants.dart';
import 'supabase_service.dart';
import 'dart:typed_data';

/// Wrapper for all Gemini AI calls. Caches results in Supabase (ai_insights table).
/// Uses gemini-2.5-flash to stay on free tier (15 RPM).
class AIService {
  static GenerativeModel? _model;

  static GenerativeModel get _gemini {
    _model ??= GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: geminiApiKey,
    );
    return _model!;
  }

  // ── Public flag ──────────────────────────────────────────────────────────

  static bool get isConfigured =>
      geminiApiKey != 'YOUR_GEMINI_API_KEY' && geminiApiKey.isNotEmpty;

  // ── Transaction context builder ─────────────────────────────────────────

  /// Builds a compact spending summary to minimise token usage.
  static String buildContext(List<Expense> expenses) {
    final now = DateTime.now();
    final thirtyDaysAgo = now.subtract(const Duration(days: 30));
    final recent =
        expenses.where((e) => e.date.isAfter(thirtyDaysAgo)).toList();

    final categoryTotals = <String, double>{};
    final categoryCount = <String, int>{};
    for (final e in recent) {
      final cat = e.category.label;
      categoryTotals[cat] = (categoryTotals[cat] ?? 0) + e.amount;
      categoryCount[cat] = (categoryCount[cat] ?? 0) + 1;
    }
    final total = categoryTotals.values.fold(0.0, (s, v) => s + v);

    // 3-month category averages
    final historicalByCategory = <String, List<double>>{};
    for (int i = 0; i < 3; i++) {
      int m = now.month - i;
      int y = now.year;
      if (m <= 0) {
        m += 12;
        y -= 1;
      }
      final monthlyByCategory = <String, double>{};
      for (final e
          in expenses.where((e) => e.date.month == m && e.date.year == y)) {
        monthlyByCategory[e.category.label] =
            (monthlyByCategory[e.category.label] ?? 0) + e.amount;
      }
      for (final entry in monthlyByCategory.entries) {
        historicalByCategory.putIfAbsent(entry.key, () => []);
        historicalByCategory[entry.key]!.add(entry.value);
      }
    }

    final buf = StringBuffer();
    buf.writeln('Currency: Indian Rupees (₹)');
    buf.writeln('Period: Last 30 days  |  Total: ₹${total.toStringAsFixed(0)}');
    buf.writeln('Spending by category:');
    for (final e in categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value))) {
      buf.writeln(
          '  ${e.key}: ₹${e.value.toStringAsFixed(0)} (${categoryCount[e.key]} tx)');
    }
    if (historicalByCategory.isNotEmpty) {
      buf.writeln('3-month category averages:');
      for (final e in historicalByCategory.entries) {
        final avg = e.value.fold(0.0, (s, v) => s + v) / e.value.length;
        buf.writeln('  ${e.key}: ₹${avg.toStringAsFixed(0)}/mo avg');
      }
    }
    buf.writeln('Recent 10 transactions:');
    for (final e in recent.take(10)) {
      buf.writeln(
          '  ${e.category.label}: ₹${e.amount.toStringAsFixed(0)} – ${e.title}');
    }
    return buf.toString();
  }

  // ── Supabase cache helpers ───────────────────────────────────────────────

  static Future<Map<String, dynamic>?> _checkCache(String userId) async {
    try {
      final result = await SupabaseService.client
          .from('ai_insights')
          .select()
          .eq('user_id', userId)
          .eq('type', 'all_insights')
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (result == null) return null;
      final createdAt = DateTime.parse(result['created_at'] as String);
      if (DateTime.now().difference(createdAt).inHours < 24) {
        return jsonDecode(result['insight_text'] as String)
            as Map<String, dynamic>;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  static Future<void> _saveCache(
      String userId, Map<String, dynamic> data) async {
    try {
      // Delete old entry first, then insert fresh
      await SupabaseService.client
          .from('ai_insights')
          .delete()
          .eq('user_id', userId)
          .eq('type', 'all_insights');
      await SupabaseService.client.from('ai_insights').insert({
        'user_id': userId,
        'insight_text': jsonEncode(data),
        'type': 'all_insights',
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (_) {}
  }

  // ── Main: load all AI data in a single Gemini call ───────────────────────

  /// Returns a map with keys: 'insights' (List<String>),
  /// 'savings_advice' (String?), 'budget_suggestions' (Map<String,double>).
  static Future<Map<String, dynamic>> loadAllInsights(
      List<Expense> expenses) async {
    if (!isConfigured) return _empty();

    final userId = SupabaseService.client.auth.currentUser?.id;
    if (userId == null) return _empty();

    final cached = await _checkCache(userId);
    if (cached != null) return cached;

    try {
      final ctx = buildContext(expenses);
      final prompt = '''You are a personal finance assistant for an Indian user.

$ctx

Respond with ONLY valid JSON (no markdown fences):
{
  "insights": [
    "<actionable insight 1, max 70 chars>",
    "<actionable insight 2, max 70 chars>",
    "<actionable insight 3, max 70 chars>"
  ],
  "savings_advice": "Cut <category> by ₹<X>/month → save ₹<Y>/year",
  "budget_suggestions": {
    "food": <number>,
    "transport": <number>,
    "entertainment": <number>,
    "shopping": <number>,
    "bills": <number>,
    "health": <number>,
    "education": <number>,
    "other": <number>
  }
}

Rules:
- insights: 3 specific, actionable observations comparing categories or trends
- savings_advice: single best opportunity using real numbers from the data
- budget_suggestions: based on 3-month averages, rounded to nearest 500, with 10% safety buffer''';

      final response = await _gemini.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';
      final jsonStr = _extractJson(text);
      if (jsonStr.isEmpty) return _empty();

      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      await _saveCache(userId, data);
      return data;
    } catch (_) {
      return _empty();
    }
  }

  // ── Chat (streaming) ─────────────────────────────────────────────────────

  static Stream<String> chat({
    required String message,
    required List<Expense> expenses,
  }) async* {
    if (!isConfigured) {
      yield 'Please configure your Gemini API key in constants.dart to use AI chat.';
      return;
    }
    try {
      final ctx = buildContext(expenses);
      final prompt =
          'You are ExpenseAI, a concise personal finance assistant.\n\n'
          'User spending data:\n$ctx\n\n'
          'User question: $message\n\n'
          'Answer in under 120 words. Use ₹ for amounts. Be specific.';

      final stream = _gemini.generateContentStream([Content.text(prompt)]);
      await for (final chunk in stream) {
        final text = chunk.text;
        if (text != null && text.isNotEmpty) yield text;
      }
    } catch (e) {
      yield 'Error: ${e.toString().length > 80 ? e.toString().substring(0, 80) : e.toString()}';
    }
  }

  // ── Receipt scanner ─────────────────────────────────────────────────────

  /// Returns extracted fields: amount, merchant, date, category.
  static Future<Map<String, dynamic>?> scanReceipt(
      List<int> imageBytes, String mimeType) async {
    if (!isConfigured) return null;
    try {
      const prompt =
          'Extract transaction details from this receipt/payment screenshot.\n'
          'Respond with ONLY valid JSON:\n'
          '{\n'
          '  "amount": <number or null>,\n'
          '  "merchant": "<string or null>",\n'
          '  "date": "<YYYY-MM-DD or null>",\n'
          '  "category": "<one of: food, transport, entertainment, shopping, bills, health, education, other>"\n'
          '}\n'
          'Use null for any field you cannot determine.';

      final response = await _gemini.generateContent([
        Content.multi([
          DataPart(mimeType, Uint8List.fromList(imageBytes)),
          TextPart(prompt),
        ]),
      ]);

      final text = response.text ?? '';
      final jsonStr = _extractJson(text);
      if (jsonStr.isEmpty) return null;
      return jsonDecode(jsonStr) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  // ── V4A: Generic text generation (for goal AI coaching) ─────────────────

  /// Generates a text response from Gemini for any free-form prompt.
  static Future<String?> generateText(String prompt) async {
    if (!isConfigured) return null;
    try {
      final response = await _gemini.generateContent(
        [Content.text(prompt)],
      );
      return response.text?.trim();
    } catch (_) {
      return null;
    }
  }

  // ── Cache control ────────────────────────────────────────────────────────

  static Future<void> clearCache() async {
    final userId = SupabaseService.client.auth.currentUser?.id;
    if (userId == null) return;
    try {
      await SupabaseService.client
          .from('ai_insights')
          .delete()
          .eq('user_id', userId);
    } catch (_) {}
  }

  // ── Finance Coach: Goal Plan Generation ─────────────────────────────────

  static Future<Map<String, dynamic>?> generateGoalPlan({
    required String goalId,
    required String goalName,
    required double targetAmount,
    required String deadline,
    required double monthlyIncome,
    required String dataSource,
    required String spendingContext,
    required int dataWindowWeeks,
    bool forceRefresh = false,
  }) async {
    if (!isConfigured) return null;
    final userId = SupabaseService.client.auth.currentUser?.id;
    if (userId == null) return null;

    // Check cache in ai_insights under type = 'coach_plan_$goalId'
    if (!forceRefresh) {
      try {
        final cached = await SupabaseService.client
            .from('ai_insights')
            .select()
            .eq('user_id', userId)
            .eq('type', 'coach_plan_$goalId')
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle();

        if (cached != null) {
          final createdAt = DateTime.parse(cached['created_at'] as String);
          if (DateTime.now().difference(createdAt).inHours < 24) {
            return jsonDecode(cached['insight_text'] as String) as Map<String, dynamic>;
          }
        }
      } catch (_) {}
    }

    try {
      final prompt = '''You are a personal finance coach for Indian users. Respond ONLY in valid JSON. No markdown fences. No explanation outside the JSON.
      
Generate a savings plan:
{
  "goal_name": "$goalName",
  "target_amount": $targetAmount,
  "deadline": "$deadline",
  "current_date": "${DateTime.now().toIso8601String().substring(0, 10)}",
  "monthly_income": $monthlyIncome,
  "data_source": "$dataSource",
  "spending_context": "$spendingContext",
  "data_window_weeks": $dataWindowWeeks
}

Expected JSON response schema:
{
  "monthly_savings_target": <number>,
  "months_to_goal": <number>,
  "plan_summary": "<2 sentence plain English summary, mention data source honestly if partial/self_reported>",
  "monthly_breakdown": [
    { "month": "<Month Year e.g. June 2026>", "save": <amount>, "suggested_cuts": ["<category>: reduce by ₹<amount>"] }
  ],
  "confidence": "high | medium | low"
}

Rules:
- month: must represent the actual month and year relative to current_date (e.g. if current_date is 2026-05-23, the first month should be May 2026 or June 2026, NOT 2025). Do NOT generate year 2025 or any other past years.
- suggested_cuts: must be specific to categories in spending_context.
- months_to_goal: calculate integer months between today and deadline.
- monthly_savings_target: calculate target saving per month needed to hit target_amount within months_to_goal. Make it realistic.''';

      final response = await _gemini.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';
      final jsonStr = _extractJson(text);
      if (jsonStr.isEmpty) return null;

      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      
      // Save cache in ai_insights
      try {
        await SupabaseService.client
            .from('ai_insights')
            .delete()
            .eq('user_id', userId)
            .eq('type', 'coach_plan_$goalId');
        await SupabaseService.client.from('ai_insights').insert({
          'user_id': userId,
          'insight_text': jsonEncode(data),
          'type': 'coach_plan_$goalId',
          'created_at': DateTime.now().toIso8601String(),
        });
      } catch (_) {}

      return data;
    } catch (_) {
      return null;
    }
  }

  // ── Finance Coach: Weekly Nudges ────────────────────────────────────────

  static Future<Map<String, dynamic>?> generateWeeklyNudges({
    required String goalId,
    required String goalName,
    required double monthlySavingsTarget,
    required Map<String, dynamic> thisWeekSpending,
    required int streak,
    bool forceRefresh = false,
  }) async {
    if (!isConfigured) return null;
    final userId = SupabaseService.client.auth.currentUser?.id;
    if (userId == null) return null;

    // Check 7-day TTL cache in ai_insights under type = 'weekly_nudge_$goalId'
    if (!forceRefresh) {
      try {
        final cached = await SupabaseService.client
            .from('ai_insights')
            .select()
            .eq('user_id', userId)
            .eq('type', 'weekly_nudge_$goalId')
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle();

        if (cached != null) {
          final createdAt = DateTime.parse(cached['created_at'] as String);
          if (DateTime.now().difference(createdAt).inDays < 7) {
            return jsonDecode(cached['insight_text'] as String) as Map<String, dynamic>;
          }
        }
      } catch (_) {}
    }

    try {
      final spendingJson = jsonEncode(thisWeekSpending);
      final prompt = '''You are a personal finance coach for Indian users. Respond ONLY in valid JSON. No markdown fences. No explanation outside the JSON.

Generate weekly savings nudges based on this week's spending:
{
  "goal_name": "$goalName",
  "monthly_savings_target": $monthlySavingsTarget,
  "streak": $streak,
  "this_week_spending": $spendingJson
}

Rules you MUST follow:
1. Every nudge MUST name a specific merchant from this_week_spending.transactions and reference the exact ₹ amount spent.
   GOOD: "You used Swiggy 3 times this week (₹300). Drop to 1 order and save ₹200."
   BAD:  "Cook meals at home to reduce dining costs."
2. If this_week_spending for a category is LOWER than last_4wk_weekly_average, do NOT generate a nudge for that category — the user is already doing well. Instead acknowledge it in streak_message.
3. Only generate nudges for categories where this week's total > last_4wk_weekly_average. This ensures nudges are triggered by actual overspending, not arbitrary advice.
4. potential_saving must be a realistic number: (this_week_total - last_4wk_weekly_average). Never invent savings amounts.
5. Maximum 3 nudges. If fewer than 3 categories are overspending, return only the relevant ones. Never pad with generic advice to reach 3.
6. streak_message must reference the exact streak count.
   GOOD: "$streak weeks strong — you're halfway to your 4-week milestone! 🔥" (adjust milestones based on actual count $streak)
   BAD:  "Keep up the good work!"

Expected JSON response schema:
{
  "nudges": [
    {
      "tip": "<merchant-specific tip under 80 chars>",
      "potential_saving": <realistic_number>
    }
  ],
  "streak_message": "<streak-count-aware motivational message>"
}''';

      final response = await _gemini.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';
      final jsonStr = _extractJson(text);
      if (jsonStr.isEmpty) return null;

      final data = jsonDecode(jsonStr) as Map<String, dynamic>;

      // Save cache in ai_insights
      try {
        await SupabaseService.client
            .from('ai_insights')
            .delete()
            .eq('user_id', userId)
            .eq('type', 'weekly_nudge_$goalId');
        await SupabaseService.client.from('ai_insights').insert({
          'user_id': userId,
          'insight_text': jsonEncode(data),
          'type': 'weekly_nudge_$goalId',
          'created_at': DateTime.now().toIso8601String(),
        });
      } catch (_) {}

      return data;
    } catch (_) {
      return null;
    }
  }

  // ── Private helpers ──────────────────────────────────────────────────────

  static String _extractJson(String text) {
    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start >= 0 && end > start) return text.substring(start, end + 1);
    return '';
  }

  static Map<String, dynamic> _empty() => {
        'insights': <String>[],
        'budget_suggestions': <String, dynamic>{},
        'savings_advice': null,
      };
}
