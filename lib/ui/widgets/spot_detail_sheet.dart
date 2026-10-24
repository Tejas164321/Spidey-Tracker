import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/spidey_random_photos.dart';
import '../../data/models/spot_model.dart';
import '../../providers/spot_notifier.dart';
import '../screens/spidey_hud_camera_screen.dart';
import 'spidey_avatar_badge.dart';
import 'vintage_comic_photo_frame.dart';

/// Bottom sheet shown when user taps a spot marker on the map.
class SpotDetailSheet extends ConsumerWidget {
  const SpotDetailSheet({
    super.key,
    required this.spot,
    required this.isMySpot,
    this.onDelete,
  });

  final SpotModel spot;
  final bool isMySpot;
  final VoidCallback? onDelete;

  static Future<void> show(
    BuildContext context,
    SpotModel spot,
    bool isMySpot, {
    VoidCallback? onDelete,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => SpotDetailSheet(
        spot: spot,
        isMySpot: isMySpot,
        onDelete: onDelete,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.deepBlue,
        border: const Border(
          top: BorderSide(color: AppColors.neonBlue, width: 2),
          left: BorderSide(color: AppColors.neonBlue, width: 2),
          right: BorderSide(color: AppColors.neonBlue, width: 2),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.neonBlue.withValues(alpha: 0.4),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 10),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.neonBlue,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row
                // Header row with Spider-Man face component & cut / close button
                Builder(
                  builder: (context) {
                    final variantStyle = SpideyAvatarStyleExtension.fromSeed(
                      '${spot.nickname}_${spot.userId}_${spot.id}',
                    );

                    return Row(
                      children: [
                        // Distinct 2D comic Spider-Man Face Component
                        SpideyAvatarBadge(
                          style: variantStyle,
                          size: 42,
                          isOwn: isMySpot,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      spot.nickname,
                                      style: GoogleFonts.pressStart2p(
                                        fontSize: 9.5,
                                        color: AppColors.textWhite,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
                                    decoration: BoxDecoration(
                                      color: variantStyle.themeColor.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(2),
                                      border: Border.all(color: variantStyle.themeColor, width: 1.0),
                                    ),
                                    child: Text(
                                      variantStyle.shortCode,
                                      style: GoogleFonts.pressStart2p(
                                        fontSize: 5.0,
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${isMySpot ? "YOUR SPOT" : "SPIDEY ALLY"} • ${_timeAgo(spot.createdAt)}',
                                style: GoogleFonts.pressStart2p(
                                  fontSize: 6.8,
                                  color: AppColors.textLightBlue,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Action / Cut Button
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isMySpot && onDelete != null)
                              IconButton(
                                tooltip: 'Delete Spot',
                                icon: const Icon(Icons.delete_outline,
                                    color: AppColors.spiderRed, size: 20),
                                onPressed: () {
                                  Navigator.pop(context);
                                  onDelete!();
                                },
                              ),
                            GestureDetector(
                              onTap: () {
                                HapticFeedback.selectionClick();
                                Navigator.pop(context);
                              },
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF141E32),
                                  borderRadius: BorderRadius.circular(3),
                                  border: Border.all(color: AppColors.goldenYellow, width: 1.4),
                                ),
                                child: const Icon(Icons.close, color: Colors.white, size: 15),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),
                // Expiry bar (3-hour vanish timer)
                _ExpiryBar(createdAt: spot.createdAt, expiresAt: spot.expiresAt),
                const SizedBox(height: 12),

                // Daily Bugle Scoop Photo in Vintage Spider-Man Comic Frame
                if (spot.imageUrl != null && spot.imageUrl!.isNotEmpty) ...[
                  VintageComicPhotoFrame(
                    imageUrl: spot.imageUrl!,
                    nickname: spot.nickname,
                    headline: spot.city,
                    createdAt: spot.createdAt,
                    remainingDuration: spot.expiresAt.difference(DateTime.now()),
                    interactive: true,
                  ),
                  const SizedBox(height: 12),
                ],

                // Scoop Headline / Intel Report (when no photo attached)
                if (spot.city.isNotEmpty &&
                    (spot.imageUrl == null || spot.imageUrl!.isEmpty)) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0C1628),
                      border: Border.all(
                        color: AppColors.neonBlue.withValues(alpha: 0.5),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('📰', style: TextStyle(fontSize: 14)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'SCOOP INTEL:',
                                style: GoogleFonts.pressStart2p(
                                  fontSize: 5.5,
                                  color: AppColors.goldenYellow,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                spot.city,
                                style: GoogleFonts.pressStart2p(
                                  fontSize: 7.5,
                                  color: Colors.white,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],

                // ── My Spot Action: Attach / Update Photo Evidence (3H) ──
                if (isMySpot) ...[
                  _AttachEvidenceButton(spot: spot),
                  const SizedBox(height: 6),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'JUST NOW';
    if (diff.inHours < 1) return '${diff.inMinutes}M AGO';
    return '${diff.inHours}H AGO';
  }
}

class _AttachEvidenceButton extends ConsumerWidget {
  const _AttachEvidenceButton({required this.spot});
  final SpotModel spot;

  void _showImageOptions(BuildContext context, WidgetRef ref) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => Container(
        decoration: const BoxDecoration(
          color: AppColors.darkNavy,
          border: Border(
            top: BorderSide(color: AppColors.goldenYellow, width: 2),
            left: BorderSide(color: AppColors.goldenYellow, width: 2),
            right: BorderSide(color: AppColors.goldenYellow, width: 2),
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Text('📸', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
                Text(
                  'ATTACH PHOTO EVIDENCE (3H)',
                  style: GoogleFonts.pressStart2p(
                    fontSize: 7.5,
                    color: AppColors.goldenYellow,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            // Option 1: Live Iron Spider HUD Camera
            _SheetOptionTile(
              icon: Icons.camera_alt,
              title: 'OPEN SPIDEY HUD CAMERA',
              subtitle: 'LOOK THROUGH IRON SPIDER OCULAR LENSES',
              color: AppColors.spiderRed,
              onTap: () async {
                Navigator.pop(bottomSheetContext);
                Navigator.pop(context);
                await SpideyHudCameraScreen.open(
                  context,
                  spideyName: spot.nickname,
                );
              },
            ),
            const SizedBox(height: 8),
            // Option 2: Device Gallery
            _SheetOptionTile(
              icon: Icons.photo_library,
              title: 'PICK FROM DEVICE GALLERY',
              subtitle: 'CHOOSE PHOTO EVIDENCE FROM PHONE',
              color: AppColors.deepBlue,
              onTap: () async {
                Navigator.pop(bottomSheetContext);
                final picker = ImagePicker();
                final picked = await picker.pickImage(
                  source: ImageSource.gallery,
                  maxWidth: 1600,
                  maxHeight: 1600,
                  imageQuality: 85,
                );
                if (picked != null) {
                  await ref
                      .read(spotNotifierProvider.notifier)
                      .attachImageToSpot(
                        imageFile: File(picked.path),
                        headline: '⚡ Verified Hero Sighting Evidence',
                      );
                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                }
              },
            ),
            const SizedBox(height: 8),
            // Option 3: Random Multiverse Intel
            _SheetOptionTile(
              icon: Icons.casino_outlined,
              title: 'ADD RANDOM MULTIVERSE INTEL',
              subtitle: 'PULL A RANDOM SPIDEY MULTIVERSE PHOTO',
              color: const Color(0xFF1B2A4A),
              onTap: () async {
                Navigator.pop(bottomSheetContext);
                final preset = SpideyRandomPhotos.getRandomPreset();
                await ref
                    .read(spotNotifierProvider.notifier)
                    .attachMultiversePhoto(
                      imageUrl: preset['url']!,
                      headline: preset['headline'],
                    );
                if (context.mounted) {
                  Navigator.pop(context);
                }
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasPhoto = spot.imageUrl != null && spot.imageUrl!.isNotEmpty;
    return GestureDetector(
      onTap: () => _showImageOptions(context, ref),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: hasPhoto ? const Color(0xFF0F1E36) : AppColors.spiderRed,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: hasPhoto ? AppColors.goldenYellow : Colors.white,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: (hasPhoto ? AppColors.goldenYellow : AppColors.spiderRed)
                  .withValues(alpha: 0.35),
              blurRadius: 6,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              hasPhoto ? Icons.edit_outlined : Icons.add_a_photo,
              color: Colors.white,
              size: 14,
            ),
            const SizedBox(width: 8),
            Text(
              hasPhoto
                  ? 'UPDATE / ADD MULTIVERSE PHOTO (3H)'
                  : 'ATTACH PHOTO EVIDENCE TO SPOT (3H)',
              style: GoogleFonts.pressStart2p(
                fontSize: 6,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetOptionTile extends StatelessWidget {
  const _SheetOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Colors.white24, width: 1),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.pressStart2p(
                      fontSize: 6.5,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: GoogleFonts.pressStart2p(
                      fontSize: 5,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white54, size: 12),
          ],
        ),
      ),
    );
  }
}

class _ExpiryBar extends StatelessWidget {
  const _ExpiryBar({required this.createdAt, required this.expiresAt});
  final DateTime createdAt;
  final DateTime expiresAt;

  @override
  Widget build(BuildContext context) {
    final total = expiresAt.difference(createdAt).inSeconds;
    final elapsed = DateTime.now().difference(createdAt).inSeconds;
    final progress = (total > 0 ? (elapsed / total) : 1.0).clamp(0.0, 1.0);
    final remaining = expiresAt.difference(DateTime.now());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'VANISHES IN (3H LIFETIME)',
              style: GoogleFonts.pressStart2p(
                fontSize: 6,
                color: AppColors.textLightBlue,
              ),
            ),
            Text(
              remaining.isNegative
                  ? 'EXPIRED'
                  : '${remaining.inHours}H ${remaining.inMinutes % 60}M',
              style: GoogleFonts.pressStart2p(
                fontSize: 6,
                color: remaining.inHours < 1
                    ? AppColors.spiderRed
                    : AppColors.goldenYellow,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: 1 - progress,
            backgroundColor: AppColors.mapBlue,
            color: progress > 0.75
                ? AppColors.spiderRed
                : AppColors.goldenYellow,
            minHeight: 6,
          ),
        ),
      ],
    );
  }
}
