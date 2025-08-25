import 'dart:ui'; // For Rect class
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

class ShareService {
  final SupabaseService _supabase = SupabaseService();

  Future<void> shareViaWhatsApp(String sessionId, String message) async {
    try {
      final user = _supabase.client.auth.currentUser;
      if (user == null) return;

      // Format message for WhatsApp
      final whatsappMessage = 'Check out my K53 test results! $message';

      // Share via WhatsApp
      await Share.share(
        whatsappMessage,
        subject: 'K53 Test Results',
        sharePositionOrigin: Rect.zero,
      );

      // Track the share using Supabase
      await _supabase.trackShare(user.id, sessionId);
    } catch (e) {
      print('WhatsApp sharing error: $e');
    }
  }
}