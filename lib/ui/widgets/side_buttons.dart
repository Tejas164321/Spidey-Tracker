import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

/// Floating pixel-art action strip docked gracefully over the map.
/// Houses the Green '✕' (Dismiss spot) and Red '🕷️' (Drop beacon) arcade buttons.
class FloatingPixelActionStrip extends StatelessWidget {
  const FloatingPixelActionStrip({
    super.key,
    this.onGreenTap,
    this.onRedTap,
  });

  final VoidCallback? onGreenTap;
  final VoidCallback? onRedTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xF2070B19), // 95% opacity dark cyber navy
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: AppColors.neonBlue.withValues(alpha: 0.85),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.neonBlue.withValues(alpha: 0.35),
            blurRadius: 10,
            spreadRadius: 1,
            offset: const Offset(0, 2),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.7),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // ── Mini Cyber Top Vent/Grip ─────────────────────
          _buildTopGrip(),
          const SizedBox(height: 6),

          // ── Green Button: Dismiss / Clear Spot ───────────
          _TactileArcadeButton(
            color: AppColors.greenAction,
            shadowColor: const Color(0xFF007A33),
            highlightColor: const Color(0xFF69F0AE),
            glowColor: AppColors.greenAction.withValues(alpha: 0.5),
            onTap: onGreenTap,
            child: const Text(
              '✕',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'CLEAR',
            style: GoogleFonts.pressStart2p(
              fontSize: 4.5,
              color: AppColors.greenAction,
              letterSpacing: 0.4,
            ),
          ),

          const SizedBox(height: 8),

          // ── Retro Pixel Divider ─────────────────────────
          _buildDivider(),

          const SizedBox(height: 8),

          // ── Red Button: Drop / Refresh Beacon ────────────
          _TactileArcadeButton(
            color: AppColors.spiderRed,
            shadowColor: const Color(0xFF8B0000),
            highlightColor: const Color(0xFFFF5252),
            glowColor: AppColors.spiderRed.withValues(alpha: 0.6),
            onTap: onRedTap,
            child: const Text('🕷️', style: TextStyle(fontSize: 16)),
          ),
          const SizedBox(height: 3),
          Text(
            'BEACON',
            style: GoogleFonts.pressStart2p(
              fontSize: 4.5,
              color: AppColors.spiderRed,
              letterSpacing: 0.4,
            ),
          ),

          const SizedBox(height: 6),

          // ── Bottom Live Sensor Status ────────────────────
          _buildBottomIndicator(),
        ],
      ),
    );
  }

  Widget _buildTopGrip() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 4,
          height: 3,
          decoration: BoxDecoration(
            color: AppColors.orangeCorner,
            borderRadius: BorderRadius.circular(0.5),
          ),
        ),
        const SizedBox(width: 3),
        Container(
          width: 16,
          height: 2,
          color: AppColors.neonBlue.withValues(alpha: 0.7),
        ),
        const SizedBox(width: 3),
        Container(
          width: 4,
          height: 3,
          decoration: BoxDecoration(
            color: AppColors.orangeCorner,
            borderRadius: BorderRadius.circular(0.5),
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            color: AppColors.neonBlue.withValues(alpha: 0.25),
          ),
        ),
        Container(
          width: 3,
          height: 3,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: const BoxDecoration(
            color: AppColors.neonBlue,
            shape: BoxShape.circle,
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            color: AppColors.neonBlue.withValues(alpha: 0.25),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 4,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.greenAction,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.greenAction.withValues(alpha: 0.8),
                blurRadius: 4,
              ),
            ],
          ),
        ),
        const SizedBox(width: 3),
        Text(
          'GPS',
          style: GoogleFonts.pressStart2p(
            fontSize: 4.5,
            color: AppColors.textLightBlue.withValues(alpha: 0.75),
          ),
        ),
      ],
    );
  }
}

/// Backward compatibility alias
typedef SideButtons = FloatingPixelActionStrip;

class _TactileArcadeButton extends StatefulWidget {
  const _TactileArcadeButton({
    required this.color,
    required this.shadowColor,
    required this.highlightColor,
    required this.glowColor,
    required this.child,
    this.onTap,
  });

  final Color color;
  final Color shadowColor;
  final Color highlightColor;
  final Color glowColor;
  final Widget child;
  final VoidCallback? onTap;

  @override
  State<_TactileArcadeButton> createState() => _TactileArcadeButtonState();
}

class _TactileArcadeButtonState extends State<_TactileArcadeButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() => _pressed = true);
        HapticFeedback.lightImpact();
      },
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 60),
        width: 38,
        height: 38,
        transform: Matrix4.translationValues(0, _pressed ? 2 : 0, 0),
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: BorderRadius.circular(4),
          border: Border(
            top: BorderSide(
              color: _pressed ? widget.color : widget.highlightColor,
              width: 1.5,
            ),
            left: BorderSide(
              color: _pressed ? widget.color : widget.highlightColor,
              width: 1.5,
            ),
            right: BorderSide(
              color: _pressed ? widget.color : widget.shadowColor,
              width: 1.5,
            ),
            bottom: BorderSide(
              color: _pressed ? widget.color : widget.shadowColor,
              width: _pressed ? 1.5 : 3.0,
            ),
          ),
          boxShadow: _pressed
              ? []
              : [
                  BoxShadow(
                    color: widget.glowColor,
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        alignment: Alignment.center,
        child: widget.child,
      ),
    );
  }
}
