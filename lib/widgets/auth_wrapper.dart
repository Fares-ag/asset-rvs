import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:inventory_clean/services/firebase_service.dart';
import 'package:inventory_clean/screens/login_screen.dart';
import 'package:inventory_clean/screens/onboarding_screen.dart';
import 'package:inventory_clean/widgets/root_screen.dart';

const _kOnboardingSeenKey = 'onboarding_seen';

/// Wrapper widget that checks authentication state
/// Shows onboarding on first launch, then login if not authenticated, RootScreen if authenticated
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    try {
      final auth = FirebaseService.auth;
      return StreamBuilder(
        stream: auth.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          // Use stream's user as source of truth (signed in when we have a User)
          if (snapshot.hasData && snapshot.data != null) {
            return const RootScreen();
          }
          return FutureBuilder<bool>(
            future: _hasSeenOnboarding(),
            builder: (context, onboardingSnapshot) {
              if (onboardingSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              if (onboardingSnapshot.data == true) {
                return const LoginScreen();
              }
              return const OnboardingScreen();
            },
          );
        },
      );
    } catch (e) {
      // Firebase not initialized - show error screen
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.red[300],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Firebase Not Configured',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'For web, please add your Firebase web app configuration.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14),
                ),
                const SizedBox(height: 24),
                const Text(
                  'To fix this:\n1. Go to Firebase Console\n2. Add a web app\n3. Copy the config\n4. Update lib/firebase_options.dart',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  static Future<bool> _hasSeenOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_kOnboardingSeenKey) ?? false;
    } catch (_) {
      return false;
    }
  }
}

/// Call this when user completes onboarding (e.g. from OnboardingScreen "Get started").
Future<void> markOnboardingSeen() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kOnboardingSeenKey, true);
  } catch (_) {}
}

