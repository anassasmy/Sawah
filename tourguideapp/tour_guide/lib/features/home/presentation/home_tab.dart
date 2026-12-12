import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../countries/data/country.dart';
import '../../countries/logic/country_cubit.dart';
import '../../countries/presentation/country_picker_sheet.dart';
import '../../interests/data/interests_repository.dart';
import '../../interests/logic/interests_cubit.dart';
import '../../places/data/place.dart';
import '../../places/logic/places_cubit.dart';
import 'widgets/map_preview.dart';
import 'widgets/place_card.dart';

/// Screen 4 (Home tab): greeting, country switch, map, and places in that
/// country that match the user's interests.
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Returns a Future, so pull-to-refresh keeps its spinner until the places
  /// are actually loaded instead of closing at once.
  Future<void> _load() async {
    final country = context.read<CountryCubit>().state;
    if (country == null) return;
    await context.read<PlacesCubit>().load(
          countryId: country.id,
          interests: context.read<InterestsCubit>().state,
        );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final name = Formatters.firstNameFromEmail(context.read<AuthCubit>().currentUser?.email);
    final interests = context.watch<InterestsCubit>().state;
    final country = context.watch<CountryCubit>().state ?? kFeaturedCountries.first;
    final interestNames = kInterests
        .where((i) => interests.contains(i.id))
        .map((i) => i.label.split(' & ').first)
        .join(' · ');

    // Reload the places whenever the user switches country.
    return BlocListener<CountryCubit, Country?>(
      listener: (_, __) => _load(),
      child: SafeArea(
        child: BlocBuilder<PlacesCubit, PlacesState>(
          builder: (context, state) {
            final places = state is PlacesLoaded ? state.places : const <Place>[];

            return RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Hello, $name',
                          style: textTheme.bodySmall?.copyWith(fontSize: 14),
                        ),
                      ),
                      _CountryPill(country: country),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        tooltip: 'Settings',
                        onPressed: () => Navigator.pushNamed(context, AppRoutes.settingsScreen),
                        icon: const Icon(Icons.settings_outlined, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Where to next?', style: textTheme.headlineMedium),
                  const SizedBox(height: 16),
                  const _SearchBar(),
                  const SizedBox(height: 24),
                  Text('Picked for you in ${country.name}', style: textTheme.titleLarge),
                  if (interestNames.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Based on $interestNames',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: 14),
                  SizedBox(height: 270, child: _buildPlaces(state)),
                  const SizedBox(height: 24),
                  MapPreview(country: country, places: places),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPlaces(PlacesState state) {
    switch (state) {
      case PlacesLoading():
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: 3,
          separatorBuilder: (_, __) => const SizedBox(width: 14),
          itemBuilder: (_, __) => Container(
            width: 210,
            decoration: BoxDecoration(
              color: Theme.of(context).dividerColor,
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        );
      case PlacesError(:final message):
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
              TextButton(onPressed: _load, child: const Text('Try again')),
            ],
          ),
        );
      case PlacesLoaded(:final places):
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          itemCount: places.length,
          separatorBuilder: (_, __) => const SizedBox(width: 14),
          itemBuilder: (context, i) => PlaceCard(
            place: places[i],
            onTap: () => Navigator.pushNamed(
              context,
              AppRoutes.placeDetails,
              arguments: places[i],
            ),
          ),
        );
    }
  }
}

/// "🇪🇬 Egypt ▾" button that opens the country picker.
class _CountryPill extends StatelessWidget {
  const _CountryPill({required this.country});

  final Country country;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: theme.colorScheme.surface,
      shape: StadiumBorder(side: BorderSide(color: theme.dividerColor)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => showCountryPicker(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 7, 8, 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(country.flag, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
              Text(country.name, style: theme.textTheme.labelLarge?.copyWith(fontSize: 13)),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20,
                color: isDark ? AppColors.accent : AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Looks like a search field; opens the Search screen.
class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: theme.colorScheme.surface,
      shape: StadiumBorder(side: BorderSide(color: theme.dividerColor)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => Navigator.pushNamed(context, AppRoutes.search),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(
            children: [
              Icon(Icons.search_rounded, color: theme.textTheme.bodySmall?.color),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Search places, cities...',
                  style: theme.textTheme.bodySmall?.copyWith(fontSize: 14),
                ),
              ),
              Icon(Icons.tune_rounded, size: 20, color: isDark ? AppColors.accent : AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
