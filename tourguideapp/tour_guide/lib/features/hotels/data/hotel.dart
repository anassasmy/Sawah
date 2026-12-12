import '../../../core/utils/json_read.dart';

/// A hotel the user can stay at during the trip.
class Hotel {
  const Hotel({
    required this.id,
    required this.countryId,
    required this.name,
    required this.city,
    required this.stars,
    required this.rating,
    required this.pricePerNight,
    required this.description,
    required this.amenities,
    required this.color,
  });

  final String id;

  /// Id of the Country the hotel is in (see kCountries).
  final String countryId;

  final String name;
  final String city;

  /// Hotel class, 1 to 5 stars.
  final int stars;

  /// Guest rating out of 5, e.g. 4.6.
  final double rating;

  /// Price of one night for a double room, in the country's currency.
  final int pricePerNight;

  final String description;

  /// Short list like ["Pool", "Free Wi-Fi", "Breakfast"].
  final List<String> amenities;

  /// Card background color (ARGB). Replace with a hotel photo later.
  final int color;

  factory Hotel.fromJson(Map<String, dynamic> json) => Hotel(
        id: JsonRead.text(json['id']),
        countryId: JsonRead.text(json['countryId']),
        name: JsonRead.text(json['name'], fallback: 'Unnamed hotel'),
        city: JsonRead.text(json['city']),
        stars: JsonRead.integer(json['stars'], fallback: 3),
        rating: JsonRead.decimal(json['rating']),
        pricePerNight: JsonRead.integer(json['pricePerNight']),
        description: JsonRead.text(json['description']),
        amenities: JsonRead.texts(json['amenities']),
        color: JsonRead.integer(json['color'], fallback: 0xFF2F6B5E),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'countryId': countryId,
        'name': name,
        'city': city,
        'stars': stars,
        'rating': rating,
        'pricePerNight': pricePerNight,
        'description': description,
        'amenities': amenities,
        'color': color,
      };
}

/// Where the screens get hotels from.
/// [FirestoreHotelsRepository] is the real one; [MockHotelsRepository] is for testing.
abstract class HotelsRepository {
  Future<List<Hotel>> getHotels(String countryId);
}

/// Test repository with sample hotels (fictional names, also uploaded to Firestore).
class MockHotelsRepository implements HotelsRepository {
  /// Sample data. Also uploaded to Firestore once by FirestoreSeeder.
  static const List<Hotel> samples = [
    // Egypt
    Hotel(
      id: 'pyramid-view-inn',
      countryId: 'egypt',
      name: 'Pyramid View Inn',
      city: 'Giza',
      stars: 4,
      rating: 4.6,
      pricePerNight: 3200,
      description: 'Rooftop breakfast with a full view of the pyramids, ten minutes from the plateau.',
      amenities: ['Breakfast', 'Rooftop', 'Free Wi-Fi'],
      color: 0xFF123F46,
    ),
    Hotel(
      id: 'nile-garden',
      countryId: 'egypt',
      name: 'Nile Garden Hotel',
      city: 'Luxor',
      stars: 5,
      rating: 4.8,
      pricePerNight: 6500,
      description: 'Riverside gardens and a pool facing the West Bank, close to Karnak Temple.',
      amenities: ['Pool', 'Spa', 'Breakfast', 'Nile view'],
      color: 0xFF2F6B5E,
    ),
    Hotel(
      id: 'coral-bay-resort',
      countryId: 'egypt',
      name: 'Coral Bay Resort',
      city: 'Dahab',
      stars: 3,
      rating: 4.4,
      pricePerNight: 1900,
      description: 'Simple rooms by the sea, with a dive center and snorkel gear at the door.',
      amenities: ['Beach', 'Dive center', 'Free Wi-Fi'],
      color: 0xFF1F6F8B,
    ),
    Hotel(
      id: 'khan-house',
      countryId: 'egypt',
      name: 'Khan House',
      city: 'Cairo',
      stars: 3,
      rating: 4.2,
      pricePerNight: 1400,
      description: 'A small guest house in Islamic Cairo, walking distance from Khan El Khalili.',
      amenities: ['Breakfast', 'Free Wi-Fi'],
      color: 0xFF7A4E6E,
    ),
    // Turkey
    Hotel(
      id: 'galata-suites',
      countryId: 'turkey',
      name: 'Galata Suites',
      city: 'Istanbul',
      stars: 4,
      rating: 4.5,
      pricePerNight: 4200,
      description: 'Bright suites near Galata Tower, one tram stop from the Old City.',
      amenities: ['Breakfast', 'Free Wi-Fi', 'City view'],
      color: 0xFF1F5C7A,
    ),
    Hotel(
      id: 'fairy-cave-hotel',
      countryId: 'turkey',
      name: 'Fairy Cave Hotel',
      city: 'Göreme',
      stars: 4,
      rating: 4.9,
      pricePerNight: 5600,
      description: 'Rooms carved into the rock, with a terrace for watching the morning balloons.',
      amenities: ['Breakfast', 'Terrace', 'Airport shuttle'],
      color: 0xFFB0623B,
    ),
    Hotel(
      id: 'lagoon-pension',
      countryId: 'turkey',
      name: 'Lagoon Pension',
      city: 'Fethiye',
      stars: 2,
      rating: 4.3,
      pricePerNight: 1800,
      description: 'A family pension a short walk from the Ölüdeniz beach.',
      amenities: ['Pool', 'Free Wi-Fi'],
      color: 0xFF2F7A73,
    ),
    // France
    Hotel(
      id: 'hotel-petit-seine',
      countryId: 'france',
      name: 'Hôtel Petit Seine',
      city: 'Paris',
      stars: 3,
      rating: 4.4,
      pricePerNight: 160,
      description: 'A small hotel in the Latin Quarter, ten minutes on foot from the Louvre.',
      amenities: ['Breakfast', 'Free Wi-Fi'],
      color: 0xFF2E4A8C,
    ),
    Hotel(
      id: 'riviera-bleue',
      countryId: 'france',
      name: 'Riviera Bleue',
      city: 'Nice',
      stars: 4,
      rating: 4.6,
      pricePerNight: 230,
      description: 'Sea-view rooms on the Promenade des Anglais.',
      amenities: ['Sea view', 'Breakfast', 'Bar'],
      color: 0xFF3A6FA0,
    ),
    Hotel(
      id: 'chalet-alpin',
      countryId: 'france',
      name: 'Chalet Alpin',
      city: 'Chamonix',
      stars: 4,
      rating: 4.7,
      pricePerNight: 280,
      description: 'A wooden chalet with views of Mont Blanc and a warm fireplace lounge.',
      amenities: ['Mountain view', 'Spa', 'Breakfast'],
      color: 0xFF3E7A5C,
    ),
    // Saudi Arabia
    Hotel(
      id: 'desert-oasis-camp',
      countryId: 'saudi',
      name: 'Desert Oasis Camp',
      city: 'AlUla',
      stars: 4,
      rating: 4.7,
      pricePerNight: 1200,
      description: 'Luxury tents among the rocks, with stargazing every night.',
      amenities: ['Breakfast', 'Pool', 'Stargazing'],
      color: 0xFF9A6B35,
    ),
    Hotel(
      id: 'najd-tower-hotel',
      countryId: 'saudi',
      name: 'Najd Tower Hotel',
      city: 'Riyadh',
      stars: 5,
      rating: 4.5,
      pricePerNight: 950,
      description: 'A modern tower close to Boulevard Riyadh City and Diriyah.',
      amenities: ['Pool', 'Gym', 'Free Wi-Fi'],
      color: 0xFF5A4E7A,
    ),
    Hotel(
      id: 'balad-heritage-house',
      countryId: 'saudi',
      name: 'Balad Heritage House',
      city: 'Jeddah',
      stars: 3,
      rating: 4.3,
      pricePerNight: 480,
      description: 'A restored coral-stone house in the heart of historic Al-Balad.',
      amenities: ['Breakfast', 'Free Wi-Fi'],
      color: 0xFF8A5F24,
    ),
  ];

  @override
  Future<List<Hotel>> getHotels(String countryId) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return samples.where((h) => h.countryId == countryId).toList();
  }
}
