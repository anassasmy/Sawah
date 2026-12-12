import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/photo_background.dart';
import '../../countries/data/country.dart';
import '../../countries/logic/country_cubit.dart';
import '../../favourites/logic/favourites_cubit.dart';
import '../../interests/logic/interests_cubit.dart';
import '../../places/data/place.dart';
import '../../places/logic/places_cubit.dart';
import '../logic/plan_cubit.dart';
import 'add_to_plan_sheet.dart';

/// Plan tab: the user builds a day-by-day visit plan. Every suggestion shows
/// how much time and money it adds before the user adds it.
class PlanTab extends StatefulWidget {
  const PlanTab({super.key, required this.onOpenHotels});

  /// Switches to the Hotels tab to choose where to stay.
  final VoidCallback onOpenHotels;

  @override
  State<PlanTab> createState() => _PlanTabState();
}

class _PlanTabState extends State<PlanTab> {
  @override
  void initState() {
    super.initState();
    _loadPlan();
  }

  /// Opens the saved plan for the current country. The places themselves come
  /// from [PlacesCubit], which Home already loaded, so switching to this tab
  /// does not read the same country from Firestore a second time.
  void _loadPlan() {
    final country = context.read<CountryCubit>().state;
    if (country == null) return;
    context.read<PlanCubit>().load(country.id);
  }

  void _retryPlaces() {
    final country = context.read<CountryCubit>().state;
    if (country == null) return;
    context.read<PlacesCubit>().load(
          countryId: country.id,
          interests: context.read<InterestsCubit>().state,
        );
  }

  /// Places not in the plan yet: favourites first, then the user's interests.
  List<Place> _suggestions(
    List<Place> places,
    PlanState plan,
    Set<String> favourites,
    Set<String> interests,
  ) {
    int score(Place p) {
      if (favourites.contains(p.id)) return 0;
      if (p.interests.any(interests.contains)) return 1;
      return 2;
    }

    return places.where((p) => !plan.contains(p.id)).toList()
      ..sort((a, b) => score(a).compareTo(score(b)));
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final country = context.watch<CountryCubit>().state ?? kFeaturedCountries.first;
    final favourites = context.watch<FavouritesCubit>().state.map((p) => p.id).toSet();
    final interests = context.watch<InterestsCubit>().state;
    final placesState = context.watch<PlacesCubit>().state;
    final places = placesState is PlacesLoaded ? placesState.all : const <Place>[];

    // Another country means another trip: open that country's plan.
    return BlocListener<CountryCubit, Country?>(
      listener: (_, __) => _loadPlan(),
      child: SafeArea(
        child: BlocBuilder<PlanCubit, PlanState>(
          builder: (context, plan) {
            final suggestions = _suggestions(places, plan, favourites, interests);

            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              children: [
                Row(
                  children: [
                    Expanded(child: Text('Plan your visit', style: textTheme.headlineMedium)),
                    if (plan.items.isNotEmpty || plan.hotel != null)
                      TextButton(
                        onPressed: () => context.read<PlanCubit>().clear(),
                        child: const Text('Clear'),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Build your days in ${country.flag} ${country.name}. '
                  'Each day fits up to ${Formatters.hours(PlanState.hoursPerDay)} of visits.',
                  style: textTheme.bodySmall?.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 20),
                _SummaryCard(plan: plan, currency: country.currency),
                const SizedBox(height: 12),
                _HotelRow(plan: plan, currency: country.currency, onOpenHotels: widget.onOpenHotels),
                const SizedBox(height: 24),
                for (var day = 1; day <= plan.days; day++) ...[
                  _DaySection(day: day, plan: plan, currency: country.currency),
                  const SizedBox(height: 18),
                ],
                const SizedBox(height: 6),
                Text('Suggestions', style: textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  'Your favourites first, then places that match your interests.',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                // Same loading and error states as Home, instead of a spinner
                // that never stops when the country cannot be loaded.
                if (placesState is PlacesLoading)
                  const Center(
                    child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()),
                  )
                else if (placesState is PlacesError)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(placesState.message, style: textTheme.bodySmall),
                      TextButton(onPressed: _retryPlaces, child: const Text('Try again')),
                    ],
                  )
                else if (suggestions.isEmpty)
                  Text('Every place is in your plan.', style: textTheme.bodySmall)
                else
                  for (final place in suggestions)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _SuggestionCard(
                        place: place,
                        plan: plan,
                        currency: country.currency,
                        isFavourite: favourites.contains(place.id),
                      ),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Opens the date picker for the first day of the trip.
Future<void> _pickStartDate(BuildContext context, PlanState plan) async {
  final now = DateTime.now();
  final picked = await showDatePicker(
    context: context,
    initialDate: plan.startDate ?? now,
    firstDate: DateTime(now.year - 1),
    lastDate: DateTime(now.year + 5),
    helpText: 'First day of the trip',
  );
  if (picked != null && context.mounted) {
    context.read<PlanCubit>().setStartDate(picked);
  }
}

/// Dark card at the top: trip length, start date, total time and total cost.
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.plan, required this.currency});

  final PlanState plan;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PlanCubit>();
    const muted = Color(0xB3FFFFFF);
    final startDate = plan.startDate;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Trip length', style: TextStyle(color: muted, fontSize: 13)),
              ),
              _StepButton(
                icon: Icons.remove_rounded,
                onTap: plan.days > 1 ? () => cubit.setDays(plan.days - 1) : null,
              ),
              SizedBox(
                width: 72,
                child: Text(
                  plan.days == 1 ? '1 day' : '${plan.days} days',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              _StepButton(
                icon: Icons.add_rounded,
                onTap: plan.days < PlanState.maxDays ? () => cubit.setDays(plan.days + 1) : null,
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: Color(0x33FFFFFF), height: 1),
          ),
          Row(
            children: [
              const Expanded(
                child: Text('Start date', style: TextStyle(color: muted, fontSize: 13)),
              ),
              TextButton(
                onPressed: () => _pickStartDate(context, plan),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.accent,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  startDate == null ? 'Set a date' : Formatters.fullDate(startDate),
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
              if (startDate != null)
                IconButton(
                  tooltip: 'Clear the date',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.close_rounded, size: 16, color: muted),
                  onPressed: cubit.clearStartDate,
                ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: Color(0x33FFFFFF), height: 1),
          ),
          Row(
            children: [
              _Stat(label: 'Hotel', value: Formatters.money(plan.hotelCost, currency)),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Total cost per person',
            style: TextStyle(color: muted, fontSize: 12),
          ),
          const SizedBox(height: 2),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Text(
              Formatters.money(plan.totalCost, currency),
              key: ValueKey(plan.totalCost),
              style: const TextStyle(color: AppColors.accent, fontSize: 26, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 4),
          const Text(kEstimatedPriceNote, style: TextStyle(color: muted, fontSize: 11, height: 1.3)),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withAlpha(onTap == null ? 15 : 35),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 18, color: Colors.white.withAlpha(onTap == null ? 90 : 255)),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 12)),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// The hotel chosen for the trip, or a button to choose one.
class _HotelRow extends StatelessWidget {
  const _HotelRow({required this.plan, required this.currency, required this.onOpenHotels});

  final PlanState plan;
  final String currency;
  final VoidCallback onOpenHotels;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final highlight = isDark ? AppColors.accent : AppColors.primary;
    final hotel = plan.hotel;

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: hotel == null
            ? onOpenHotels
            : () => Navigator.pushNamed(context, AppRoutes.hotelDetails, arguments: hotel),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.accent.withAlpha(isDark ? 50 : 55),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.hotel_rounded, color: highlight, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: hotel == null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('No hotel yet', style: theme.textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text('Choose one to add the nights to the cost', style: theme.textTheme.bodySmall),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(hotel.name, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text(
                            plan.nights == 0
                                ? 'Day trip: no nights'
                                : '${plan.nights} ${plan.nights == 1 ? 'night' : 'nights'} × '
                                    '${Formatters.money(hotel.pricePerNight, currency)}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
              ),
              if (hotel == null)
                TextButton(onPressed: onOpenHotels, child: const Text('Choose'))
              else
                IconButton(
                  tooltip: 'Remove hotel',
                  icon: const Icon(Icons.close_rounded, size: 20),
                  onPressed: () => context.read<PlanCubit>().removeHotel(),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Day 1 · Sat 12 Dec" with its time bar, a menu to move the day, and the
/// places on that day.
class _DaySection extends StatelessWidget {
  const _DaySection({required this.day, required this.plan, required this.currency});

  final int day;
  final PlanState plan;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = plan.itemsForDay(day);
    final date = plan.dateOfDay(day);
    final cubit = context.read<PlanCubit>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Day $day', style: theme.textTheme.titleLarge),
            if (date != null) ...[
              const SizedBox(width: 8),
              Text(Formatters.dayDate(date), style: theme.textTheme.bodySmall),
            ],
            const Spacer(),
            if (plan.days > 1)
              PopupMenuButton<int>(
                tooltip: 'Move this day',
                icon: const Icon(Icons.more_vert_rounded, size: 20),
                onSelected: (other) => cubit.swapDays(day, other),
                itemBuilder: (_) => [
                  if (day > 1) PopupMenuItem(value: day - 1, child: Text('Move before Day ${day - 1}')),
                  if (day < plan.days)
                    PopupMenuItem(value: day + 1, child: Text('Move after Day ${day + 1}')),
                ],
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (items.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: theme.dividerColor),
            ),
            child: Text(
              'Free day. Add a place from the suggestions below.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          )
        else
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _PlannedPlaceTile(item: item, days: plan.days, currency: currency),
            ),
      ],
    );
  }
}

class _PlannedPlaceTile extends StatelessWidget {
  const _PlannedPlaceTile({required this.item, required this.days, required this.currency});

  final PlanItem item;
  final int days;
  final String currency;

  /// Asks for a short note on this visit. An empty answer clears it.
  Future<void> _editNote(BuildContext context) async {
    final controller = TextEditingController(text: item.note);
    final text = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Note for ${item.place.name}'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          maxLength: 200,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'Opening hours, who you are going with, a reminder...',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (text != null && context.mounted) {
      context.read<PlanCubit>().setNote(item.place.id, text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final place = item.place;
    final cubit = context.read<PlanCubit>();
    final hasNote = item.note.isNotEmpty;

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.pushNamed(context, AppRoutes.placeDetails, arguments: place),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 52,
                  height: 52,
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
                    _OpeningHours(place: place),
                    const SizedBox(height: 2),
                    Text(
                      Formatters.ticket(place.ticketPrice, currency),
                      style: theme.textTheme.bodySmall,
                    ),
                    if (hasNote) ...[
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.sticky_note_2_outlined, size: 13, color: theme.textTheme.bodySmall?.color),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              item.note,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Options',
                icon: const Icon(Icons.more_vert_rounded, size: 20),
                onSelected: (value) {
                  if (value == 'note') {
                    _editNote(context);
                  } else if (value == 'remove') {
                    cubit.remove(place.id);
                  } else {
                    cubit.moveTo(place.id, int.parse(value.split(':').last));
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'note',
                    child: Text(hasNote ? 'Edit note' : 'Add a note'),
                  ),
                  for (var day = 1; day <= days; day++)
                    if (day != item.day) PopupMenuItem(value: 'day:$day', child: Text('Move to Day $day')),
                  const PopupMenuItem(
                    value: 'remove',
                    child: Text('Remove', style: TextStyle(color: AppColors.error)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A place the user can add, showing what it adds to the plan.
class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({
    required this.place,
    required this.plan,
    required this.currency,
    required this.isFavourite,
  });

  final Place place;
  final PlanState plan;
  final String currency;
  final bool isFavourite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final highlight = isDark ? AppColors.accent : AppColors.primary;
    final impact = plan.impactOf(place);
    final hotel = plan.hotel;

    // What adding this place changes, in one line.
    final String effect;
    final Color effectColor;
    if (impact.overLimit) {
      effect = 'Day ${impact.day} goes over ${Formatters.hours(PlanState.hoursPerDay)}';
      effectColor = AppColors.error;
    } else if (impact.addsDay) {
      effect = hotel == null
          ? 'Adds Day ${impact.day} to the trip'
          : 'Adds Day ${impact.day} · +1 night ${Formatters.money(hotel.pricePerNight, currency)}';
      effectColor = isDark ? AppColors.accent : const Color(0xFF8A5F24);
    } else {
      effect = 'Fits in Day ${impact.day}';
      effectColor = highlight;
    }

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.pushNamed(context, AppRoutes.placeDetails, arguments: place),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child: PhotoBackground(image: place.image, darken: const [0, 0, 0.1]),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            place.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        if (isFavourite) ...[
                          const SizedBox(width: 4),
                          const Icon(Icons.favorite_rounded, size: 14, color: AppColors.error),
                        ],
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _CostChip(icon: Icons.schedule_rounded, text: place.openingHoursLabel),
                        _CostChip(
                          icon: Icons.confirmation_number_outlined,
                          text: switch (place.ticketPrice) {
                            null => 'Price on site',
                            0 => 'Free',
                            final price => Formatters.money(price, currency),
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      effect,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(fontSize: 12, color: effectColor),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              IconButton.filled(
                tooltip: 'Add to plan',
                style: IconButton.styleFrom(
                  backgroundColor: isDark ? AppColors.accent : AppColors.primary,
                  foregroundColor: isDark ? AppColors.primary : Colors.white,
                ),
                icon: const Icon(Icons.add_rounded),
                // Asks which day first (same sheet as "Add to My Plan" on the place page).
                onPressed: () => showAddToPlanSheet(context, place),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CostChip extends StatelessWidget {
  const _CostChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBackground : AppColors.chip,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: theme.textTheme.bodySmall?.color),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge?.copyWith(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

/// One compact line with the place's real opening hours (not how long the visit takes).
class _OpeningHours extends StatelessWidget {
  const _OpeningHours({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 12);
    return Row(
      children: [
        Icon(Icons.schedule_rounded, size: 13, color: style?.color),
        const SizedBox(width: 4),
        Expanded(
          child: Text(place.openingHoursLabel, maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
        ),
      ],
    );
  }
}
