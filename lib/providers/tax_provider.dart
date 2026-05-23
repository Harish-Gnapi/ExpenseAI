// ── filename: lib/providers/tax_provider.dart ──
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/tax_saving.dart';
import '../services/tax_service.dart';
import '../services/supabase_service.dart';

class TaxProvider extends ChangeNotifier {
  List<TaxSaving> _investments = [];
  bool _isLoading = false;
  String _selectedYear = TaxSaving.currentFinancialYear();

  List<TaxSaving> get investments => _investments;
  bool get isLoading => _isLoading;
  String get selectedYear => _selectedYear;

  double get totalInvested => TaxService.totalFor(_investments);
  double get remainingLimit =>
      (TaxSaving.section80CLimit - totalInvested).clamp(0.0, double.infinity);
  double get progressPercent =>
      (totalInvested / TaxSaving.section80CLimit).clamp(0.0, 1.0);
  Map<String, double> get breakdown =>
      TaxService.breakdownByType(_investments);

  TaxProvider() {
    SupabaseService.client.auth.onAuthStateChange.listen((event) {
      if (event.event == AuthChangeEvent.signedIn) {
        load();
      } else if (event.event == AuthChangeEvent.signedOut) {
        reset();
      }
    });
    final session = SupabaseService.client.auth.currentSession;
    if (session != null) load();
  }

  void reset() {
    _investments = [];
    _isLoading = false;
    _selectedYear = TaxSaving.currentFinancialYear();
    notifyListeners();
  }

  Future<void> load({String? year}) async {
    final userId = SupabaseService.client.auth.currentUser?.id;
    if (userId == null) return;
    if (year != null) _selectedYear = year;
    _isLoading = true;
    notifyListeners();
    try {
      _investments =
          await TaxService.fetchInvestments(userId, _selectedYear);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addInvestment({
    required String type,
    required double amount,
    required DateTime date,
    String? note,
  }) async {
    final userId = SupabaseService.client.auth.currentUser?.id;
    if (userId == null) return false;
    try {
      final investment = await TaxService.addInvestment(
        TaxSaving(
          id: '',
          userId: userId,
          type: type,
          amount: amount,
          financialYear: _selectedYear,
          date: date,
          note: note,
          createdAt: DateTime.now(),
        ),
      );
      _investments.insert(0, investment);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> deleteInvestment(String id) async {
    await TaxService.deleteInvestment(id);
    _investments.removeWhere((i) => i.id == id);
    notifyListeners();
  }

  List<String> get suggestedInvestments {
    final remaining = remainingLimit;
    if (remaining <= 0) return [];
    final suggestions = <String>[];
    final existing = breakdown.keys.toSet();
    for (final type in TaxSaving.investmentTypes) {
      if (!existing.contains(type)) {
        suggestions.add(type);
      }
    }
    return suggestions.take(3).toList();
  }
}
