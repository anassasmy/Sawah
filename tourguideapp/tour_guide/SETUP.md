# Tour Guide: setup

The app reads all data through repositories, so the screens never change.

| Data | Where it is saved | File |
|---|---|---|
| Login / Sign up | Firebase Auth | `features/auth/data/firebase_auth_repository.dart` |
| Places (34 countries) | Firestore `places` | `features/places/data/firestore_places_repository.dart` |
| Places (any other country) | Wikidata API with Dio (free, no key), then saved in Hive box `places_cache` | `features/places/data/wikidata_places_repository.dart`, `world_places_repository.dart`, `hive_places_cache.dart` |
| Country list (193 countries) | in the app | `features/countries/data/world_countries.dart` |
| "From Wikipedia" on each place | Wikipedia API with Dio (free, no key) | `features/wiki/data/wiki_repository.dart` |
| Companies + trips | Firestore `companies` | `features/companies/data/firestore_companies_repository.dart` |
| Hotels | Firestore `hotels` | `features/hotels/data/firestore_hotels_repository.dart` |
| Reviews | Firestore `reviews` | `features/feedback/data/firestore_feedback_repository.dart` |
| Favourites | Hive box `favourites` (phone) | `features/favourites/data/hive_favourites_repository.dart` |
| Visit plan | Hive box `plan` (phone) | `features/plan/data/hive_plan_repository.dart` |
| Country, interests, dark mode, notifications | Shared Preferences (phone) | `*/data/prefs_*_repository.dart` |
| Notifications | FCM topic `trip-updates` | `core/firebase/fcm_notifications_service.dart` |
| "You're near a place" alerts | geolocator + flutter_local_notifications | `core/location/geo_proximity_service.dart` |
| Search & filter | runs on the places list (SearchCubit) | `features/search/` |

Everything is connected in `core/firebase/firebase_setup.dart`.

**Places of any country:** the app asks Firestore first. If Firestore has no places for that
country, it loads the best-known ones live from Wikidata (about 2 seconds), then keeps them in
Hive so the country opens instantly next time. Settings → Developer → *Upload sample data*
saves the places of 34 popular countries in Firestore (it takes 1–2 minutes).
The sample-data versions (`Mock...`) are kept for tests and DartPad.

## One-time setup

1. Create a project at https://console.firebase.google.com
2. **Authentication** → Get started → enable **Email/Password**.
3. **Firestore Database** → Create database → Start in **production mode**.
   Then open the **Rules** tab, paste the content of `firestore.rules`, and Publish.
4. On your computer, in the project folder:
   ```
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   Choose your project and Android (and iOS if needed). This creates `lib/firebase_options.dart`.
5. `flutter pub get`, then `flutter run`.
6. Sign up in the app, then **Home → ⚙️ Settings → Developer → Upload sample data**.
   This fills Firestore with the places, companies, hotels and sample reviews.
   (The Developer section only appears in debug builds.)

## Sending a notification

Firebase Console → **Messaging** → New campaign → Notifications →
write a title and text → Target: **Topic** `trip-updates` → Publish.
Users who switched Notifications off in Settings won't get it.

## Map

- **Inside the app:** flutter_map with **OpenStreetMap**: free, no key, no account.
  Pins use each place's exact latitude/longitude.
- **Google Maps app (free links, no key):** "Take me there" / "Directions" (route to the place),
  the map icon on a place card (shows the place), and the **Google Maps** button on the
  map screen (searches tourist attractions in the country).

In `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest ...>
    <!-- Internet for the map tiles and Firebase -->
    <uses-permission android:name="android.permission.INTERNET"/>

    <!-- Lets the app open Google Maps links -->
    <queries>
      <intent>
        <action android:name="android.intent.action.VIEW" />
        <data android:scheme="https" />
      </intent>
    </queries>

    <application ...>
</manifest>
```

## Nearby alerts (location + local notifications)

Settings → **Nearby alerts** asks for location and then notifies the user when
they are within 1 km of a place (while the app is open).

In `android/app/src/main/AndroidManifest.xml`, above `<application>`:

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
```

`flutter_local_notifications` needs this in `android/app/build.gradle` (or `build.gradle.kts`):

```
android {
    compileOptions {
        coreLibraryDesugaringEnabled true
    }
}
dependencies {
    coreLibraryDesugaring 'com.android.tools:desugar_jdk_libs:2.1.4'
}
```

To test on the emulator: Extended controls (⋯) → Location → put a point near a place
(for example Karnak Temple 25.7188, 32.6573) → Set location.
