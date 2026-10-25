import 'package:flutter/material.dart';

/// Central theme tokens and constants for Spidey Tracker.
/// Theme tokens (Spider-Man pixel aesthetic):
/// - primary red:      #EB0000
/// - accent blue:      #0069CD
/// - background top:   #061D47
/// - background bottom:#1345A4
/// - text / light:     #FFFFFF
/// - black outline:    #000000
abstract class AppTheme {
  // ── Core Theme Colors ───────────────────────────────────────────────────────
  static const Color primaryRed = Color(0xFFEB0000);
  static const Color accentBlue = Color(0xFF0069CD);
  static const Color backgroundTop = Color(0xFF061D47);
  static const Color backgroundBottom = Color(0xFF1345A4);
  static const Color textLight = Color(0xFFFFFFFF);
  static const Color blackOutline = Color(0xFF000000);

  // Additional shading tokens for depth and pixel fidelity
  static const Color shadowRed = Color(0xFFA80000);
  static const Color darkBlue = Color(0xFF004080);
  static const Color iceWhite = Color(0xFFD0E8FF);

  // ── Gradient Stops & Colors ────────────────────────────────────────────────
  // Vertical linear gradient: dark at the top, lighter at the bottom:
  // 0%   #061D47
  // 25%  #092557
  // 40%  #0B2961
  // 60%  #133A8A
  // 80%  #13409B
  // 100% #1345A4
  static const List<Color> gradientColors = [
    Color(0xFF061D47), // 0%
    Color(0xFF092557), // 25%
    Color(0xFF0B2961), // 40%
    Color(0xFF133A8A), // 60%
    Color(0xFF13409B), // 80%
    Color(0xFF1345A4), // 100%
  ];

  static const List<double> gradientStops = [
    0.0,
    0.25,
    0.40,
    0.60,
    0.80,
    1.0,
  ];

  static const LinearGradient defaultGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: gradientColors,
    stops: gradientStops,
  );

  /// Default scaffold background decoration for screens across the app
  static BoxDecoration get scaffoldBackgroundDecoration => const BoxDecoration(
        gradient: defaultGradient,
      );
}
