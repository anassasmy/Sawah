import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../countries/data/country.dart';
import '../../countries/logic/country_cubit.dart';
import '../../plan/logic/plan_cubit.dart';
import '../data/hotel.dart';
import '../logic/hotels_cubit.dart';
import 'hotel_widgets.dart';

/// Hotels tab: hotels in the selected country, with price per night.
class HotelsTab extends StatefulWidget {
  const HotelsTab({super.key});

  @override
  State<HotelsTab> createState() => _HotelsTabState();
}

class _HotelsTabState extends State<HotelsTab> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final country = context.read<CountryCubit>().state;
    if (country != null) context.read<HotelsCubit>().load(country.id);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final country = context.watch<CountryCubit>().state ?? kFeaturedCountries.first;

    // Reload the hotels whenever the user switches country.
    return BlocListener<CountryCubit, Country?>(
      listener: (_, __) => _load(),
      child: SafeArea(
        child: BlocBuilder<HotelsCubit, HotelsState>(
          builder: (context, state) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              children: [
                Text('Hotels', style: textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  'Places to stay in ${country.flag} ${country.name}. Prices are per night.',
                  style: textTheme.bodySmall?.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 20),
                ...switch (state) {
                  HotelsLoading() => [
                      for (var i = 0; i < 3; i++)
                        Container(
                          height: 108,
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).dividerColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                    ],
                  HotelsError(:final message) => [
                      Text(message, style: textTheme.bodySmall),
                      TextButton(onPressed: _load, child: const Text('Try again')),
                    ],
                  HotelsLoaded(:final hotels) => [
                      if (hotels.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 32),
                          child: Text(
                            'No hotels here yet. We are adding more countries soon.',
                            textAlign: TextAlign.center,
                            style: textTheme.bodySmall,
                          ),
                        ),
                      for (final hotel in hotels)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _HotelCard(hotel: hotel),
                        ),
                    ],
                },
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HotelCard extends StatelessWidget {
  const _HotelCard({required this.hotel});

  final Hotel hotel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final highlight = isDark ? AppColors.accent : AppColors.primary;
    final currency = countryById(hotel.countryId).currency;
    final inPlan = context.select<PlanCubit, bool>((c) => c.state.hotel?.id == hotel.id);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.pushNamed(context, AppRoutes.hotelDetails, arguments: hotel),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              HotelBadge(hotel: hotel),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(hotel.name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(Icons.place_outlined, size: 14, color: theme.textTheme.bodySmall?.color),
                        const SizedBox(width: 3),
                        Text(hotel.city, style: theme.textTheme.bodySmall),
                        const SizedBox(width: 10),
                        RatingPill(rating: hotel.rating),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          Formatters.money(hotel.pricePerNight, currency),
                          style: theme.textTheme.titleMedium?.copyWith(color: highlight, fontSize: 15),
                        ),
                        Text(' / night', style: theme.textTheme.bodySmall?.copyWith(fontSize: 12)),
                        const Spacer(),
                        if (inPlan)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle_rounded, size: 15, color: highlight),
                              const SizedBox(width: 3),
                              Text(
                                'In my plan',
                                style: theme.textTheme.labelLarge?.copyWith(fontSize: 11, color: highlight),
                              ),
                            ],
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
