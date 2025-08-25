import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  static Future<void> initialize() async {
    try {
      await dotenv.load(fileName: 'assets/.env');
      
      final supabaseUrl = dotenv.get('SUPABASE_URL');
      final supabaseAnonKey = dotenv.get('SUPABASE_ANON_KEY');
      
      if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
        throw Exception('Supabase credentials are missing in .env file');
      }
      
      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: supabaseAnonKey,
      );
    } on FileNotFoundError catch (e) {
      throw Exception('Environment file not found: assets/.env. Please ensure the file exists and is included in pubspec.yaml assets.');
    } catch (e) {
      throw Exception('Failed to initialize Supabase: $e');
    }
  }

  SupabaseClient get client => Supabase.instance.client;

  // Auth methods
  Future<AuthResponse> signUp(String email, String password) async {
    return await client.auth.signUp(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signIn(String email, String password) async {
    return await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    return await client.auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    return await client.auth.resetPasswordForEmail(email);
  }

  // Database methods
  Future<void> createSession(String sessionId, [String? userId]) async {
    final data = {
      'id': sessionId,
      'created_at': DateTime.now().toIso8601String(),
      'history': [],
    };
    
    if (userId != null) {
      data['user_id'] = userId;
    }

    await client
        .from('sessions')
        .insert(data);
  }

  Future<void> addToSessionHistory(String sessionId, String message, String response) async {
    try {
      // First get the current history
      final sessionData = await client
          .from('sessions')
          .select('history')
          .eq('id', sessionId)
          .single();

      final currentHistory = sessionData['history'] ?? [];
      final newHistory = [
        ...currentHistory,
        {
          'timestamp': DateTime.now().toIso8601String(),
          'message': message,
          'response': response
        }
      ];

      await client
          .from('sessions')
          .update({ 'history': newHistory })
          .eq('id', sessionId);
    } catch (e) {
      throw Exception('Error updating session history: $e');
    }
  }

  Future<List<Map<String, dynamic>>> endSession(String sessionId) async {
    try {
      final sessionData = await client
          .from('sessions')
          .select('history')
          .eq('id', sessionId)
          .single();

      final history = sessionData['history'] ?? [];

      await client
          .from('sessions')
          .delete()
          .eq('id', sessionId);

      return history;
    } catch (e) {
      throw Exception('Error ending session: $e');
    }
  }

  // User management
  Future<void> createUserProfile(String userId, String fullName, String email, String phone) async {
    final data = {
      'id': userId,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'first_login': true,
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    };
    
    // Use upsert to handle cases where profile might already exist
    await client
        .from('users')
        .upsert(data);
  }

  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final response = await client
          .from('users')
          .select()
          .eq('id', userId)
          .single();
      return response;
    } catch (e) {
      // Return null if no profile found (e.g., no rows)
      return null;
    }
  }

  Future<void> updateUserProfile(String userId, Map<String, dynamic> updates) async {
    // Check if profile exists to determine if we need to set created_at
    final profile = await getUserProfile(userId);
    final data = {
      'id': userId,
      ...updates,
      'updated_at': DateTime.now().toIso8601String(),
    };
    
    // If profile doesn't exist, set created_at and ensure first_login is set
    if (profile == null) {
      data['created_at'] = DateTime.now().toIso8601String();
      data['first_login'] = data['first_login'] ?? true;
    }
    
    // Use upsert to either insert new profile or update existing one
    await client
        .from('users')
        .upsert(data);
  }

  // Track shares in Supabase
  Future<void> trackShare(String userId, String sessionId) async {
    await client
        .from('shares')
        .insert({
          'user_id': userId,
          'session_id': sessionId,
          'timestamp': DateTime.now().toIso8601String(),
        });
  }

  // Stream for auth state changes
  Stream<User?> get userChanges => client.auth.onAuthStateChange.map((event) => event.session?.user);
}