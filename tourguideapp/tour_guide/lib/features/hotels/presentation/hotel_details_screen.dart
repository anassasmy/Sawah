import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../countries/data/country.dart';
import '../../plan/logic/plan_cubit.dart';
import '../data/hotel.dart';
import 'hotel_widgets.dart';

/// A hotel's page: description, amenities, price, and "Stay here" for the visit plan.
class HotelDetailsScreen extends StatelessWidget {
  const HotelDetailsScreen({super.key, required this.hotel});

  final Hotel hotel;

  void _toggleStay(BuildContext context, bool isChosen) {
    final plan = context.read<PlanCubit>();
    if (isChosen) {
      plan.removeHotel();
    } else {
      plan.setHotel(hotel);
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(isChosen ? '${hotel.name} removed from your plan' : '${hotel.name} added to your plan'),
      ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final highlight = isDark ? AppColors.accent : AppColors.primary;
    final currency = countryById(hotel.countryId).currency;

    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        children: [
          Row(
            children: [
              HotelBadge(hotel: hotel, size: 96),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(hotel.name, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.place_outlined, size: 15, color: theme.textTheme.bodySmall?.color),
                        const SizedBox(width: 3),
                        Text(
                          '${hotel.city}, ${countryById(hotel.countryId).name}',
                          style: theme.textTheme.bodySmall?.copyWith(fontSize: 13),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    RatingPill(rating: hotel.rating),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Text('About', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(hotel.description, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 24),
          Text('Amenities', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final amenity in hotel.amenities)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : AppColors.chip,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(amenity, style: theme.textTheme.labelLarge?.copyWith(fontSize: 12)),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: theme.dividerColor),
            ),
            child: Row(
              children: [
                Icon(Icons.nights_stay_outlined, color: highlight),
                const SizedBox(width: 12),
                Expanded(child: Text('Price per night', style: theme.textTheme.titleMedium)),
                Text(
                  Formatters.money(hotel.pricePerNight, currency),
                  style: theme.textTheme.titleMedium?.copyWith(color: highlight),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: BlocBuilder<PlanCubit, PlanState>(
            builder: (context, plan) {
              final isChosen = plan.hotel?.id == hotel.id;
              return isChosen
                  ? OutlinedButton.icon(
                      onPressed: () => _toggleStay(context, true),
                      icon: const Icon(Icons.check_circle_rounded, size: 18),
                      label: const Text('In my plan · Remove'),
                    )
                  : ElevatedButton.icon(
                      onPressed: () => _toggleStay(context, false),
                      icon: const Icon(Icons.hotel_rounded, size: 18),
                      label: const Text('Stay here on my trip'),
                    );
            },
          ),
        ),
      ),
    );
  }
}
