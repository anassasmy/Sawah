import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../countries/data/country.dart';
import '../data/company.dart';
import 'company_logo.dart';

/// A company's page: its trips and their prices.
class CompanyDetailsScreen extends StatelessWidget {
  const CompanyDetailsScreen({super.key, required this.company});

  final Company company;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final highlight = isDark ? AppColors.accent : AppColors.primary;
    final currency = countryById(company.countryId).currency;

    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        children: [
          Row(
            children: [
              CompanyLogo(company: company, size: 64),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(company.name, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(company.tagline, style: theme.textTheme.bodySmall?.copyWith(fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Text('Trips', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          for (final trip in company.trips)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(trip.title, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 14,
                          runSpacing: 4,
                          children: [
                            _Info(icon: Icons.place_outlined, text: trip.destination),
                            _Info(
                              icon: Icons.schedule_rounded,
                              text: trip.days == 1 ? '1 day' : '${trip.days} days',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        Formatters.money(trip.price, currency),
                        style: theme.textTheme.titleMedium?.copyWith(color: highlight),
                      ),
                      Text('per person', style: theme.textTheme.bodySmall?.copyWith(fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: style?.color),
        const SizedBox(width: 4),
        Text(text, style: style),
      ],
    );
  }
}
