import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/spot_notifier.dart';

/// Bottom sheet dialog shown when user taps "Share Your Spidey!".
class ShareSpideySheet extends ConsumerWidget {
  const ShareSpideySheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const ShareSpideySheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(spotNotifierProvider);
    final notifier = ref.read(spotNotifierProvider.notifier);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.deepBlue,
        border: Border(
          top: BorderSide(color: AppColors.neonBlue, width: 2),
          left: BorderSide(color: AppColors.neonBlue, width: 2),
          right: BorderSide(color: AppColors.neonBlue, width: 2),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.neonBlue.withOpacity(0.5),
            blurRadius: 20,
          ),
        ],
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        top: 20,
        left: 20,
        right: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: AppColors.neonBlue,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Title
          Text(
            '🕷️  SPOT YOUR SPIDEY!',
            style: GoogleFonts.pressStart2p(
              fontSize: 12,
              color: AppColors.textWhite,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Share your location with\nnearby Spider-Man fans!',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: AppColors.textLightBlue,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),

          // Existing active spot message
          if (state.myActiveSpot != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.greenAction.withOpacity(0.15),
                border: Border.all(color: AppColors.greenAction),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Row(
                children: [
                  const Icon(Icons.check_circle,
                      color: AppColors.greenAction, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'You\'re already spotted!\nYour location is live on the map.',
                      style: GoogleFonts.pressStart2p(
                        fontSize: 7,
                        color: AppColors.greenAction,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _actionButton(
              label: 'REMOVE MY SPOT',
              color: AppColors.spiderRed,
              onTap: () {
                notifier.deleteMySpot();
                Navigator.pop(context);
              },
            ),
          ] else ...[
            // Photo preview
            if (state.pendingImage != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Image.file(
                  state.pendingImage!,
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Error message
            if (state.status == SpotStatus.error && state.errorMessage != null) ...[
              Text(
                state.errorMessage!,
                style: GoogleFonts.pressStart2p(
                  fontSize: 7,
                  color: AppColors.spiderRed,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
            ],

            // Add photo button
            _outlineButton(
              label: state.pendingImage != null
                  ? '📸  CHANGE PHOTO'
                  : '📸  ADD A PHOTO (OPTIONAL)',
              onTap: () => notifier.pickImage(),
            ),
            const SizedBox(height: 12),

            // Share button
            _actionButton(
              label: state.status == SpotStatus.loading
                  ? 'SPOTTING...'
                  : AppStrings.shareSpidey,
              color: AppColors.spiderRed,
              onTap: state.status == SpotStatus.loading
                  ? null
                  : () async {
                      await notifier.shareSpidey();
                      if (context.mounted &&
                          ref.read(spotNotifierProvider).status ==
                              SpotStatus.success) {
                        Navigator.pop(context);
                      }
                    },
            ),
          ],
          const SizedBox(height: 8),
          Text(
            'YOUR SPOT VANISHES AFTER 4 HOURS',
            style: GoogleFonts.pressStart2p(
              fontSize: 6,
              color: AppColors.textLightBlue.withOpacity(0.6),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _actionButton({
    required String label,
    required Color color,
    VoidCallback? onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          color: onTap == null ? color.withOpacity(0.4) : color,
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.pressStart2p(
              fontSize: 9,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _outlineButton({
    required String label,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.neonBlue, width: 1),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.pressStart2p(
              fontSize: 8,
              color: AppColors.neonBlue,
            ),
          ),
        ),
      ),
    );
  }
}
