import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

/// Left-side vertical column of pixel-art action buttons (green X + red spider).
class SideButtons extends StatelessWidget {
  const SideButtons({super.key, this.onGreenTap, this.onRedTap});

  final VoidCallback? onGreenTap;
  final VoidCallback? onRedTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        _PixelButton(
          color: AppColors.greenAction,
          child: const Text('✕', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          onTap: onGreenTap,
        ),
        const SizedBox(height: 10),
        _PixelButton(
          color: AppColors.spiderRed,
          child: const Text('🕷️', style: TextStyle(fontSize: 18)),
          onTap: onRedTap,
        ),
      ],
    );
  }
}

class _PixelButton extends StatefulWidget {
  const _PixelButton({
    required this.color,
    required this.child,
    this.onTap,
  });

  final Color color;
  final Widget child;
  final VoidCallback? onTap;

  @override
  State<_PixelButton> createState() => _PixelButtonState();
}

class _PixelButtonState extends State<_PixelButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: _pressed ? widget.color.withOpacity(0.6) : widget.color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.4), width: 2),
          boxShadow: _pressed
              ? []
              : [
                  BoxShadow(
                    color: widget.color.withOpacity(0.6),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
        ),
        alignment: Alignment.center,
        child: widget.child,
      ),
    );
  }
}
