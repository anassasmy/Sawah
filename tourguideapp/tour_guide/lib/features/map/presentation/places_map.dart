import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../../../core/theme/app_colors.dart';
import '../../countries/data/country.dart';
import '../../places/data/place.dart';

/// A real map (OpenStreetMap: free, no API key, no account) with a pin for each place.
/// The Google Maps app opens from the map screen's buttons (just links, also free).
///
/// - [interactive] false: a still preview, used inside scrolling screens.
/// - [focus]: zooms in on this place instead of showing all the places.
/// - [selectedId]: that pin turns gold and the map moves to it.
class PlacesMap extends StatefulWidget {
  const PlacesMap({
    super.key,
    required this.country,
    required this.places,
    this.focus,
    this.selectedId,
    this.onPlaceTap,
    this.interactive = true,
  });

  final Country country;
  final List<Place> places;
  final Place? focus;
  final String? selectedId;
  final ValueChanged<Place>? onPlaceTap;
  final bool interactive;

  static LatLng pointOf(Place place) => LatLng(place.latitude, place.longitude);

  @override
  State<PlacesMap> createState() => _PlacesMapState();
}

class _PlacesMapState extends State<PlacesMap> {
  final MapController _controller = MapController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant PlacesMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final id = widget.selectedId;
    if (id == null || id == oldWidget.selectedId) return;
    final place = widget.places.where((p) => p.id == id).firstOrNull;
    if (place == null) return;
    final zoom = _controller.camera.zoom;
    _controller.move(PlacesMap.pointOf(place), zoom < 9 ? 9 : zoom);
  }

  /// Where the camera starts: the focused place, all the places, or the whole country.
  MapOptions _options() {
    final flags = widget.interactive ? InteractiveFlag.all & ~InteractiveFlag.rotate : InteractiveFlag.none;
    final interaction = InteractionOptions(flags: flags);
    final focus = widget.focus;

    if (focus != null) {
      return MapOptions(initialCenter: PlacesMap.pointOf(focus), initialZoom: 12, interactionOptions: interaction);
    }
    if (widget.places.length >= 2) {
      return MapOptions(
        initialCameraFit: CameraFit.coordinates(
          coordinates: widget.places.map(PlacesMap.pointOf).toList(),
          padding: const EdgeInsets.fromLTRB(40, 60, 40, 40),
          maxZoom: 11,
        ),
        interactionOptions: interaction,
      );
    }
    final c = widget.country;
    return MapOptions(
      initialCameraFit: CameraFit.bounds(
        bounds: LatLngBounds(LatLng(c.minLat, c.minLng), LatLng(c.maxLat, c.maxLng)),
        padding: const EdgeInsets.all(24),
      ),
      interactionOptions: interaction,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: _controller,
      options: _options(),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          // OpenStreetMap asks apps to identify themselves. com.example cannot
          // be published to Play, so this matches the id you create the app with.
          userAgentPackageName: 'com.nour.tour_guide',
        ),
        MarkerLayer(
          markers: [
            for (final place in widget.places)
              Marker(
                point: PlacesMap.pointOf(place),
                width: 40,
                height: 46,
                // The tip of the pin sits on the place.
                alignment: Alignment.topCenter,
                child: GestureDetector(
                  onTap: widget.onPlaceTap == null ? null : () => widget.onPlaceTap!(place),
                  child: MapPin(selected: place.id == widget.selectedId || place.id == widget.focus?.id),
                ),
              ),
          ],
        ),
        // OpenStreetMap asks every app to show this credit.
        const SimpleAttributionWidget(source: Text('OpenStreetMap contributors')),
      ],
    );
  }
}

/// Round pin in the app colors. Gold when selected.
class MapPin extends StatelessWidget {
  const MapPin({super.key, this.selected = false});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final fill = selected ? AppColors.accent : AppColors.primary;
    final iconColor = selected ? AppColors.primary : AppColors.accent;

    return AnimatedScale(
      scale: selected ? 1.15 : 1,
      duration: const Duration(milliseconds: 200),
      alignment: Alignment.bottomCenter,
      child: Column(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: fill,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 6, offset: Offset(0, 2))],
            ),
            child: Icon(Icons.place_rounded, size: 18, color: iconColor),
          ),
          // Small triangle under the circle.
          CustomPaint(size: const Size(10, 8), painter: _PinTipPainter(fill)),
        ],
      ),
    );
  }
}

class _PinTipPainter extends CustomPainter {
  _PinTipPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _PinTipPainter oldDelegate) => oldDelegate.color != color;
}
