// ── filename: lib/providers/custom_category_provider.dart ──
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/custom_category.dart';
import '../services/custom_category_service.dart';
import '../services/supabase_service.dart';

class CustomCategoryProvider extends ChangeNotifier {
  final CustomCategoryService _service = CustomCategoryService();

  List<CustomCategory> _categories = [];
  bool _isLoading = false;

  List<CustomCategory> get categories => _categories;
  bool get isLoading => _isLoading;

  CustomCategoryProvider() {
    if (SupabaseService.client.auth.currentUser != null) load();

    SupabaseService.client.auth.onAuthStateChange.listen((event) {
      if (event.event == AuthChangeEvent.signedIn ||
          event.event == AuthChangeEvent.initialSession) {
        load();
      } else if (event.event == AuthChangeEvent.signedOut) {
        reset();
      }
    });
  }

  void reset() {
    _categories = [];
    _isLoading = false;
    notifyListeners();
  }

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    _categories = await _service.getCategories();
    _isLoading = false;
    notifyListeners();
  }

  CustomCategory? findById(String id) {
    for (final c in _categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  Future<void> addCategory({
    required String name,
    required int iconCodePoint,
    required int colorValue,
  }) async {
    final cat = await _service.addCategory(
      name: name,
      iconCodePoint: iconCodePoint,
      colorValue: colorValue,
    );
    if (cat != null) {
      _categories = [..._categories, cat];
      notifyListeners();
    }
  }

  Future<void> deleteCategory(String id) async {
    await _service.deleteCategory(id);
    _categories = _categories.where((c) => c.id != id).toList();
    notifyListeners();
  }
}
