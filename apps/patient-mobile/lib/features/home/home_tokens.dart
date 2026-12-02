import 'package:flutter/material.dart';

abstract final class HT {
  static const ink = Color(0xFF0B1F33), secondary = Color(0xFF587087);
  static const base = Color(0xFFEEF4F8), tealText = Color(0xFF0F7F73);
  static const mint = Color(0xFF7CF2E1), deep = Color(0xFF14B8A6);
  static const alert = Color(0xFFFF4D4F);
  static const teal = [Color(0xFF5EEAD4), Color(0xFF2DD4BF)];
  static const violet = [Color(0xFFB79BFF), Color(0xFF7C4DFF)];
  static const blue = [Color(0xFF7CB4FF), Color(0xFF2F6BFF)];
  static const orange = [Color(0xFFFFB27A), Color(0xFFFF6B3D)];
  static const red = [Color(0xFFFF8A8F), Color(0xFFF0384A)];
  static const doctor = [Color(0xFF5EEAD4), deep, Color(0xFF0F8F86)];
  static const recordHeroRadius = 26.0;
  static const recordHero = [ink, Color(0xFF14507A), Color(0xFF12958A)];
  static const chipText = Color(0xFF35506A);
  static const green = [Color(0xFF6EE7A0), Color(0xFF22A65A)];
  static const slate = [Color(0xFF94A3B8), Color(0xFF475569)];
  static const serviceTile = 20.0, featured = 22.0, serviceIcon = 13.0;
  static const card = 24.0, hero = 28.0, banner = 16.0, chip = 14.0;
  static const pill = 999.0, margin = 16.0, gap = 10.0;
  // Includes the nav's internal padding and scaled labels up to 1.3x.
  static const navHeight = 72.0;
  static TextStyle text(double size,
          {Color color = ink, bool medium = false}) =>
      TextStyle(
          fontSize: size,
          color: color,
          fontWeight: medium ? FontWeight.w500 : FontWeight.w400,
          height: 1.25);
}
