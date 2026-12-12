import 'package:url_launcher/url_launcher.dart';

import '../../features/places/data/place.dart';

// Both open the Google Maps app (or google.com/maps if the app isn't installed).
// They are plain links: no API key and no billing needed.

/// Directions from where the user is to [place].
Future<bool> openDirections(Place place) => _open(
      'https://www.google.com/maps/dir/?api=1&destination=${place.latitude},${place.longitude}',
    );

/// Shows [place] on Google Maps.
Future<bool> openInGoogleMaps(Place place) => _open(
      'https://www.google.com/maps/search/?api=1&query=${place.latitude},${place.longitude}',
    );

Future<bool> _open(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

/// Opens Google Maps searching tourist attractions in [countryName]
/// (Google shows the ones near the user if they are there).
Future<bool> exploreOnGoogleMaps(String countryName) => _open(
      'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent('tourist attractions in $countryName')}',
    );
