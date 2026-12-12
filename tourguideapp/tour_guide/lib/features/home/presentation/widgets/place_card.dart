import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/photo_background.dart';
import '../../../interests/data/interests_repository.dart';
import '../../../places/data/place.dart';

/// Tall photo card used in the "Picked for you" row on Home.
class PlaceCard extends StatelessWidget {
  const PlaceCard({super.key, required this.place, required this.onTap});

  final Place place;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final interest = kInterests.firstWhere(
      (i) => place.interests.contains(i.id),
      orElse: () => kInterests.first,
    );

    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: SizedBox(
          width: 210,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PhotoBackground(image: place.image, darken: const [0.1, 0.05, 0.75]),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(70),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${interest.emoji}  ${interest.label.split(' & ').first}',
                        style: const TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      place.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.place_outlined, size: 14, color: Colors.white.withAlpha(200)),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            place.city,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Colors.white.withAlpha(200), fontSize: 12),
                          ),
                        ),
                        Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            color: AppColors.accent,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 17,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
