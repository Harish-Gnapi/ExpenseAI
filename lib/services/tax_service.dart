import '../models/tax_saving.dart';
import 'supabase_service.dart';

class TaxService {
  static final _client = SupabaseService.client;

  static Future<List<TaxSaving>> fetchInvestments(
      String userId, String financialYear) async {
    final data = await _client
        .from('tax_savings')
        .select()
        .eq('user_id', userId)
        .eq('financial_year', financialYear)
        .order('date', ascending: false);
    return (data as List).map((e) => TaxSaving.fromJson(e)).toList();
  }

  static Future<TaxSaving> addInvestment(TaxSaving investment) async {
    final data = await _client
        .from('tax_savings')
        .insert(investment.toJson())
        .select()
        .single();
    return TaxSaving.fromJson(data);
  }

  static Future<void> deleteInvestment(String id) async {
    await _client.from('tax_savings').delete().eq('id', id);
  }

  static double totalFor(List<TaxSaving> investments) =>
      investments.fold(0.0, (sum, i) => sum + i.amount);

  static Map<String, double> breakdownByType(List<TaxSaving> investments) {
    final map = <String, double>{};
    for (final inv in investments) {
      map[inv.type] = (map[inv.type] ?? 0.0) + inv.amount;
    }
    return map;
  }
}
