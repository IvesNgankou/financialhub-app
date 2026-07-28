import 'package:supabase_flutter/supabase_flutter.dart';

/// Point d'entrée unique vers Supabase.
class SupabaseService {
  SupabaseService._();
  static final SupabaseService instance = SupabaseService._();

  bool _initialized = false;
  bool get isInitialized => _initialized;

  SupabaseClient get client => Supabase.instance.client;

  Future<void> initialize(
      {required String url, required String anonKey}) async {
    await Supabase.initialize(url: url, anonKey: anonKey);
    _initialized = true;
  }
}
