import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../auth/screens/login_screen.dart';

const _slides = [
  (Icons.soup_kitchen, 'Home-cooked Food', 'Fresh meals made by verified home chefs.'),
  (Icons.fitness_center, 'Eat Healthy, Live Healthy', 'Diet plans with gym and trainer support.'),
  (Icons.apartment, 'PG Stays and Gyms', 'Find places to stay and train near you.'),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final pages = PageController();
  int page = 0;

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  Future<void> finish() async {
    await SharedPreferencesAsync().setBool('introSeen', true);
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  void next() {
    if (page == _slides.length - 1) {
      finish();
    } else {
      pages.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFFFF8F5),
        body: SafeArea(
          child: Column(children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: finish, child: const Text('Skip')),
            ),
            Expanded(
              child: PageView.builder(
                controller: pages,
                itemCount: _slides.length,
                onPageChanged: (value) => setState(() => page = value),
                itemBuilder: (_, index) {
                  final (icon, title, text) = _slides[index];
                  return Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Container(
                        width: 200,
                        height: 200,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                              colors: [Color(0xFF5B2A91), Color(0xFFA247B5)]),
                        ),
                        child: Icon(icon, size: 90, color: Colors.white),
                      ),
                      const SizedBox(height: 40),
                      Text(title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 12),
                      Text(text,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16, color: Colors.black54)),
                    ]),
                  );
                },
              ),
            ),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 0; i < _slides.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: i == page ? 26 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == page ? const Color(0xFFFF6B2C) : Colors.black12,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
            ]),
            Padding(
              padding: const EdgeInsets.all(24),
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B2C),
                  minimumSize: const Size.fromHeight(54),
                ),
                onPressed: next,
                child: Text(page == _slides.length - 1 ? 'Get Started' : 'Next'),
              ),
            ),
          ]),
        ),
      );
}