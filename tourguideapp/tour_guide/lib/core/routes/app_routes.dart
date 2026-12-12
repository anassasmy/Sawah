import 'package:flutter/material.dart';

import '../../features/auth/presentation/auth_screen.dart';
import '../../features/companies/data/company.dart';
import '../../features/companies/presentation/company_details_screen.dart';
import '../../features/countries/presentation/country_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/hotels/data/hotel.dart';
import '../../features/hotels/presentation/hotel_details_screen.dart';
import '../../features/interests/presentation/interests_screen.dart';
import '../../features/map/presentation/map_screen.dart';
import '../../features/places/data/place.dart';
import '../../features/places/presentation/place_details_screen.dart';
import '../../features/search/presentation/search_screen.dart';
import '../../features/settings/presentation/settings_tab.dart';
import '../../features/splash/splash_screen.dart';
import '../widgets/coming_soon_screen.dart';

/// Named routes (Flutter Basics - Session 6: Named Routes).
class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String auth = '/auth';
  static const String country = '/country';
  static const String interests = '/interests';
  static const String home = '/home';
  static const String placeDetails = '/place';
  static const String companyDetails = '/company';
  static const String hotelDetails = '/hotel';
  static const String settingsScreen = '/settings';
  static const String map = '/map';
  static const String search = '/search';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return _fade(const SplashScreen(), settings);
      case auth:
        return _fade(const AuthScreen(), settings);
      case country:
        return _fade(const CountryScreen(), settings);
      // arguments: true when opened from Settings to edit the interests.
      case interests:
        return _fade(InterestsScreen(isEditing: settings.arguments == true), settings);
      case home:
        return _fade(const HomeScreen(), settings);
      // arguments: the Place that was tapped.
      case placeDetails:
        return _fade(PlaceDetailsScreen(place: settings.arguments as Place), settings);
      // arguments: the Company that was tapped.
      case companyDetails:
        return _fade(CompanyDetailsScreen(company: settings.arguments as Company), settings);
      // arguments: the Hotel that was tapped.
      case hotelDetails:
        return _fade(HotelDetailsScreen(hotel: settings.arguments as Hotel), settings);
      // arguments: MapScreenArgs (country, places, and the place to open on).
      case map:
        return _fade(MapScreen(args: settings.arguments as MapScreenArgs), settings);
      case search:
        return _fade(const SearchScreen(), settings);
      // Opened from the gear button on Home.
      case settingsScreen:
        return _fade(Scaffold(appBar: AppBar(), body: const SettingsTab()), settings);
      default:
        return _fade(const ComingSoonScreen(title: 'Not found'), settings);
    }
  }

  /// One transition for the whole app: a soft fade with a small upward slide.
  static Route<dynamic> _fade(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 380),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) {
        final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 0.03), end: Offset.zero).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}
