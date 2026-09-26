import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/spot_notifier.dart';

/// Bottom animated ticker bar — Spiderman pixel art + scrolling text + play button.
class BottomTicker extends ConsumerStatefulWidget {
  const BottomTicker({super.key, required this.onShare});
  final VoidCallback onShare;

  @override
  ConsumerState<BottomTicker> createState() => _BottomTickerState();
}

class _BottomTickerState extends ConsumerState<BottomTicker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scrollCtrl;
  late final Animation<Offset> _offset;

  @override
  void initState() {
    super.initState();
    _scrollCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
    _offset = Tween<Offset>(
      begin: const Offset(1, 0),
      end: const Offset(-1, 0),
    ).animate(_scrollCtrl);
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spotState = ref.watch(spotNotifierProvider);
    final isLoading = spotState.status == SpotStatus.loading;

    return Container(
      height: 56,
      color: AppColors.darkNavy,
      child: Row(
        children: [
          // ── Spiderman pixel art avatar ─────────────────
          Container(
            width: 52,
            color: AppColors.spiderRed,
            alignment: Alignment.center,
            child: const Text('🕷️', style: TextStyle(fontSize: 28)),
          ),
          // ── Scrolling ticker text ──────────────────────
          Expanded(
            child: ClipRect(
              child: SlideTransition(
                position: _offset,
                child: Text(
                  AppStrings.tickerText * 3,
                  style: GoogleFonts.pressStart2p(
                    fontSize: 9,
                    color: AppColors.textWhite,
                    letterSpacing: 0.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.visible,
                  softWrap: false,
                ),
              ),
            ),
          ),
          // ── Play / Share button ────────────────────────
          GestureDetector(
            onTap: isLoading ? null : widget.onShare,
            child: Container(
              width: 48,
              color: AppColors.greenButton,
              alignment: Alignment.center,
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.play_arrow, color: Colors.white, size: 28),
            ),
          ),
        ],
      ),
    );
  }
}
