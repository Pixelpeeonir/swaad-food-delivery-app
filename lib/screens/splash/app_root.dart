import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../providers/auth_provider.dart';
import '../auth/login_screen.dart';
import '../home/main_shell.dart';
import '../onboarding/onboarding_screen.dart';
import 'splash_screen.dart';

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  bool _minTimeDone = false;
  bool _onboardingSeen = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final prefsFuture = SharedPreferences.getInstance();
    // Splash kam se kam itni der dikhegi, taaki animation poori dikhe.
    await Future.delayed(const Duration(milliseconds: 2800));
    final prefs = await prefsFuture;
    if (!mounted) return;
    setState(() {
      _onboardingSeen = prefs.getBool('onboarding_seen') ?? false;
      _minTimeDone = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    final Widget child;
    if (!_minTimeDone || !auth.isReady) {
      child = const SplashScreen(key: ValueKey('splash'));
    } else if (!_onboardingSeen) {
      child = OnboardingScreen(
        key: const ValueKey('onboarding'),
        onDone: () => setState(() => _onboardingSeen = true),
      );
    } else if (auth.isLoggedIn) {
      child = const MainShell(key: ValueKey('home'));
    } else {
      child = const LoginScreen(key: ValueKey('login'));
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 600),
      child: child,
    );
  }
}
