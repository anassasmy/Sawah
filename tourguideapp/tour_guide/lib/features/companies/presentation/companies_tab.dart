import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../countries/data/country.dart';
import '../../countries/logic/country_cubit.dart';
import '../data/company.dart';
import '../logic/companies_cubit.dart';
import 'company_logo.dart';

/// Screen 6 (Companies tab): the list of trip companies.
class CompaniesTab extends StatefulWidget {
  const CompaniesTab({super.key});

  @override
  State<CompaniesTab> createState() => _CompaniesTabState();
}

class _CompaniesTabState extends State<CompaniesTab> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final country = context.read<CountryCubit>().state;
    if (country != null) context.read<CompaniesCubit>().load(country.id);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final country = context.watch<CountryCubit>().state ?? kFeaturedCountries.first;

    // Reload the companies whenever the user switches country.
    return BlocListener<CountryCubit, Country?>(
      listener: (_, __) => _load(),
      child: SafeArea(
        child: BlocBuilder<CompaniesCubit, CompaniesState>(
          builder: (context, state) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              children: [
                Text('Trip companies', style: textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  'Guided trips by local companies in ${country.flag} ${country.name}.',
                  style: textTheme.bodySmall?.copyWith(fontSize: 13),
                ),
                const SizedBox(height: 20),
                ...switch (state) {
                  CompaniesLoading() => [
                      for (var i = 0; i < 4; i++)
                        Container(
                          height: 84,
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).dividerColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                    ],
                  CompaniesError(:final message) => [
                      Text(message, style: textTheme.bodySmall),
                      TextButton(
                        onPressed: _load,
                        child: const Text('Try again'),
                      ),
                    ],
                  CompaniesLoaded(:final companies) => [
                      if (companies.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 32),
                          child: Text(
                            'No tour companies here yet. We are adding more countries soon.',
                            textAlign: TextAlign.center,
                            style: textTheme.bodySmall,
                          ),
                        ),
                      for (final company in companies)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _CompanyCard(company: company),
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

class _CompanyCard extends StatelessWidget {
  const _CompanyCard({required this.company});

  final Company company;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.pushNamed(context, AppRoutes.companyDetails, arguments: company),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CompanyLogo(company: company),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(company.name, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 3),
                    Text(company.specialties, style: theme.textTheme.bodySmall),
                    const SizedBox(height: 6),
                    Text(
                      '${company.trips.length} trips · from ${Formatters.money(company.lowestPrice, countryById(company.countryId).currency)}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontSize: 12,
                        color: isDark ? AppColors.accent : AppColors.primary,
                      ),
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
