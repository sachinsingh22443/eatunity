import 'package:flutter/material.dart';
import 'package:flutter_shared/flutter_shared.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../auth/screens/login_screen.dart';
import '../home/home_screen.dart';
import '../onboarding/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));

  @override
  void initState() {
    super.initState();
    start();
  }

  Future<void> start() async {
    final token = readRefreshToken();
    final intro = SharedPreferencesAsync().getBool('introSeen');
    await controller.forward();
    await Future.delayed(const Duration(milliseconds: 700));
    final loggedIn = await token != null;
    final introSeen = await intro ?? false;
    if (!mounted) return;

    final Widget next = loggedIn
        ? const HomeScreen()
        : (introSeen ? const LoginScreen() : const OnboardingScreen());

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, _, _) => next,
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Animation<double> step(double from, double to, [Curve curve = Curves.easeOutCubic]) =>
      CurvedAnimation(parent: controller, curve: Interval(from, to, curve: curve));

  // Neeche se upar aata hua fade
  Widget rise(double from, double to, Widget child) {
    final animation = step(from, to);
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.8), end: Offset.zero).animate(animation),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2A0845), Color(0xFF5B2A91), Color(0xFFA247B5)],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: step(0, 0.4, Curves.easeOutBack),
                child: Container(
                  padding: const EdgeInsets.all(26),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: const [BoxShadow(color: Color(0x66FF8A3D), blurRadius: 48)],
                  ),
                  child: const Icon(Icons.restaurant, size: 56, color: Color(0xFFFF6B2C)),
                ),
              ),
              const SizedBox(height: 28),
              rise(
                0.3,
                0.6,
                const Text('EatUnity',
                    style: TextStyle(
                        fontSize: 40, fontWeight: FontWeight.w800, color: Colors.white)),
              ),
              const SizedBox(height: 12),
              rise(
                0.55,
                0.8,
                const Text('Ghar ka Khana,',
                    style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white)),
              ),
              const SizedBox(height: 4),
              rise(
                0.75,
                1,
                const Text('Swad aur Sehat bhi ✨',
                    style: TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFFFFB067))),
              ),
            ],
          ),
        ),
      );
}