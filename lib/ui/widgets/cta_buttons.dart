import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';

/// The two yellow CTA buttons — WATCH TRAILER & GET TICKETS.
class CtaButtons extends StatelessWidget {
  const CtaButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.deepBlue,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: _YellowButton(
              label: AppStrings.watchTrailer,
              onTap: () => _launch(AppStrings.trailerUrl),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _YellowButton(
              label: AppStrings.getTickets,
              onTap: () => _launch(AppStrings.ticketsUrl),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }
}

class _YellowButton extends StatefulWidget {
  const _YellowButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  State<_YellowButton> createState() => _YellowButtonState();
}

class _YellowButtonState extends State<_YellowButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: _pressed
              ? AppColors.goldenYellow.withOpacity(0.7)
              : AppColors.goldenYellow,
          border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
          boxShadow: _pressed
              ? []
              : [
                  BoxShadow(
                    color: AppColors.goldenYellow.withOpacity(0.4),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
        ),
        alignment: Alignment.center,
        child: Text(
          widget.label,
          style: GoogleFonts.pressStart2p(
            fontSize: 8,
            color: AppColors.darkNavy,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }
}
