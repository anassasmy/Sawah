import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../countries/logic/country_cubit.dart';
import '../../places/logic/places_cubit.dart';
import '../data/interests_repository.dart';
import '../logic/interests_cubit.dart';
import 'widgets/interest_card.dart';

/// Screen 3: the user picks one or more interests, then taps "Let's start".
/// Also opened from Settings with [isEditing] = true to change them.
class InterestsScreen extends StatefulWidget {
  const InterestsScreen({super.key, this.isEditing = false});

  final bool isEditing;

  @override
  State<InterestsScreen> createState() => _InterestsScreenState();
}

class _InterestsScreenState extends State<InterestsScreen> {
  @override
  void initState() {
    super.initState();
    // Shows the previous picks when the user comes back from Settings.
    context.read<InterestsCubit>().load();
  }

  Future<void> _continue() async {
    final cubit = context.read<InterestsCubit>();
    await cubit.save();
    if (!mounted) return;
    if (widget.isEditing) {
      // Refresh the Home suggestions, then go back to Settings.
      final country = context.read<CountryCubit>().state;
      if (country != null) {
        context.read<PlacesCubit>().load(countryId: country.id, interests: cubit.state);
      }
      Navigator.pop(context);
    } else {
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: widget.isEditing ? AppBar() : null,
      body: SafeArea(
        child: BlocBuilder<InterestsCubit, Set<String>>(
          builder: (context, selected) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.isEditing ? 'EDIT INTERESTS' : 'PERSONALIZE',
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('What do you love to do?', style: textTheme.headlineMedium),
                      const SizedBox(height: 6),
                      Text(
                        'Pick your interests and we will suggest places that match.',
                        style: textTheme.bodySmall?.copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                    itemCount: kInterests.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.1,
                    ),
                    itemBuilder: (context, i) {
                      final interest = kInterests[i];
                      return InterestCard(
                        interest: interest,
                        selected: selected.contains(interest.id),
                        onTap: () => context.read<InterestsCubit>().toggle(interest.id),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    border: Border(top: BorderSide(color: Theme.of(context).dividerColor)),
                  ),
                  child: Column(
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Text(
                          selected.isEmpty
                              ? 'Choose at least one interest'
                              : '${selected.length} selected',
                          key: ValueKey(selected.length),
                          style: textTheme.bodySmall?.copyWith(
                            color: selected.isEmpty
                                ? null
                                : (isDark ? AppColors.accent : AppColors.primary),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      AppButton(
                        label: widget.isEditing ? 'Save' : "Let's start",
                        icon: Icons.arrow_forward_rounded,
                        onPressed: selected.isEmpty ? null : _continue,
                      ),
                    ],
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
