import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static final SupabaseClient _supabase = Supabase.instance.client;

  static SupabaseClient get client => _supabase;

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: 'https://itcwhfkfdtigpwuziqpj.supabase.co',
      anonKey: 'sb_publishable_-7rzqAZ8_8zCWIMoMNn9Xw_DjDwjCb0',
    );
  }

  static Future<AuthResponse> signUp(String email, String password) async {
    return await _supabase.auth.signUp(email: email, password: password);
  }

  static Future<AuthResponse> signIn(String email, String password) async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  static Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  static User? get currentUser => _supabase.auth.currentUser;

  static Stream<AuthState> get authState => _supabase.auth.onAuthStateChange;
}
