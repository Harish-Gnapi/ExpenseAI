// ── filename: lib/providers/emi_provider.dart ──
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/emi.dart';
import '../services/emi_service.dart';
import '../services/supabase_service.dart';

class EmiProvider extends ChangeNotifier {
  List<Emi> _emis = [];
  bool _isLoading = false;

  List<Emi> get emis => _emis;
  List<Emi> get activeEmis => _emis.where((e) => e.active).toList();
  bool get isLoading => _isLoading;

  double get totalMonthlyBurden =>
      activeEmis.fold(0.0, (sum, e) => sum + e.monthlyAmount);

  EmiProvider() {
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
    _emis = [];
    _isLoading = false;
    notifyListeners();
  }

  Future<void> load() async {
    final userId = SupabaseService.client.auth.currentUser?.id;
    if (userId == null) return;
    _isLoading = true;
    notifyListeners();
    try {
      _emis = await EmiService.fetchEmis(userId);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addEmi(Emi emi) async {
    final userId = SupabaseService.client.auth.currentUser?.id;
    if (userId == null) return false;
    try {
      final created = await EmiService.createEmi(
        Emi(
          id: '',
          userId: userId,
          name: emi.name,
          lender: emi.lender,
          monthlyAmount: emi.monthlyAmount,
          totalMonths: emi.totalMonths,
          paidMonths: emi.paidMonths,
          startDate: emi.startDate,
          createdAt: DateTime.now(),
        ),
      );
      _emis.insert(0, created);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> markMonthPaid(String emiId) async {
    final idx = _emis.indexWhere((e) => e.id == emiId);
    if (idx == -1) return;
    final emi = _emis[idx];
    final newPaid = (emi.paidMonths + 1).clamp(0, emi.totalMonths);
    await EmiService.markPaid(emiId, newPaid);
    _emis[idx] = emi.copyWith(paidMonths: newPaid);
    // Auto-deactivate if fully paid
    if (newPaid >= emi.totalMonths) {
      await EmiService.deactivate(emiId);
      _emis[idx] = _emis[idx].copyWith(active: false);
    }
    notifyListeners();
  }

  Future<void> deleteEmi(String emiId) async {
    await EmiService.deleteEmi(emiId);
    _emis.removeWhere((e) => e.id == emiId);
    notifyListeners();
  }

  Future<void> updateEmi(Emi emi) async {
    await EmiService.updateEmi(emi);
    final idx = _emis.indexWhere((e) => e.id == emi.id);
    if (idx != -1) _emis[idx] = emi;
    notifyListeners();
  }

  /// Detect EMI from notification text.
  static bool isEmiNotification(String text) {
    final lower = text.toLowerCase();
    return lower.contains('emi') && lower.contains('debit');
  }
}
