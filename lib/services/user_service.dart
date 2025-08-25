import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import 'supabase_service.dart';

class UserService extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = true;
  bool _hasCompletedOnboarding = false;

  UserService() {
    _initialize();
  }

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;

  Future<void> _initialize() async {
    try {
      // Check if user has completed onboarding from shared preferences
      final prefs = await SharedPreferences.getInstance();
      _hasCompletedOnboarding = prefs.getBool('hasCompletedOnboarding') ?? false;
      print('Loaded from shared preferences: hasCompletedOnboarding = $_hasCompletedOnboarding');

      // Listen to auth state changes
      SupabaseService().userChanges.listen((user) async {
        if (user != null) {
          print('User authenticated: ${user.id}');
          final profile = await SupabaseService().getUserProfile(user.id);
          print('User profile from Supabase: $profile');
          _currentUser = UserModel.fromSupabaseUser(user, profile: profile);
          _hasCompletedOnboarding = _currentUser?.hasCompletedOnboarding ?? false;
          print('Final onboarding status: $_hasCompletedOnboarding');
        } else {
          print('User not authenticated');
          _currentUser = null;
          _hasCompletedOnboarding = false;
        }
        _isLoading = false;
        notifyListeners();
      });
    } catch (e) {
      print('Error in _initialize: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateUserProfile(Map<String, dynamic> updates) async {
    if (_currentUser == null) return;

    try {
      await SupabaseService().updateUserProfile(_currentUser!.id, updates);
      
      // Update local user model
      _currentUser = _currentUser!.copyWith(
        fullName: updates['full_name'] ?? _currentUser!.fullName,
        phone: updates['phone'] ?? _currentUser!.phone,
        hasCompletedOnboarding: updates['first_login'] == false ? true : _currentUser!.hasCompletedOnboarding,
      );
      
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> completeOnboarding() async {
    if (_currentUser == null) return;

    try {
      // Update in Supabase
      await updateUserProfile({'first_login': false});
      
      // Update in local storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('hasCompletedOnboarding', true);
      
      _hasCompletedOnboarding = true;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      await SupabaseService().signOut();
      _currentUser = null;
      _hasCompletedOnboarding = false;
      
      // Clear onboarding preference on sign out
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('hasCompletedOnboarding');
      
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> refreshUser() async {
    if (_currentUser == null) return;

    try {
      final profile = await SupabaseService().getUserProfile(_currentUser!.id);
      _currentUser = UserModel.fromSupabaseUser(
        SupabaseService().client.auth.currentUser!,
        profile: profile,
      );
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
}