import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../screens/splash_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/login_screen.dart';
import '../screens/home_screen.dart';
import '../screens/transfer_screen.dart';
import '../screens/add_money_screen.dart';
import '../screens/airtime_screen.dart';
import '../screens/bills_screen.dart';
import '../screens/history_screen.dart';
import '../screens/referrals_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/support_screen.dart';
import '../screens/signup/signup_phone.dart';
import '../screens/signup/signup_otp.dart';
import '../screens/signup/signup_kyc.dart';
import '../screens/signup/signup_pin.dart';
import '../screens/signup/signup_welcome.dart';

class AppRouter {
  static GoRouter router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (ctx, state) => const SplashScreen()),
      GoRoute(
        path: '/onboarding',
        builder: (ctx, state) => const OnboardingScreen(),
      ),
      GoRoute(path: '/login', builder: (ctx, state) => const LoginScreen()),
      GoRoute(path: '/home', builder: (ctx, state) => const HomeScreen()),
      GoRoute(
        path: '/transfer',
        builder: (ctx, state) => const TransferScreen(),
      ),
      GoRoute(
        path: '/add-money',
        builder: (ctx, state) => const AddMoneyScreen(),
      ),
      GoRoute(path: '/airtime', builder: (ctx, state) => const AirtimeScreen()),
      GoRoute(path: '/bills', builder: (ctx, state) => const BillsScreen()),
      GoRoute(path: '/history', builder: (ctx, state) => const HistoryScreen()),
      GoRoute(
        path: '/referrals',
        builder: (ctx, state) => const ReferralsScreen(),
      ),
      GoRoute(path: '/profile', builder: (ctx, state) => const ProfileScreen()),
      GoRoute(
        path: '/notifications',
        builder: (ctx, state) => const NotificationsScreen(),
      ),
      GoRoute(path: '/support', builder: (ctx, state) => const SupportScreen()),
      GoRoute(
        path: '/signup/phone',
        builder: (ctx, state) => const SignupPhoneScreen(),
      ),
      GoRoute(
        path: '/signup/otp',
        builder: (ctx, state) => const SignupOtpScreen(),
      ),
      GoRoute(
        path: '/signup/kyc',
        builder: (ctx, state) => const SignupKycScreen(),
      ),
      GoRoute(
        path: '/signup/pin',
        builder: (ctx, state) => const SignupPinScreen(),
      ),
      GoRoute(
        path: '/signup/welcome',
        builder: (ctx, state) => const SignupWelcomeScreen(),
      ),
    ],
  );

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('isLoggedIn') ?? false;
  }

  static Future<void> setLoggedIn(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', value);
  }
}

// Custom page transition with fade + slide
CustomTransitionPage<T> buildPageWithFadeTransition<T>({
  required BuildContext context,
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 400),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeInOut,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.05, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
