import '../../../core/utils/json_read.dart';

/// A tourist place shown on Home and in Place details.
class Place {
  const Place({
    required this.id,
    required this.countryId,
    required this.name,
    required this.city,
    required this.description,
    required this.interests,
    required this.image,
    required this.latitude,
    required this.longitude,
    this.visitHours = 2,
    this.ticketPrice,
    this.openingHours,
  });

  final String id;

  /// Id of the Country this place is in (see kCountries).
  final String countryId;

  final String name;
  final String city;
  final String description;

  /// Interest ids this place matches (see kInterests).
  final List<String> interests;

  /// Asset path of the photo. Replace with a network URL when the API is ready.
  final String image;

  final double latitude;
  final double longitude;

  /// About how long a visit takes, in hours. Used by the visit plan.
  final double visitHours;

  /// Entry ticket per person, in the country's currency.
  /// 0 = free, null = not known (the API doesn't send prices).
  final int? ticketPrice;

  /// When the place is open, e.g. "9:00 AM – 5:00 PM", or [open24Hours].
  /// null = not known (places loaded live from Wikidata have no hours).
  final String? openingHours;

  static const String open24Hours = '24h';

  /// The opening hours as shown in the app.
  String get openingHoursLabel => switch (openingHours) {
        null || '' => 'Opening hours not available',
        Place.open24Hours => 'Open 24 Hours',
        final hours => 'Opening Hours: $hours',
      };

  /// Builds a Place from the API response (Flutter Advanced - Session 4: JSON).
  /// A missing or wrongly typed field falls back to a safe value instead of
  /// throwing, so one bad document cannot break a whole list.
  factory Place.fromJson(Map<String, dynamic> json) => Place(
        id: JsonRead.text(json['id']),
        countryId: JsonRead.text(json['countryId']),
        name: JsonRead.text(json['name'], fallback: 'Unnamed place'),
        city: JsonRead.text(json['city']),
        description: JsonRead.text(json['description']),
        interests: JsonRead.texts(json['interests']),
        image: JsonRead.text(json['image']),
        latitude: JsonRead.decimal(json['latitude']),
        longitude: JsonRead.decimal(json['longitude']),
        visitHours: JsonRead.decimal(json['visitHours'], fallback: 2),
        ticketPrice: JsonRead.integerOrNull(json['ticketPrice']),
        openingHours: json['openingHours'] is String ? json['openingHours'] as String : null,
      );

  /// A copy with another city name and/or photo.
  Place copyWith({String? city, String? image}) => Place(
        id: id,
        countryId: countryId,
        name: name,
        city: city ?? this.city,
        description: description,
        interests: interests,
        image: image ?? this.image,
        latitude: latitude,
        longitude: longitude,
        visitHours: visitHours,
        ticketPrice: ticketPrice,
        openingHours: openingHours,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'countryId': countryId,
        'name': name,
        'city': city,
        'description': description,
        'interests': interests,
        'image': image,
        'latitude': latitude,
        'longitude': longitude,
        'visitHours': visitHours,
        'ticketPrice': ticketPrice,
        'openingHours': openingHours,
      };
}
