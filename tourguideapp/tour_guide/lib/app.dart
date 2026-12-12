import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/data/app_repositories.dart';
import 'core/routes/app_routes.dart';
import 'core/services/notifications_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/logic/auth_cubit.dart';
import 'features/companies/logic/companies_cubit.dart';
import 'features/countries/logic/country_cubit.dart';
import 'features/favourites/logic/favourites_cubit.dart';
import 'features/feedback/logic/feedback_cubit.dart';
import 'features/hotels/logic/hotels_cubit.dart';
import 'features/interests/logic/interests_cubit.dart';
import 'features/places/logic/places_cubit.dart';
import 'features/plan/logic/plan_cubit.dart';
import 'features/settings/data/settings_repository.dart';
import 'features/settings/logic/settings_cubit.dart';

class TourGuideApp extends StatelessWidget {
  /// [repositories] decides where the data comes from: the real backend
  /// (see main.dart) or sample data ([AppRepositories.mock], the default).
  TourGuideApp({super.key, AppRepositories? repositories})
      : repositories = repositories ?? AppRepositories.mock();

  final AppRepositories repositories;

  @override
  Widget build(BuildContext context) {
    final r = repositories;

    // Screens read the repositories with context.read<...>().
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: r),
        RepositoryProvider.value(value: r.auth),
        RepositoryProvider.value(value: r.country),
        RepositoryProvider.value(value: r.interests),
        RepositoryProvider.value(value: r.places),
        RepositoryProvider.value(value: r.favourites),
        RepositoryProvider.value(value: r.companies),
        RepositoryProvider.value(value: r.hotels),
        RepositoryProvider.value(value: r.feedback),
        RepositoryProvider.value(value: r.settings),
        RepositoryProvider.value(value: r.proximity),
        RepositoryProvider.value(value: r.wiki),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => AuthCubit(r.auth)),
          BlocProvider(create: (_) => CountryCubit(r.country)),
          BlocProvider(create: (_) => InterestsCubit(r.interests)),
          BlocProvider(create: (_) => PlacesCubit(r.places)),
          BlocProvider(create: (_) => FavouritesCubit(r.favourites)..load()),
          BlocProvider(create: (_) => CompaniesCubit(r.companies)),
          BlocProvider(create: (_) => HotelsCubit(r.hotels)),
          BlocProvider(create: (_) => FeedbackCubit(r.feedback)),
          BlocProvider(create: (_) => PlanCubit(r.plan)),
          BlocProvider(create: (_) => SettingsCubit(r.settings, r.notifications, r.proximity)..load()),
        ],
        // Rebuilds the app when Dark mode is switched in Settings.
        child: BlocBuilder<SettingsCubit, AppSettings>(
          buildWhen: (before, after) => before.darkMode != after.darkMode,
          builder: (context, settings) {
            return MaterialApp(
              title: 'Tour Guide',
              debugShowCheckedModeBanner: false,
              scaffoldMessengerKey: appMessengerKey,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
              initialRoute: AppRoutes.splash,
              onGenerateRoute: AppRoutes.onGenerateRoute,
            );
          },
        ),
      ),
    );
  }
}
