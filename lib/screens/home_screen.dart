import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import 'profile_screen.dart';
import 'chat_screen.dart';
import 'quiz_screen.dart';
import '../constants/app_styles.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showWelcome = false;
  String? _userName;

  @override
  void initState() {
    super.initState();
    _checkFirstLogin();
  }

  Future<void> _checkFirstLogin() async {
    final supabaseService = SupabaseService();
    final user = supabaseService.client.auth.currentUser;
    if (user != null) {
      final userProfile = await supabaseService.getUserProfile(user.id);
      
      if (userProfile != null && userProfile['first_login'] == true) {
        setState(() {
          _showWelcome = true;
          _userName = userProfile['full_name'];
        });
        
        // Mark first login as complete
        await supabaseService.updateUserProfile(user.id, {'first_login': false});
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_showWelcome) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: Text(
              'Welcome to K53 Simulator!',
              style: AppTextStyles.heading3,
            ),
            content: Text(
              'Hello $_userName! Get ready to ace your driver\'s license test.',
              style: AppTextStyles.bodyLarge,
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  setState(() => _showWelcome = false);
                },
                child: Text(
                  'Get Started',
                  style: AppTextStyles.buttonMedium.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        );
      });
    }
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'K53 Simulator',
          style: AppTextStyles.heading3.copyWith(color: AppColors.white),
        ),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: Icon(Icons.person, color: AppColors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          )
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Welcome to K53 Simulator!',
              style: AppTextStyles.heading2.copyWith(color: AppColors.gray900),
            ),
            const SizedBox(height: AppDimensions.spacingXL),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ChatScreen()),
                );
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
                'Start Practice Chat (In Development)',
                style: AppTextStyles.buttonMedium,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingM),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const QuizScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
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
                'Take K53 Quiz',
                style: AppTextStyles.buttonMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}