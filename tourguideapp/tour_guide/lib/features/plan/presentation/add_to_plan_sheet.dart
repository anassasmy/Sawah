import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../places/data/place.dart';
import '../logic/plan_cubit.dart';

/// Opens the "Add to My Plan" sheet for [place]: the user picks Day 1, 2 or 3,
/// then taps "Add to Day". Shows a message when the place is saved.
Future<void> showAddToPlanSheet(BuildContext context, Place place) async {
  final cubit = context.read<PlanCubit>();
  final messenger = ScaffoldMessenger.of(context);
  // Make sure the plan on screen is this country's plan before showing the days.
  if (cubit.state.countryId != place.countryId) await cubit.load(place.countryId);
  if (!context.mounted) return;

  final alreadyOn = cubit.state.itemOf(place.id)?.day;
  final day = await showModalBottomSheet<int>(
    context: context,
    showDragHandle: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: _AddToPlanSheet(place: place, initialDay: alreadyOn ?? 1),
    ),
  );
  if (day == null) return;

  await cubit.addToDay(place, day);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: AppColors.accent, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(alreadyOn == null
                ? '${place.name} added to Day $day of your plan'
                : '${place.name} moved to Day $day of your plan'),
          ),
        ],
      ),
    ));
}

class _AddToPlanSheet extends StatefulWidget {
  const _AddToPlanSheet({required this.place, required this.initialDay});

  final Place place;
  final int initialDay;

  @override
  State<_AddToPlanSheet> createState() => _AddToPlanSheetState();
}

class _AddToPlanSheetState extends State<_AddToPlanSheet> {
  /// The trip days the user can choose from.
  static const List<int> _days = [1, 2, 3];

  late int _selected = _days.contains(widget.initialDay) ? widget.initialDay : 1;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final plan = context.watch<PlanCubit>().state;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add to My Plan', style: textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Which day do you want to visit ${widget.place.name}?',
              style: textTheme.bodySmall?.copyWith(fontSize: 13),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                for (final day in _days) ...[
                  if (day != _days.first) const SizedBox(width: 10),
                  Expanded(
                    child: _DayTile(
                      day: day,
                      date: plan.dateOfDay(day),
                      selected: day == _selected,
                      onTap: () => setState(() => _selected = day),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pop(context, _selected),
                icon: const Icon(Icons.event_available_rounded, size: 18),
                label: Text('Add to Day $_selected'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One day of the trip, drawn like a calendar page.
class _DayTile extends StatelessWidget {
  const _DayTile({
    required this.day,
    required this.date,
    required this.selected,
    required this.onTap,
  });

  final int day;

  /// The real date when the trip has a start date, otherwise null.
  final DateTime? date;

  final bool selected;
  final VoidCallback onTap;

  static const List<String> _weekdays = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final idleColor = isDark ? AppColors.darkSurface : AppColors.surface;
    final mainColor = selected ? Colors.white : (isDark ? AppColors.darkText : AppColors.text);
    final d = date;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : idleColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.accent : (isDark ? AppColors.darkBorder : AppColors.border),
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            // The coloured strip on top of a calendar page.
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 6),
              color: selected ? AppColors.accent : (isDark ? AppColors.darkBorder : AppColors.chip),
              child: Text(
                d == null ? 'DAY' : _weekdays[d.weekday - 1],
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  color: selected ? AppColors.primary : mainColor,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 10, 6, 12),
              child: Column(
                children: [
                  Text(
                    d == null ? '$day' : '${d.day}',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: mainColor, height: 1.1),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    d == null ? 'Day $day' : 'Day $day · ${_months[d.month - 1]}',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: mainColor),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
