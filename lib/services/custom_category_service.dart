import 'package:uuid/uuid.dart';
import '../models/custom_category.dart';
import 'supabase_service.dart';

/// CRUD for the custom_categories table
class CustomCategoryService {
  static const _uuid = Uuid();
  String? get _userId => SupabaseService.client.auth.currentUser?.id;

  Future<List<CustomCategory>> getCategories() async {
    final userId = _userId;
    if (userId == null) return [];
    try {
      final res = await SupabaseService.client
          .from('custom_categories')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: true);
      return res.map((c) => CustomCategory.fromJson(c)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<CustomCategory?> addCategory({
    required String name,
    required int iconCodePoint,
    required int colorValue,
  }) async {
    final userId = _userId;
    if (userId == null) return null;
    try {
      final id = _uuid.v4();
      final res = await SupabaseService.client
          .from('custom_categories')
          .insert({
            'id': id,
            'user_id': userId,
            'name': name,
            'icon_codepoint': iconCodePoint,
            'color_value': colorValue,
          })
          .select()
          .single();
      return CustomCategory.fromJson(res);
    } catch (_) {
      return null;
    }
  }

  Future<void> deleteCategory(String id) async {
    try {
      await SupabaseService.client
          .from('custom_categories')
          .delete()
          .eq('id', id);
    } catch (_) {}
  }
}
