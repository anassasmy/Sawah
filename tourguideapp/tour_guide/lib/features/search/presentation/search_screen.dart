import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/photo_background.dart';
import '../../countries/data/country.dart';
import '../../countries/logic/country_cubit.dart';
import '../../interests/data/interests_repository.dart';
import '../../places/data/place.dart';
import '../../places/data/places_repository.dart';
import '../logic/search_cubit.dart';

/// Search screen: type a name or city, filter by interest or free entry.
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final country = context.read<CountryCubit>().state ?? kFeaturedCountries.first;

    return BlocProvider(
      create: (context) => SearchCubit(context.read<PlacesRepository>())..load(country.id),
      child: _SearchView(country: country),
    );
  }
}

class _SearchView extends StatelessWidget {
  const _SearchView({required this.country});

  final Country country;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cubit = context.read<SearchCubit>();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: cubit.setQuery,
          decoration: InputDecoration(
            hintText: 'Search places in ${country.name}',
            prefixIcon: const Icon(Icons.search_rounded),
            isDense: true,
          ),
        ),
        actions: const [SizedBox(width: 16)],
      ),
      body: BlocBuilder<SearchCubit, SearchState>(
        builder: (context, state) {
          final results = state.results;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Filters: free entry + one chip per interest.
              SizedBox(
                height: 52,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  children: [
                    FilterChip(
                      label: const Text('Free entry'),
                      selected: state.freeOnly,
                      onSelected: (_) => cubit.toggleFreeOnly(),
                    ),
                    for (final interest in kInterests) ...[
                      const SizedBox(width: 8),
                      FilterChip(
                        label: Text('${interest.emoji} ${interest.label.split(' & ').first}'),
                        selected: state.interests.contains(interest.id),
                        onSelected: (_) => cubit.toggleInterest(interest.id),
                      ),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 12, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        state.loading
                            ? 'Loading places...'
                            : '${results.length} ${results.length == 1 ? 'place' : 'places'}',
                        style: theme.textTheme.bodySmall?.copyWith(fontSize: 13),
                      ),
                    ),
                    if (state.hasFilters)
                      TextButton(onPressed: cubit.clearFilters, child: const Text('Clear filters')),
                  ],
                ),
              ),
              Expanded(
                child: state.loading
                    ? const Center(child: CircularProgressIndicator())
                    : state.error != null
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.cloud_off_rounded, size: 44, color: AppColors.error),
                                  const SizedBox(height: 12),
                                  Text('Could not load places', style: theme.textTheme.titleLarge),
                                  const SizedBox(height: 4),
                                  Text(
                                    state.error!,
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 8),
                                  TextButton(
                                    onPressed: () => cubit.load(country.id),
                                    child: const Text('Try again'),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : results.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.travel_explore_rounded,
                                    size: 48,
                                    color: isDark ? AppColors.accent : AppColors.primary,
                                  ),
                                  const SizedBox(height: 12),
                                  Text('No places found', style: theme.textTheme.titleLarge),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Try another word or remove a filter.',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                            itemCount: results.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (context, i) => _ResultTile(place: results[i], currency: country.currency),
                          ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({required this.place, required this.currency});

  final Place place;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.pushNamed(context, AppRoutes.placeDetails, arguments: place),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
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
                    Text(
                      '${place.city} · ${Formatters.ticket(place.ticketPrice, currency)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: theme.textTheme.bodySmall?.color),
            ],
          ),
        ),
      ),
    );
  }
}
