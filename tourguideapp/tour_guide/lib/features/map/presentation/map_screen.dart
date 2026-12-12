import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/directions.dart';
import '../../../core/widgets/photo_background.dart';
import '../../countries/data/country.dart';
import '../../places/data/place.dart';
import 'places_map.dart';

/// What the full map needs: the country, its places, and an optional place to open on.
class MapScreenArgs {
  const MapScreenArgs({required this.country, required this.places, this.focus});

  final Country country;
  final List<Place> places;
  final Place? focus;
}

/// Full-screen map. Tap a pin to see the place, then open it or get directions.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key, required this.args});

  final MapScreenArgs args;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  Place? _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.args.focus;
  }

  /// Selecting a place also moves the map to it (see PlacesMap.selectedId).
  void _select(Place place) => setState(() => _selected = place);

  Future<void> _directions(Place place) async {
    final opened = await openDirections(place);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Google Maps.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = widget.args;
    final places = args.focus == null || args.places.any((p) => p.id == args.focus!.id)
        ? args.places
        : [...args.places, args.focus!];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        // SizedBox.expand: the Stack takes the whole screen, not just the top bar's height.
        body: SizedBox.expand(
          child: Stack(
          children: [
            Positioned.fill(
              child: PlacesMap(
                country: args.country,
                places: places,
                focus: args.focus,
                selectedId: _selected?.id,
                onPlaceTap: _select,
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    _RoundButton(icon: Icons.arrow_back_rounded, onTap: () => Navigator.pop(context)),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 8)],
                      ),
                      child: Text(
                        '${args.country.flag}  ${args.country.name} · ${places.length} places',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const Spacer(),
                    // Opens the Google Maps app searching attractions in this country.
                    Material(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                      elevation: 3,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => exploreOnGoogleMaps(args.country.name),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.map_outlined, size: 16, color: AppColors.accent),
                              SizedBox(width: 6),
                              Text(
                                'Google Maps',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_selected != null)
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: SafeArea(
                  top: false,
                  child: _SelectedPlaceCard(
                    place: _selected!,
                    onClose: () => setState(() => _selected = null),
                    onDirections: () => _directions(_selected!),
                  ),
                ),
              ),
          ],
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
      ),
    );
  }
}

/// Card at the bottom for the tapped pin.
class _SelectedPlaceCard extends StatelessWidget {
  const _SelectedPlaceCard({required this.place, required this.onClose, required this.onDirections});

  final Place place;
  final VoidCallback onClose;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      elevation: 6,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 64,
                    height: 64,
                    child: PhotoBackground(image: place.image, darken: const [0, 0, 0.1]),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(place.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 3),
                      Text(place.city, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  icon: const Icon(Icons.close_rounded, size: 20),
                  onPressed: onClose,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onDirections,
                    icon: const Icon(Icons.directions_outlined, size: 18),
                    label: const Text('Directions'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.placeDetails, arguments: place),
                    child: const Text('View place'),
                  ),
                ),
                const SizedBox(width: 6),
                IconButton.outlined(
                  tooltip: 'Open in Google Maps',
                  onPressed: () => openInGoogleMaps(place),
                  icon: const Icon(Icons.map_outlined, size: 20),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
