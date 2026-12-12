import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/directions.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/photo_background.dart';
import '../../countries/data/country.dart';
import '../../feedback/presentation/reviews_section.dart';
import '../../interests/data/interests_repository.dart';
import '../../map/presentation/map_screen.dart';
import '../../map/presentation/places_map.dart';
import '../../wiki/presentation/wiki_section.dart';
import '../../favourites/logic/favourites_cubit.dart';
import '../../plan/logic/plan_cubit.dart';
import '../../plan/presentation/add_to_plan_sheet.dart';
import '../data/place.dart';

/// Screen 5: big photo, description, visit time and ticket, Wikipedia info,
/// location map, reviews, a heart to save it to Favourites,
/// "Take me there" and "Add to My Plan".
class PlaceDetailsScreen extends StatelessWidget {
  const PlaceDetailsScreen({super.key, required this.place});

  final Place place;

  Future<void> _toggleSaved(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await context.read<FavouritesCubit>().toggle(place);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(saved ? '${place.name} added to Favourites' : '${place.name} removed from Favourites'),
      ));
  }

  /// Opens Google Maps with directions to the place.
  Future<void> _takeMeThere(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final opened = await openDirections(place);
    if (!opened) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Could not open Google Maps.')));
    }
  }

  /// Opens the full map inside the app, zoomed on this place.
  void _openMap(BuildContext context) {
    Navigator.pushNamed(
      context,
      AppRoutes.map,
      arguments: MapScreenArgs(country: countryById(place.countryId), places: [place], focus: place),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;
    final headerHeight = (MediaQuery.sizeOf(context).height * 0.45).clamp(300.0, 420.0);
    final interests = kInterests.where((i) => place.interests.contains(i.id)).toList();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: headerHeight,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    PhotoBackground(image: place.image, darken: const [0.35, 0.05, 0.7]),
                    SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 24, 56),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _CircleButton(
                              icon: Icons.arrow_back_rounded,
                              onTap: () => Navigator.pop(context),
                            ),
                            const Spacer(),
                            Row(
                              children: [
                                Icon(Icons.place_outlined, size: 15, color: AppColors.accent.withAlpha(240)),
                                const SizedBox(width: 4),
                                Text(
                                  place.city.toUpperCase(),
                                  style: TextStyle(
                                    color: AppColors.accent.withAlpha(240),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Text(
                                    place.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 28,
                                      fontWeight: FontWeight.w700,
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                BlocBuilder<FavouritesCubit, List<Place>>(
                                  builder: (context, saved) {
                                    final isSaved = saved.any((p) => p.id == place.id);
                                    return _CircleButton(
                                      icon: isSaved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                      iconColor: isSaved ? AppColors.accent : Colors.white,
                                      tooltip: isSaved ? 'Remove from Favourites' : 'Add to Favourites',
                                      onTap: () => _toggleSaved(context),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -28),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final interest in interests)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.darkSurface : AppColors.chip,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${interest.emoji}  ${interest.label}',
                                style: textTheme.labelLarge?.copyWith(fontSize: 12),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text('About', style: textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Text(place.description, style: textTheme.bodyLarge),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 16,
                        runSpacing: 6,
                        children: [
                          _InfoChip(
                            icon: Icons.schedule_rounded,
                            text: 'About ${Formatters.hours(place.visitHours)}',
                          ),
                          _InfoChip(
                            icon: Icons.confirmation_number_outlined,
                            text: Formatters.ticket(place.ticketPrice, countryById(place.countryId).currency),
                          ),
                        ],
                      ),
                      if ((place.ticketPrice ?? 0) > 0) ...[
                        const SizedBox(height: 6),
                        Text(
                          kEstimatedPriceNote,
                          style: textTheme.bodySmall?.copyWith(fontSize: 11, fontStyle: FontStyle.italic),
                        ),
                      ],
                      WikiSection(placeName: place.name),
                      const SizedBox(height: 28),
                      Text('Location', style: textTheme.titleLarge),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: SizedBox(
                          height: 170,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: PlacesMap(
                                  country: countryById(place.countryId),
                                  places: [place],
                                  focus: place,
                                  interactive: false,
                                ),
                              ),
                              Positioned.fill(
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(onTap: () => _openMap(context)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      ReviewsSection(placeId: place.id),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            child: BlocBuilder<PlanCubit, PlanState>(
              builder: (context, plan) {
                final day = plan.countryId == place.countryId ? plan.itemOf(place.id)?.day : null;
                return Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _takeMeThere(context),
                        icon: const Icon(Icons.directions_outlined, size: 18),
                        label: const Text('Take me there'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => showAddToPlanSheet(context, place),
                        icon: Icon(day == null ? Icons.event_note_rounded : Icons.event_available_rounded, size: 18),
                        label: Text(day == null ? 'Add to My Plan' : 'In plan · Day $day'),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onTap, this.iconColor = Colors.white, this.tooltip});

  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: Colors.white.withAlpha(60),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(icon, key: ValueKey(icon), color: iconColor, size: 20),
          ),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 13);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: style?.color),
        const SizedBox(width: 5),
        Text(text, style: style),
      ],
    );
  }
}
