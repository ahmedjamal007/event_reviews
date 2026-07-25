// A tiny shared theme so colours/spacing stay consistent (matches the web app).
import 'package:flutter/material.dart';

class AppColors {
  static const brand = Color(0xFF0F766E);
  static const brandDark = Color(0xFF115E59);
  static const bg = Color(0xFFECFDF5);
  static const card = Color(0xFFFFFFFF);
  static const text = Color(0xFF1F2937);
  static const muted = Color(0xFF6B7280);
  static const border = Color(0xFFE5E7EB);
  static const danger = Color(0xFFDC2626);
  static const star = Color(0xFFF59E0B);
  static const white = Color(0xFFFFFFFF);
}

class Spacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
}

class Radii {
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double full = 999;
}
