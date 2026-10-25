import 'package:flutter/material.dart';

/// Central colour palette for Spidey Tracker.
/// All colours are derived from the reference UI image.
abstract class AppColors {
  // ── Spider-Man Pixel Theme Tokens ─────────────────────────
  static const Color primaryRed       = Color(0xFFEB0000);
  static const Color accentBlue       = Color(0xFF0069CD);
  static const Color backgroundTop    = Color(0xFF061D47);
  static const Color backgroundBottom = Color(0xFF1345A4);
  static const Color textLight        = Color(0xFFFFFFFF);
  static const Color blackOutline     = Color(0xFF000000);

  // ── Background ─────────────────────────────────────────────
  static const Color darkNavy = Color(0xFF070E1C);
  static const Color deepBlue = Color(0xFF0A1628);
  static const Color mapBlue  = Color(0xFF0D1F3C);

  // ── Neon / Border ──────────────────────────────────────────
  static const Color neonBlue       = Color(0xFF00BFFF);
  static const Color neonBlueDark   = Color(0xFF0088CC);
  static const Color borderBlue     = Color(0xFF1E90FF);
  static const Color pixelBorderBg  = Color(0xFF0044AA);

  // ── Accent ─────────────────────────────────────────────────
  static const Color spiderRed    = Color(0xFFCC0000);
  static const Color spiderRedBg  = Color(0xFF8B0000);
  static const Color goldenYellow = Color(0xFFFFCC00);
  static const Color yellowButton = Color(0xFFFFCC00);
  static const Color orangeCorner = Color(0xFFFF6600);
  static const Color greenAction  = Color(0xFF00AA44);
  static const Color greenButton  = Color(0xFF22CC55);

  // ── Text ───────────────────────────────────────────────────
  static const Color textWhite    = Color(0xFFFFFFFF);
  static const Color textLightBlue = Color(0xFFADD8E6);
  static const Color textNeonBlue  = Color(0xFF00BFFF);

  // ── Marker ─────────────────────────────────────────────────
  static const Color markerStar   = Color(0xFF1E90FF);
  static const Color markerSpider = Color(0xFF00BB44);

  // ── Web / Radar ────────────────────────────────────────────
  static const Color webLine      = Color(0xFF1E90FF);
  static const Color webGlow      = Color(0xFF00BFFF);

  // ── Transparent overlays ───────────────────────────────────
  static const Color semiDark = Color(0xCC070E1C);
}
