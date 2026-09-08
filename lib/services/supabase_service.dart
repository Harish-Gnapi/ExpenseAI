import 'package:supabase_flutter/supabase_flutter.dart';
import '../utils/constants.dart';
import 'secure_session_storage.dart';

/// Singleton service for Supabase client initialization and access
class SupabaseService {
  SupabaseService._();

  static SupabaseClient get client => Supabase.instance.client;

  /// Initialize Supabase — call this in main() before runApp()
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
      authOptions: FlutterAuthClientOptions(
        localStorage: SecureSessionStorage('sb-${Uri.parse(supabaseUrl).host.split('.').first}-auth-token'),
        pkceAsyncStorage: SecurePkceStorage(),
      ),
    );
  }
}
