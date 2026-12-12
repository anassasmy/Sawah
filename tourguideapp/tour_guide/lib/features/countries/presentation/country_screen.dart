import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../interests/logic/interests_cubit.dart';
import '../data/country.dart';
import '../logic/country_cubit.dart';

/// Shown after login: the user picks the country they are traveling to.
class CountryScreen extends StatefulWidget {
  const CountryScreen({super.key});

  @override
  State<CountryScreen> createState() => _CountryScreenState();
}

class _CountryScreenState extends State<CountryScreen> {
  Country? _selected;
  String _query = '';

  /// All countries A–Z, filtered by what the user typed.
  static final List<Country> _allCountries = [...kCountries]..sort((a, b) => a.name.compareTo(b.name));

  @override
  void initState() {
    super.initState();
    _selected = context.read<CountryCubit>().state;
  }

  Future<void> _continue() async {
    final country = _selected;
    if (country == null) return;
    await context.read<CountryCubit>().select(country);
    if (!mounted) return;
    // Interests come next the first time; returning users go straight Home.
    final hasInterests = context.read<InterestsCubit>().hasSelection;
    Navigator.pushNamedAndRemoveUntil(
      context,
      hasInterests ? AppRoutes.home : AppRoutes.interests,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final teal = isDark ? AppColors.accent : AppColors.primary;
    final query = _query.trim().toLowerCase();
    final countries = query.isEmpty
        ? _allCountries
        : _allCountries.where((c) => c.name.toLowerCase().contains(query)).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'YOUR TRIP',
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.accent,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Where are you traveling?', style: textTheme.headlineMedium),
                  const SizedBox(height: 6),
                  Text(
                    'You can change the country anytime from Home.',
                    style: textTheme.bodySmall?.copyWith(fontSize: 13),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: TextField(
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                decoration: const InputDecoration(
                  hintText: 'Search countries...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
            ),
            Expanded(
              child: countries.isEmpty
                  ? Center(child: Text('No country called "$_query"', style: textTheme.bodySmall))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      itemCount: countries.length,
                      itemBuilder: (context, i) {
                        final country = countries[i];
                        final selected = country.id == _selected?.id;
                        return ListTile(
                          selected: selected,
                          selectedTileColor: isDark ? AppColors.darkSurface : AppColors.chip,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          leading: Text(country.flag, style: const TextStyle(fontSize: 26)),
                          title: Text(
                            country.name,
                            style: textTheme.bodyLarge?.copyWith(
                              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                          trailing: selected ? Icon(Icons.check_circle_rounded, color: teal) : null,
                          onTap: () => setState(() => _selected = country),
                        );
                      },
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
              child: AppButton(
                label: 'Continue',
                icon: Icons.arrow_forward_rounded,
                onPressed: _selected == null ? null : _continue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
