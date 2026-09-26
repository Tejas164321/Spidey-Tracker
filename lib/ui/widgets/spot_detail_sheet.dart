import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/spot_model.dart';

/// Bottom sheet shown when user taps a spot marker on the map.
class SpotDetailSheet extends StatelessWidget {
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
      builder: (_) => SpotDetailSheet(
        spot: spot,
        isMySpot: isMySpot,
        onDelete: onDelete,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
            color: AppColors.neonBlue.withOpacity(0.4),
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
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isMySpot
                            ? AppColors.goldenYellow
                            : AppColors.markerSpider,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.neonBlue,
                          width: 2,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        isMySpot ? '⭐' : '🕷️',
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            spot.nickname,
                            style: GoogleFonts.pressStart2p(
                              fontSize: 10,
                              color: AppColors.textWhite,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${isMySpot ? "YOUR SPOT" : "SPIDEY FAN"} • ${_timeAgo(spot.createdAt)}',
                            style: GoogleFonts.pressStart2p(
                              fontSize: 7,
                              color: AppColors.textLightBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isMySpot && onDelete != null)
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: AppColors.spiderRed),
                        onPressed: () {
                          Navigator.pop(context);
                          onDelete!();
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                // Expiry bar
                _ExpiryBar(createdAt: spot.createdAt, expiresAt: spot.expiresAt),
                const SizedBox(height: 12),
                // Photo
                if (spot.imageUrl != null && spot.imageUrl!.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: CachedNetworkImage(
                      imageUrl: spot.imageUrl!,
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                        height: 180,
                        color: AppColors.mapBlue,
                        alignment: Alignment.center,
                        child: const CircularProgressIndicator(
                          color: AppColors.neonBlue,
                        ),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        height: 60,
                        color: AppColors.mapBlue,
                        alignment: Alignment.center,
                        child: const Icon(Icons.broken_image,
                            color: AppColors.neonBlue),
                      ),
                    ),
                  ),
                // City
                if (spot.city.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on,
                          color: AppColors.neonBlue, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        spot.city,
                        style: GoogleFonts.pressStart2p(
                          fontSize: 8,
                          color: AppColors.textLightBlue,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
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

class _ExpiryBar extends StatelessWidget {
  const _ExpiryBar({required this.createdAt, required this.expiresAt});
  final DateTime createdAt;
  final DateTime expiresAt;

  @override
  Widget build(BuildContext context) {
    final total = expiresAt.difference(createdAt).inSeconds;
    final elapsed = DateTime.now().difference(createdAt).inSeconds;
    final progress = (elapsed / total).clamp(0.0, 1.0);
    final remaining = expiresAt.difference(DateTime.now());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'VANISHES IN',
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
