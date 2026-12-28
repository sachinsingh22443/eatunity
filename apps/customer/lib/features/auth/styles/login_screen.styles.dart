import 'package:flutter/material.dart';

class LoginStyles {
  static const background = Color(0xFFFFF8F5);
  static const orange = Color(0xFFFF6B2C);
  static const peach = Color(0xFFFFF3EC);
  static const title = TextStyle(fontSize: 22, fontWeight: FontWeight.w700);
  static const subtitle = TextStyle(fontSize: 13, color: Colors.black54);

  static const orangeGradient =
      LinearGradient(colors: [Color(0xFFFF8A3D), Color(0xFFFF5A2C)]);
  static const purpleGradient =
      LinearGradient(colors: [Color(0xFF5B2A91), Color(0xFFA247B5)]);

  static final card = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(24),
    boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 20)],
  );

  static final button = FilledButton.styleFrom(
    backgroundColor: orange,
    minimumSize: const Size.fromHeight(52),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  );

  static InputDecoration input(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      );
}