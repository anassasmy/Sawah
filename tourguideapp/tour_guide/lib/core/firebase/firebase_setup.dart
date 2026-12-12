import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/firebase_auth_repository.dart';
import '../../features/companies/data/firestore_companies_repository.dart';
import '../../features/countries/data/prefs_country_repository.dart';
import '../../features/favourites/data/hive_favourites_repository.dart';
import '../../features/feedback/data/firestore_feedback_repository.dart';
import '../../features/hotels/data/firestore_hotels_repository.dart';
import '../../features/interests/data/prefs_interests_repository.dart';
import '../../features/places/data/firestore_places_repository.dart';
import '../../features/places/data/hive_places_cache.dart';
import '../../features/places/data/world_places_repository.dart';
import '../../features/plan/data/hive_plan_repository.dart';
import '../../features/settings/data/prefs_settings_repository.dart';
import '../../features/wiki/data/wiki_repository.dart';
import '../../firebase_options.dart';
import '../location/geo_proximity_service.dart';
import '../data/app_repositories.dart';
import 'fcm_notifications_service.dart';
import 'firestore_seeder.dart';

/// Starts Firebase, Hive and Shared Preferences, then returns the real repositories.
///
/// - Firebase Auth: login and sign up
/// - Firestore: places, companies, hotels, reviews (shared by all users)
/// - Wikidata API with Dio: places of countries that are not in Firestore yet
/// - Wikipedia API with Dio: extra information on each place
/// - Hive: Favourites and the visit plan (saved on the phone, per account)
/// - Shared Preferences: country and interests (per account), dark mode, notifications
/// - FCM: trip notifications
/// - geolocator + local notifications: "You're near ..." alerts
Future<AppRepositories> setUpFirebaseBackend() async {
  // firebase_options.dart is made by the command: flutterfire configure
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await Hive.initFlutter();
  final favouritesBox = await Hive.openBox<String>(HiveFavouritesRepository.boxName);
  final planBox = await Hive.openBox<String>(HivePlanRepository.boxName);
  final placesCacheBox = await Hive.openBox<String>('places_cache');

  final prefs = await SharedPreferences.getInstance();

  // Favourites, plan, country and interests are saved per account,
  // so two users on the same phone each keep their own trip.
  String userId() => FirebaseAuth.instance.currentUser?.uid ?? 'guest';

  final notifications = FcmNotificationsService();
  // Don't let a notifications problem stop the app from opening.
  try {
    await notifications.init();
  } catch (_) {}

  return AppRepositories(
    auth: FirebaseAuthRepository(),
    country: PrefsCountryRepository(prefs, userId: userId),
    interests: PrefsInterestsRepository(prefs, userId: userId),
    // Firestore first; countries not in Firestore load live from Wikidata (cached with Hive).
    places: WorldPlacesRepository(main: FirestorePlacesRepository(), cache: HivePlacesCache(placesCacheBox)),
    favourites: HiveFavouritesRepository(favouritesBox, userId: userId),
    companies: FirestoreCompaniesRepository(),
    hotels: FirestoreHotelsRepository(),
    feedback: FirestoreFeedbackRepository(),
    plan: HivePlanRepository(planBox, userId: userId),
    settings: PrefsSettingsRepository(prefs),
    notifications: notifications,
    proximity: GeoProximityService(),
    wiki: DioWikiRepository(),
    sampleData: FirestoreSeeder(),
  );
}
