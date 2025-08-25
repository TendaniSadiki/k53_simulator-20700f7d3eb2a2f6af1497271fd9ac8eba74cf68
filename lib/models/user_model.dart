import 'package:supabase_flutter/supabase_flutter.dart';

class UserModel {
  final String id;
  final String email;
  final String? fullName;
  final String? phone;
  final bool isEmailVerified;
  final bool hasCompletedOnboarding;

  UserModel({
    required this.id,
    required this.email,
    this.fullName,
    this.phone,
    required this.isEmailVerified,
    required this.hasCompletedOnboarding,
  });

  factory UserModel.fromSupabaseUser(User user, {Map<String, dynamic>? profile}) {
    return UserModel(
      id: user.id,
      email: user.email ?? '',
      fullName: profile?['full_name'],
      phone: profile?['phone'],
      isEmailVerified: user.emailConfirmedAt != null,
      hasCompletedOnboarding: profile?['first_login'] == false,
    );
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? fullName,
    String? phone,
    bool? isEmailVerified,
    bool? hasCompletedOnboarding,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      hasCompletedOnboarding: hasCompletedOnboarding ?? this.hasCompletedOnboarding,
    );
  }

  @override
  String toString() {
    return 'UserModel(id: $id, email: $email, fullName: $fullName, phone: $phone, isEmailVerified: $isEmailVerified, hasCompletedOnboarding: $hasCompletedOnboarding)';
  }
}