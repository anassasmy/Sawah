import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../data/hotel.dart';

/// Colored square with a bed icon and the hotel's stars.
/// Replace with the hotel photo once the API sends one.
class HotelBadge extends StatelessWidget {
  const HotelBadge({super.key, required this.hotel, this.size = 84});

  final Hotel hotel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = Color(hotel.color);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [color, Color.lerp(color, Colors.black, 0.35)!],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.king_bed_outlined, color: Colors.white, size: size * 0.38),
          SizedBox(height: size * 0.06),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < hotel.stars; i++)
                Icon(Icons.star_rounded, color: AppColors.accent, size: size * 0.13),
            ],
          ),
        ],
      ),
    );
  }
}

/// Small "★ 4.6" label.
class RatingPill extends StatelessWidget {
  const RatingPill({super.key, required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.accent.withAlpha(isDark ? 50 : 60),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star_rounded, size: 13, color: isDark ? AppColors.accent : const Color(0xFF8A5F24)),
          const SizedBox(width: 2),
          Text(
            rating.toStringAsFixed(1),
            style: theme.textTheme.labelLarge?.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}
