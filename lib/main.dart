import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';
import 'services/ai_service.dart';
import 'services/supabase_service.dart';
import 'services/user_service.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'screens/email_verification_screen.dart';
import 'screens/onboarding_screen.dart';
import 'constants/app_styles.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  bool supabaseInitialized = false;
  try {
    await SupabaseService.initialize();
    supabaseInitialized = true;
  } catch (e) {
    debugPrint("Supabase initialization error: $e");
  }
  
  runApp(MyApp(supabaseInitialized: supabaseInitialized));
}

class MyApp extends StatelessWidget {
  final bool supabaseInitialized;

  const MyApp({super.key, required this.supabaseInitialized});

  @override
  Widget build(BuildContext context) {
    if (!supabaseInitialized) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('Failed to initialize app. Please check your configuration and restart.'),
          ),
        ),
      );
    }

    return MultiProvider(
      providers: [
        Provider(create: (context) => SupabaseService()),
        Provider(create: (context) => Dio()
          ..options.connectTimeout = const Duration(seconds: 30)
          ..options.receiveTimeout = const Duration(seconds: 30)
          ..options.sendTimeout = const Duration(seconds: 30),
        ),
        Provider(create: (context) => AIService(dio: context.read<Dio>())),
        ChangeNotifierProvider(
          create: (context) => UserService(),
        ),
      ],
      child: MaterialApp(
        title: 'K53 Simulator',
        theme: AppTheme.lightTheme,
        home: Consumer<UserService>(
          builder: (context, userService, child) {
            if (userService.isLoading) {
              return Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            return StreamBuilder<User?>(
              stream: context.read<SupabaseService>().userChanges,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.active) {
                  final user = snapshot.data;
                  if (user == null) {
                    return AuthScreen();
                  } else if (user.emailConfirmedAt == null) {
                    return EmailVerificationScreen();
                  } else {
                    // Check if user has completed onboarding
                    if (!userService.hasCompletedOnboarding) {
                      return OnboardingScreen();
                    } else {
                      return HomeScreen();
                    }
                  }
                }
                return Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
