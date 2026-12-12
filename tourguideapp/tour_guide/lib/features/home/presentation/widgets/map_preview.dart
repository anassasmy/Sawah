import 'package:flutter/material.dart';

import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../countries/data/country.dart';
import '../../../map/presentation/map_screen.dart';
import '../../../map/presentation/places_map.dart';
import '../../../places/data/place.dart';

/// Small map on Home with the picked places. Tap it to open the full map.
class MapPreview extends StatelessWidget {
  const MapPreview({super.key, required this.country, required this.places, this.height = 200});

  final Country country;
  final List<Place> places;
  final double height;

  void _openMap(BuildContext context) {
    Navigator.pushNamed(
      context,
      AppRoutes.map,
      arguments: MapScreenArgs(country: country, places: places),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            // A new key per country/places list so the camera moves when they change.
            Positioned.fill(
              child: PlacesMap(
                key: ValueKey('${country.id}-${places.length}'),
                country: country,
                places: places,
                interactive: false,
              ),
            ),
            // Catches taps on the whole card (the preview map itself doesn't move).
            Positioned.fill(
              child: Material(
                color: Colors.transparent,
                child: InkWell(onTap: () => _openMap(context)),
              ),
            ),
            Positioned(
              left: 12,
              top: 12,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(240),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${country.flag}  ${country.name}',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.primary),
                  ),
                ),
              ),
            ),
            Positioned(
              right: 12,
              bottom: 22,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.open_in_full_rounded, size: 14, color: AppColors.accent),
                      SizedBox(width: 6),
                      Text(
                        'Open map',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
