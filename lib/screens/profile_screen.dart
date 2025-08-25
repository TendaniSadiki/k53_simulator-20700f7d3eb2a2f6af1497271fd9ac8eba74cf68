import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import '../constants/app_styles.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final SupabaseService _supabase = SupabaseService();
  bool _isLoading = true;
  bool _isSaving = false;
  String? _email;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    setState(() => _isLoading = true);
    final user = _supabase.client.auth.currentUser;
    if (user != null) {
      final profile = await _supabase.getUserProfile(user.id);
      if (profile != null) {
        _fullNameController.text = profile['full_name'] ?? '';
        _phoneController.text = profile['phone'] ?? '';
        _email = profile['email'] ?? user.email;
      } else {
        _fullNameController.text = user.userMetadata?['full_name'] ?? '';
        _email = user.email;
      }
    }
    setState(() => _isLoading = false);
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      final user = _supabase.client.auth.currentUser;
      if (user != null) {
        try {
          // Update user profile in Supabase
          await _supabase.updateUserProfile(user.id, {
            'full_name': _fullNameController.text,
            'phone': _phoneController.text,
            'updated_at': DateTime.now().toIso8601String(),
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated')),
          );
        } catch (e) {
          _showErrorDialog(context, 'Failed to update profile: $e');
        }
      }
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Edit Profile',
          style: AppTextStyles.heading3.copyWith(color: AppColors.white),
        ),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: AppColors.white),
            onPressed: () async {
              await _supabase.signOut();
              // Navigate to auth screen or handle sign out
              Navigator.of(context).pushReplacementNamed('/auth');
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingXL),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _fullNameController,
                decoration: InputDecoration(
                  labelText: 'Full Name',
                  labelStyle: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.gray600,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppDimensions.borderRadiusM,
                    ),
                  ),
                ),
                style: AppTextStyles.bodyMedium,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your full name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppDimensions.spacingM),
              TextFormField(
                initialValue: _email,
                decoration: InputDecoration(
                  labelText: 'Email',
                  labelStyle: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.gray600,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppDimensions.borderRadiusM,
                    ),
                  ),
                ),
                style: AppTextStyles.bodyMedium,
                enabled: false,
              ),
              const SizedBox(height: AppDimensions.spacingM),
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  labelStyle: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.gray600,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppDimensions.borderRadiusM,
                    ),
                  ),
                ),
                style: AppTextStyles.bodyMedium,
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your phone number';
                  }
                  if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
                    return 'Please enter a valid 10-digit phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppDimensions.spacingXL),
              _isSaving
                  ? const CircularProgressIndicator(color: AppColors.primary)
                  : ElevatedButton(
                      onPressed: _saveProfile,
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
                        'Save Profile',
                        style: AppTextStyles.buttonMedium,
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Error',
          style: AppTextStyles.heading3,
        ),
        content: Text(
          message,
          style: AppTextStyles.bodyLarge,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'OK',
              style: AppTextStyles.buttonMedium.copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}