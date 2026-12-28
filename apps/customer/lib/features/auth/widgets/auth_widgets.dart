import 'package:flutter/material.dart';
import '../styles/login_screen.styles.dart';

class AuthLayout extends StatelessWidget {
  const AuthLayout({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: LoginStyles.background,
        body: SingleChildScrollView(
          child: Column(children: [
            Container(
              height: 110,
              decoration: const BoxDecoration(
                gradient: LoginStyles.purpleGradient,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
            ),
            const SizedBox(height: 28),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: LoginStyles.card,
              child: const Icon(Icons.restaurant, size: 40),
            ),
            const SizedBox(height: 28),
            Container(
              margin: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              padding: const EdgeInsets.all(20),
              decoration: LoginStyles.card,
              child: child,
            ),
          ]),
        ),
      );
}

class AuthChoice extends StatelessWidget {
  const AuthChoice({
    super.key,
    required this.text,
    required this.selected,
    required this.onTap,
    this.icon,
  });
  final String text;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon; // icon hai to Phone/Email button, nahi to tab

  @override
  Widget build(BuildContext context) {
    final filled = selected && icon != null;
    final color = filled
        ? Colors.white
        : (selected ? LoginStyles.orange : Colors.black54);

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 44,
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            gradient: filled ? LoginStyles.orangeGradient : null,
            color: selected ? Colors.white : LoginStyles.peach,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
            ],
            Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }
}