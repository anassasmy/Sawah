import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../data/country.dart';
import '../logic/country_cubit.dart';

/// Bottom sheet to switch country from Home.
Future<void> showCountryPicker(BuildContext context) async {
  final country = await pickCountry(context, current: context.read<CountryCubit>().state);
  if (country != null && context.mounted) await context.read<CountryCubit>().select(country);
}

/// Bottom sheet with every country and a search box. Returns the one the user taps.
Future<Country?> pickCountry(BuildContext context, {Country? current}) {
  return showModalBottomSheet<Country>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.85,
      child: _CountryList(current: current),
    ),
  );
}

class _CountryList extends StatefulWidget {
  const _CountryList({required this.current});

  final Country? current;

  @override
  State<_CountryList> createState() => _CountryListState();
}

class _CountryListState extends State<_CountryList> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final query = _query.trim().toLowerCase();
    final countries = query.isEmpty
        ? [...kFeaturedCountries, ...kCountries.where((c) => !kFeaturedCountries.any((f) => f.id == c.id))]
        : kCountries.where((c) => c.name.toLowerCase().contains(query)).toList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
              child: Text('Where are you traveling?', style: textTheme.titleLarge),
            ),
            TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(
                hintText: 'Search countries...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: countries.isEmpty
                  ? Center(child: Text('No country called "$_query"', style: textTheme.bodySmall))
                  : ListView.builder(
                      itemCount: countries.length,
                      itemBuilder: (context, i) {
                        final country = countries[i];
                        return ListTile(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          leading: Text(country.flag, style: const TextStyle(fontSize: 26)),
                          title: Text(country.name),
                          trailing: country.id == widget.current?.id
                              ? Icon(
                                  Icons.check_circle_rounded,
                                  color: isDark ? AppColors.accent : AppColors.primary,
                                )
                              : null,
                          onTap: () => Navigator.pop(context, country),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
