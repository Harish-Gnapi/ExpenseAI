import '../models/emi.dart';
import 'supabase_service.dart';

class EmiService {
  static final _client = SupabaseService.client;

  static Future<List<Emi>> fetchEmis(String userId) async {
    final data = await _client
        .from('emis')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return (data as List).map((e) => Emi.fromJson(e)).toList();
  }

  static Future<Emi> createEmi(Emi emi) async {
    final data = await _client
        .from('emis')
        .insert(emi.toJson())
        .select()
        .single();
    return Emi.fromJson(data);
  }

  static Future<void> updateEmi(Emi emi) async {
    await _client.from('emis').update(emi.toJson()).eq('id', emi.id);
  }

  static Future<void> deleteEmi(String emiId) async {
    await _client.from('emis').delete().eq('id', emiId);
  }

  static Future<void> markPaid(String emiId, int paidMonths) async {
    await _client
        .from('emis')
        .update({'paid_months': paidMonths}).eq('id', emiId);
  }

  static Future<void> deactivate(String emiId) async {
    await _client.from('emis').update({'active': false}).eq('id', emiId);
  }
}
