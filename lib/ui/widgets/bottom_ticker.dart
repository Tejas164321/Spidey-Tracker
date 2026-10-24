import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/spot_notifier.dart';

/// Bottom animated ticker bar — Spiderman cyber avatar + explanatory scrolling multiverse telemetry + tactile arcade action button.
class BottomTicker extends ConsumerStatefulWidget {
  const BottomTicker({
    super.key,
    required this.onBugleSnap,
  });

  final VoidCallback onBugleSnap;

  @override
  ConsumerState<BottomTicker> createState() => _BottomTickerState();
}

class _BottomTickerState extends ConsumerState<BottomTicker>
    with TickerProviderStateMixin {
  late final AnimationController _scrollCtrl;
  late final Animation<Offset> _offset;
  late final AnimationController _pulseCtrl;

  static const String _tickerMessage =
      '🕷️ GLOBAL SPIDER-GRID ACTIVE (VANISHES IN 3H)  ■  📍 MOVED? TAP SPIDER-TRACER TO RELOCATE  ■  📸 SNAP EVIDENCE OR ADD MULTIVERSE PHOTOS  ■  ⏳ SPOTS AUTO-VANISH AFTER 3 HOURS  ■  ⚡ TAP SPIDEY SENSE TO LOCATE ALLIES  ■  🌐 GLOBAL COVERAGE DETECTED  ■  ';

  @override
  void initState() {
    super.initState();
    _scrollCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _offset = Tween<Offset>(
      begin: const Offset(1, 0),
      end: const Offset(-1, 0),
    ).animate(_scrollCtrl);

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spotState = ref.watch(spotNotifierProvider);
    final isLoading = spotState.status == SpotStatus.loading;

    return Container(
      height: 52,
      decoration: BoxDecoration(
        color: AppColors.darkNavy,
        border: Border.symmetric(
          horizontal: BorderSide(
            color: AppColors.neonBlue.withValues(alpha: 0.35),
            width: 1.5,
          ),
        ),
      ),
      child: Row(
        children: [
          // ── Left: Cyber Spidey Operative Badge ───────────
          Container(
            width: 62,
            height: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.deepBlue,
              border: Border(
                right: BorderSide(
                  color: AppColors.neonBlue.withValues(alpha: 0.4),
                  width: 1.5,
                ),
              ),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text('🕷️', style: TextStyle(fontSize: 20)),
                ),
                // Mini LIVE status pill
                Positioned(
                  bottom: 3,
                  child: AnimatedBuilder(
                    animation: _pulseCtrl,
                    builder: (_, __) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppColors.spiderRed.withValues(
                            alpha: 0.7 + 0.3 * _pulseCtrl.value,
                          ),
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Text(
                          'LIVE',
                          style: GoogleFonts.pressStart2p(
                            fontSize: 4.5,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // ── Center: Meaningful Informative Scrolling Telemetry ─
          Expanded(
            child: Container(
              color: AppColors.deepBlue.withValues(alpha: 0.4),
              child: ClipRect(
                child: SlideTransition(
                  position: _offset,
                  child: Center(
                    child: Text(
                      _tickerMessage * 2,
                      style: GoogleFonts.pressStart2p(
                        fontSize: 7.5,
                        color: AppColors.textWhite,
                        letterSpacing: 0.8,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.visible,
                      softWrap: false,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Right: Daily Bugle Scoop Snapshot Trigger ──────
          _ComicBugleSnapTrigger(
            isLoading: isLoading,
            pulseValue: _pulseCtrl,
            onTap: widget.onBugleSnap,
          ),
        ],
      ),
    );
  }
}

/// Detailed comic Peter Parker / Daily Bugle shutter trigger button
class _ComicBugleSnapTrigger extends StatefulWidget {
  const _ComicBugleSnapTrigger({
    required this.isLoading,
    required this.pulseValue,
    required this.onTap,
  });

  final bool isLoading;
  final Animation<double> pulseValue;
  final VoidCallback onTap;

  @override
  State<_ComicBugleSnapTrigger> createState() => _ComicBugleSnapTriggerState();
}

class _ComicBugleSnapTriggerState extends State<_ComicBugleSnapTrigger> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        if (widget.isLoading) return;
        setState(() => _pressed = true);
        HapticFeedback.heavyImpact();
      },
      onTapUp: (_) {
        setState(() => _pressed = false);
        if (!widget.isLoading) widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 60),
        width: 68,
        height: double.infinity,
        transform: Matrix4.translationValues(0, _pressed ? 2 : 0, 0),
        decoration: BoxDecoration(
          color: AppColors.spiderRed, // Pure Spider-Man Red Comic Base
          border: const Border(
            left: BorderSide(color: Colors.black, width: 2.2),
            top: BorderSide(color: Color(0xFFD32F2F), width: 1.5),
            bottom: BorderSide(color: Colors.black, width: 2.5),
          ),
          boxShadow: _pressed
              ? []
              : const [
                  BoxShadow(
                    color: Colors.black,
                    offset: Offset(-1, 2),
                    blurRadius: 0,
                  ),
                ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.isLoading)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                else ...[
                  // Animated Shutter Camera Icon with Flash Pulse
                  AnimatedBuilder(
                    animation: widget.pulseValue,
                    builder: (_, __) {
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.goldenYellow.withValues(
                                alpha: 0.6 + 0.4 * widget.pulseValue.value,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.goldenYellow.withValues(
                                    alpha: 0.8 * widget.pulseValue.value,
                                  ),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 3),
                          const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 15,
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'BUGLE',
                    style: GoogleFonts.pressStart2p(
                      fontSize: 5.5,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    'SNAP',
                    style: GoogleFonts.pressStart2p(
                      fontSize: 5,
                      color: AppColors.goldenYellow,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
