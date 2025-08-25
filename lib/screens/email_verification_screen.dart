import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import '../constants/app_styles.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  bool _isLoading = false;
  final SupabaseService _supabase = SupabaseService();

  Future<void> _resendVerificationEmail() async {
    setState(() => _isLoading = true);
    try {
      final user = _supabase.client.auth.currentUser;
      if (user != null) {
        await _supabase.client.auth.resend(
          type: OtpType.signup,
          email: user.email!,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Verification email sent!')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error sending email: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Verify Email',
          style: AppTextStyles.heading3.copyWith(color: AppColors.white),
        ),
        backgroundColor: AppColors.primary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingXL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Please verify your email address',
              style: AppTextStyles.heading4.copyWith(color: AppColors.gray900),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.spacingXL),
            Text(
              'A verification email has been sent to your inbox. '
              'Please check your email and click the verification link to activate your account.',
              style: AppTextStyles.bodyLarge.copyWith(color: AppColors.gray600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.spacingXL),
            _isLoading
                ? const CircularProgressIndicator(color: AppColors.primary)
                : ElevatedButton(
                    onPressed: _resendVerificationEmail,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.spacingXL,
                        vertical: AppDimensions.spacingM,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppDimensions.borderRadiusM,
                        ),
                      ),
                    ),
                    child: Text(
                      'Resend Verification Email',
                      style: AppTextStyles.buttonMedium,
                    ),
                  ),
            const SizedBox(height: AppDimensions.spacingM),
            ElevatedButton(
              onPressed: () async {
                await _supabase.signOut();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacingXL,
                  vertical: AppDimensions.spacingM,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppDimensions.borderRadiusM,
                  ),
                ),
              ),
              child: Text(
                'OK',
                style: AppTextStyles.buttonMedium,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingM),
            TextButton(
              onPressed: () async {
                await _supabase.signOut();
              },
              child: Text(
                'Sign Out',
                style: AppTextStyles.buttonMedium.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}