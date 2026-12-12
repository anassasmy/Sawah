import '../../features/auth/data/auth_repository.dart';
import '../../features/companies/data/company.dart';
import '../../features/countries/data/country.dart';
import '../../features/favourites/data/favourites_repository.dart';
import '../../features/feedback/data/review.dart';
import '../../features/hotels/data/hotel.dart';
import '../../features/interests/data/interests_repository.dart';
import '../../features/places/data/places_repository.dart';
import '../../features/places/data/world_places_repository.dart';
import '../../features/plan/data/plan_repository.dart';
import '../../features/settings/data/settings_repository.dart';
import '../../features/wiki/data/wiki_repository.dart';
import '../services/notifications_service.dart';
import '../services/proximity_service.dart';
import '../services/sample_data_uploader.dart';

/// Every place the app reads or saves data. Screens never know which one is used.
///
/// - [AppRepositories.mock]: sample data in memory (tests, DartPad).
/// - setUpFirebaseBackend() in core/firebase: Firebase, Hive and Shared Preferences.
class AppRepositories {
  const AppRepositories({
    required this.auth,
    required this.country,
    required this.interests,
    required this.places,
    required this.favourites,
    required this.companies,
    required this.hotels,
    required this.feedback,
    required this.plan,
    required this.settings,
    required this.notifications,
    required this.proximity,
    required this.wiki,
    this.sampleData,
  });

  final AuthRepository auth;
  final CountryRepository country;
  final InterestsRepository interests;
  final PlacesRepository places;
  final FavouritesRepository favourites;
  final CompaniesRepository companies;
  final HotelsRepository hotels;
  final FeedbackRepository feedback;
  final PlanRepository plan;
  final SettingsRepository settings;
  final NotificationsService notifications;
  final ProximityService proximity;

  /// Extra information about places from Wikipedia (the same in every version).
  final WikiRepository wiki;

  /// Only set when using Firebase (fills a new project with sample data).
  final SampleDataUploader? sampleData;

  factory AppRepositories.mock() => AppRepositories(
        auth: MockAuthRepository(),
        country: MockCountryRepository(),
        interests: MockInterestsRepository(),
        places: WorldPlacesRepository(main: MockPlacesRepository()),
        favourites: MockFavouritesRepository(),
        companies: MockCompaniesRepository(),
        hotels: MockHotelsRepository(),
        feedback: MockFeedbackRepository(),
        plan: MockPlanRepository(),
        settings: MockSettingsRepository(),
        notifications: MockNotificationsService(),
        proximity: MockProximityService(),
        wiki: DioWikiRepository(),
      );
}
