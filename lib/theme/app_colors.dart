import 'package:flutter/material.dart';

class AppColors {
  // ─── Primary Palette ────────────────────────────────────────────────
  static const Color primary      = Color(0xFF1A237E); // Royal Deep Blue
  static const Color primaryLight = Color(0xFF3949AB); // Medium Blue
  static const Color primaryDark  = Color(0xFF0D1257); // Very Dark Blue
  static const Color accent       = Color(0xFF5C6BC0); // Indigo accent

  // ─── Background & Surface ───────────────────────────────────────────
  static const Color background   = Color(0xFFF5F7FA); // Light Gray
  static const Color surface      = Color(0xFFFFFFFF); // Pure White
  static const Color surfaceAlt   = Color(0xFFF0F2F8); // Very Light Blue-Gray

  // ─── Text ───────────────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFF1A237E); // Primary Blue for headings
  static const Color textDark      = Color(0xFF1C1C1E); // Near Black
  static const Color textSecondary = Color(0xFF8E8E93); // Gray
  static const Color textLight     = Color(0xFFAEAEB2); // Light Gray

  // ─── Status ─────────────────────────────────────────────────────────
  static const Color success  = Color(0xFF34C759); // Green
  static const Color warning  = Color(0xFFFF9500); // Orange
  static const Color danger   = Color(0xFFFF3B30); // Red
  static const Color info     = Color(0xFF007AFF); // Blue

  // ─── Legacy (kept for backward compat) ──────────────────────────────
  static const Color waiting       = Color(0xFFFFF0F0); // Light Red Background
  static const Color upcoming      = Color(0xFFE5E9F2); // Light Blue Gray
  static const Color textFieldBackground = Color(0xFFF3F4F6);

  // ─── Gradients ──────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF1A237E), Color(0xFF3949AB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient scoreGradient = LinearGradient(
    colors: [Color(0xFF1A237E), Color(0xFF283593)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ─── Shadow ─────────────────────────────────────────────────────────
  static List<BoxShadow> get softShadow => [
    BoxShadow(
      color: const Color(0xFF1A237E).withValues(alpha: 0.06),
      blurRadius: 20,
      offset: const Offset(0, 6),
    ),
  ];

  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.05),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];
}
