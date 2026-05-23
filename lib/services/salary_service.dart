import '../models/salary_history.dart';
import 'supabase_service.dart';

class SalaryService {
  static final _client = SupabaseService.client;

  static Future<List<SalaryHistory>> fetchHistory(String userId) async {
    final data = await _client
        .from('salary_history')
        .select()
        .eq('user_id', userId)
        .order('year', ascending: false)
        .order('month', ascending: false)
        .limit(12);
    return (data as List).map((e) => SalaryHistory.fromJson(e)).toList();
  }

  /// Upserts salary for the current month (conflict on user_id+month+year).
  static Future<SalaryHistory?> recordSalary(
      String userId, double amount) async {
    final now = DateTime.now();
    try {
      final data = await _client
          .from('salary_history')
          .upsert({
            'user_id': userId,
            'amount': amount,
            'month': now.month,
            'year': now.year,
          }, onConflict: 'user_id,month,year')
          .select()
          .single();
      return SalaryHistory.fromJson(data);
    } catch (_) {
      return null;
    }
  }

  /// Returns the latest salary amount, or null if no history.
  static Future<double?> latestSalary(String userId) async {
    try {
      final data = await _client
          .from('salary_history')
          .select('amount')
          .eq('user_id', userId)
          .order('year', ascending: false)
          .order('month', ascending: false)
          .limit(1)
          .single();
      return (data['amount'] as num).toDouble();
    } catch (_) {
      return null;
    }
  }
}
