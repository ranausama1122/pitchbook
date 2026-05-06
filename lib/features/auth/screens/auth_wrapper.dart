import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_provider.dart';
import 'onboarding_screen.dart';
import '../../user/screens/user_home_screen.dart';
import '../../owner/screens/owner_home_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // context.watch rebuilds this widget every time AuthProvider notifies
    final authProvider = context.watch<AuthProvider>();

    debugPrint('AuthWrapper status: ${authProvider.status} | role: ${authProvider.currentUser?.role}');

    switch (authProvider.status) {

    // ── Still checking Firebase session ──
      case AuthStatus.checking:
        return const _LoadingScreen();

    // ── User is logged in ──────────────
      case AuthStatus.authenticated:
      // FIX: Read role from currentUser fetched from Firestore
      // Never trust Firebase Auth alone — always use Firestore role
        final role = authProvider.currentUser?.role ?? 'player';
        debugPrint('Routing to: $role dashboard');

        if (role == 'owner') {
          return const OwnerHomeScreen();
        }
        return const UserHomeScreen();

    // ── Not logged in ──────────────────
      case AuthStatus.unauthenticated:
        return const OnboardingScreen();
    }
  }
}

// Shown while checking Firebase session
class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF0F4C35),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('🏏', style: TextStyle(fontSize: 52)),
            SizedBox(height: 20),
            Text(
              'PitchBook',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
            SizedBox(height: 32),
            CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2.5,
            ),
          ],
        ),
      ),
    );
  }
}