import 'package:flutter/material.dart';

class LoginStyles {
  static const background = Color(0xFFFFF8F5);
  static const title = TextStyle(fontSize: 24, fontWeight: FontWeight.w700);

  static final card = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(24),
    boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 20)],
  );

  static final button = FilledButton.styleFrom(
    backgroundColor: const Color(0xFFFF6B2C),
    minimumSize: const Size.fromHeight(52),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  );

  static InputDecoration input(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      );
}