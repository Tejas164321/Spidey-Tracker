import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';

/// Center comic warning card displayed when GPS sensors are needed/offline.
/// Features a prominent [ ⚡ ACTIVATE GPS / SPIDER-SENSE ] button that prompts
/// permissions, enables GPS, locks current coordinates, and marks the user's spot.
class GpsNeededCard extends StatefulWidget {
  const GpsNeededCard({
    super.key,
    required this.onActivate,
    required this.onDismiss,
    this.isLoading = false,
  });

  final Future<void> Function() onActivate;
  final VoidCallback onDismiss;
  final bool isLoading;

  @override
  State<GpsNeededCard> createState() => _GpsNeededCardState();
}

class _GpsNeededCardState extends State<GpsNeededCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final Animation<double> _scaleAnim;
  bool _activating = false;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _scaleAnim = Tween<double>(begin: 0.98, end: 1.02).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _handleActivate() async {
    if (_activating || widget.isLoading) return;
    HapticFeedback.heavyImpact();
    setState(() => _activating = true);
    try {
      await widget.onActivate();
    } finally {
      if (mounted) {
        setState(() => _activating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = _activating || widget.isLoading;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: ScaleTransition(
          scale: _scaleAnim,
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF091222),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.goldenYellow, width: 2.2),
              boxShadow: [
                BoxShadow(
                  color: AppColors.spiderRed.withValues(alpha: 0.4),
                  blurRadius: 24,
                  spreadRadius: 3,
                ),
                const BoxShadow(
                  color: Colors.black87,
                  offset: Offset(4, 6),
                  blurRadius: 0,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Top Warning Stripe Banner ──────────────────────────────
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: const BoxDecoration(
                    color: AppColors.spiderRed,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(5),
                      topRight: Radius.circular(5),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Text('⚠️', style: TextStyle(fontSize: 16)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'SPIDER-SENSE ALERT • GPS NEEDED',
                          style: GoogleFonts.pressStart2p(
                            fontSize: 7.5,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          widget.onDismiss();
                        },
                        child: const Padding(
                          padding: EdgeInsets.all(2),
                          child: Icon(Icons.close, color: Colors.white70, size: 16),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Body Content ───────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                  child: Column(
                    children: [
                      // Spider-Sense Radar Wave Icon
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF142444),
                          border: Border.all(
                            color: AppColors.neonBlue.withValues(alpha: 0.8),
                            width: 1.8,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.neonBlue.withValues(alpha: 0.35),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: const Text('📡', style: TextStyle(fontSize: 26)),
                      ),
                      const SizedBox(height: 12),

                      // Explanatory comic copy
                      Text(
                        'GPS SENSORS OFFLINE',
                        style: GoogleFonts.pressStart2p(
                          fontSize: 10,
                          color: AppColors.goldenYellow,
                          letterSpacing: 0.8,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Multiverse satellite link required to lock your coordinates and mark your Spider-Beacon on the active map.',
                        style: GoogleFonts.pressStart2p(
                          fontSize: 6.5,
                          color: const Color(0xFFCBD5E1),
                          height: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),

                      // ── Primary Action: ACTIVATE GPS BUTTON ─────────────────
                      GestureDetector(
                        onTap: busy ? null : _handleActivate,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: busy ? const Color(0xFF334155) : AppColors.spiderRed,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: busy ? Colors.grey : Colors.white,
                              width: 1.6,
                            ),
                            boxShadow: busy
                                ? []
                                : [
                                    BoxShadow(
                                      color: AppColors.spiderRed.withValues(alpha: 0.5),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                    const BoxShadow(
                                      color: Colors.black,
                                      offset: Offset(2, 3),
                                      blurRadius: 0,
                                    ),
                                  ],
                          ),
                          alignment: Alignment.center,
                          child: busy
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const SizedBox(
                                      width: 14,
                                      height: 14,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      'ACTIVATING GPS...',
                                      style: GoogleFonts.pressStart2p(
                                        fontSize: 7.5,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text('⚡', style: TextStyle(fontSize: 14)),
                                    const SizedBox(width: 8),
                                    Text(
                                      'ACTIVATE GPS SENSORS',
                                      style: GoogleFonts.pressStart2p(
                                        fontSize: 7.5,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Secondary Dismiss option
                      TextButton(
                        onPressed: widget.onDismiss,
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                        ),
                        child: Text(
                          'BROWSE MAP OFFLINE',
                          style: GoogleFonts.pressStart2p(
                            fontSize: 6,
                            color: AppColors.textLightBlue.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
