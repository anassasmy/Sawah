import '../../../core/utils/json_read.dart';

/// A company that organizes trips.
class Company {
  const Company({
    required this.id,
    required this.countryId,
    required this.name,
    required this.tagline,
    required this.specialties,
    required this.color,
    required this.trips,
  });

  final String id;

  /// Id of the Country the company works in (see kCountries).
  final String countryId;

  final String name;
  final String tagline;

  /// Short text like "Nile cruises · Temples".
  final String specialties;

  /// Logo background color (ARGB). Replace with a logo image later.
  final int color;

  final List<Trip> trips;

  String get initials =>
      name.split(' ').where((w) => w.isNotEmpty).take(2).map((w) => w[0]).join().toUpperCase();

  /// Cheapest trip price. 0 when the company has no trips yet, instead of throwing.
  int get lowestPrice {
    if (trips.isEmpty) return 0;
    return trips.map((t) => t.price).reduce((a, b) => a < b ? a : b);
  }

  /// Builds a Company from a Firestore document (Flutter Advanced - Session 4: JSON).
  factory Company.fromJson(Map<String, dynamic> json) => Company(
        id: JsonRead.text(json['id']),
        countryId: JsonRead.text(json['countryId']),
        name: JsonRead.text(json['name'], fallback: 'Unnamed company'),
        tagline: JsonRead.text(json['tagline']),
        specialties: JsonRead.text(json['specialties']),
        color: JsonRead.integer(json['color'], fallback: 0xFF2F6B5E),
        trips: [for (final trip in JsonRead.maps(json['trips'])) Trip.fromJson(trip)],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'countryId': countryId,
        'name': name,
        'tagline': tagline,
        'specialties': specialties,
        'color': color,
        'trips': [for (final trip in trips) trip.toJson()],
      };
}

/// One trip offered by a company.
class Trip {
  const Trip({
    required this.title,
    required this.destination,
    required this.days,
    required this.price,
  });

  final String title;
  final String destination;
  final int days;

  /// Price per person, in the currency of the company's country.
  final int price;

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
        title: JsonRead.text(json['title'], fallback: 'Trip'),
        destination: JsonRead.text(json['destination']),
        days: JsonRead.integer(json['days'], fallback: 1),
        price: JsonRead.integer(json['price']),
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'destination': destination,
        'days': days,
        'price': price,
      };
}

/// Where the screens get companies from.
/// [FirestoreCompaniesRepository] is the real one; [MockCompaniesRepository] is for testing.
abstract class CompaniesRepository {
  Future<List<Company>> getCompanies(String countryId);
}

/// Test repository with sample companies (fictional names, also uploaded to Firestore).
class MockCompaniesRepository implements CompaniesRepository {
  /// Sample data. Also uploaded to Firestore once by FirestoreSeeder.
  static const List<Company> samples = [
    Company(
      countryId: 'egypt',
      id: 'nile-horizon',
      name: 'Nile Horizon Tours',
      tagline: 'Classic Egypt, from Cairo to Aswan.',
      specialties: 'Nile cruises · Temples',
      color: 0xFF123F46,
      trips: [
        Trip(title: 'Luxor & Aswan Nile Cruise', destination: 'Luxor → Aswan', days: 4, price: 14500),
        Trip(title: 'Pyramids & Museum Day', destination: 'Giza', days: 1, price: 1800),
        Trip(title: 'Abu Simbel Sunrise', destination: 'Aswan', days: 1, price: 3200),
      ],
    ),
    Company(
      countryId: 'egypt',
      id: 'red-sea-explorers',
      name: 'Red Sea Explorers',
      tagline: 'Reefs, boats and beach days.',
      specialties: 'Snorkeling · Diving',
      color: 0xFF1F6F8B,
      trips: [
        Trip(title: 'Ras Mohammed Snorkel Trip', destination: 'Sharm El Sheikh', days: 1, price: 2100),
        Trip(title: 'Blue Hole Dive Day', destination: 'Dahab', days: 1, price: 2600),
        Trip(title: 'Giftun Island Escape', destination: 'Hurghada', days: 2, price: 5400),
      ],
    ),
    Company(
      countryId: 'egypt',
      id: 'desert-trails',
      name: 'Desert Trails',
      tagline: 'Camping under the stars.',
      specialties: 'Safari · Camping',
      color: 0xFFB07A3B,
      trips: [
        Trip(title: 'White Desert Overnight', destination: 'Farafra', days: 2, price: 6800),
        Trip(title: 'Siwa Oasis Retreat', destination: 'Siwa', days: 3, price: 9200),
        Trip(title: 'Fayoum Sand Dunes', destination: 'Fayoum', days: 1, price: 1500),
      ],
    ),
    Company(
      countryId: 'egypt',
      id: 'cairo-walks',
      name: 'Cairo Walks',
      tagline: 'Small groups, local guides.',
      specialties: 'Walking tours · Food',
      color: 0xFF7A4E6E,
      trips: [
        Trip(title: 'Old Cairo Food Walk', destination: 'Cairo', days: 1, price: 950),
        Trip(title: 'Islamic Cairo by Night', destination: 'Cairo', days: 1, price: 1100),
        Trip(title: 'Alexandria Day Trip', destination: 'Alexandria', days: 1, price: 2300),
      ],
    ),
    Company(
      countryId: 'turkey',
      id: 'bosphorus-journeys',
      name: 'Bosphorus Journeys',
      tagline: 'Istanbul by land and by sea.',
      specialties: 'City tours · Cruises',
      color: 0xFF1F5C7A,
      trips: [
        Trip(title: 'Bosphorus Sunset Cruise', destination: 'Istanbul', days: 1, price: 1200),
        Trip(title: 'Old City & Hagia Sophia', destination: 'Istanbul', days: 1, price: 950),
        Trip(title: 'Istanbul Food Tour', destination: 'Istanbul', days: 1, price: 1600),
      ],
    ),
    Company(
      countryId: 'turkey',
      id: 'anatolia-balloons',
      name: 'Anatolia Balloon Co.',
      tagline: 'Sunrise flights and valley hikes.',
      specialties: 'Balloons · Nature',
      color: 0xFFB0623B,
      trips: [
        Trip(title: 'Cappadocia Balloon Flight', destination: 'Cappadocia', days: 1, price: 7500),
        Trip(title: 'Cappadocia Weekend', destination: 'Cappadocia', days: 2, price: 9800),
        Trip(title: 'Pamukkale Day Trip', destination: 'Denizli', days: 1, price: 3200),
      ],
    ),
    Company(
      countryId: 'france',
      id: 'paris-petit-tours',
      name: 'Paris Petit Tours',
      tagline: 'Small groups, big Paris moments.',
      specialties: 'Museums · Walks',
      color: 0xFF2E4A8C,
      trips: [
        Trip(title: 'Seine River Cruise', destination: 'Paris', days: 1, price: 25),
        Trip(title: 'Louvre Guided Visit', destination: 'Paris', days: 1, price: 69),
        Trip(title: 'Montmartre Walk', destination: 'Paris', days: 1, price: 35),
      ],
    ),
    Company(
      countryId: 'france',
      id: 'alpes-et-cote',
      name: 'Alpes & Côte',
      tagline: 'From the mountains to the Riviera.',
      specialties: 'Day trips · Alps',
      color: 0xFF3E7A5C,
      trips: [
        Trip(title: 'Mont-Saint-Michel Day Trip', destination: 'Normandy', days: 1, price: 129),
        Trip(title: 'Chamonix & Mont Blanc', destination: 'Chamonix', days: 2, price: 349),
        Trip(title: 'Nice & Monaco', destination: 'Riviera', days: 1, price: 89),
      ],
    ),
    Company(
      countryId: 'saudi',
      id: 'alula-horizons',
      name: 'AlUla Horizons',
      tagline: 'Ancient sites and desert nights.',
      specialties: 'Heritage · Desert',
      color: 0xFF9A6B35,
      trips: [
        Trip(title: 'Hegra Guided Tour', destination: 'AlUla', days: 1, price: 395),
        Trip(title: 'AlUla Discovery', destination: 'AlUla', days: 3, price: 2900),
        Trip(title: 'Elephant Rock Sunset', destination: 'AlUla', days: 1, price: 180),
      ],
    ),
    Company(
      countryId: 'saudi',
      id: 'najd-adventures',
      name: 'Najd Adventures',
      tagline: 'Hikes and heritage around Riyadh.',
      specialties: 'Hiking · Culture',
      color: 0xFF5A4E7A,
      trips: [
        Trip(title: 'Edge of the World Hike', destination: 'Riyadh', days: 1, price: 450),
        Trip(title: 'Diriyah by Night', destination: 'Riyadh', days: 1, price: 220),
        Trip(title: 'Al-Balad Walking Tour', destination: 'Jeddah', days: 1, price: 150),
      ],
    ),
  ];

  @override
  Future<List<Company>> getCompanies(String countryId) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    return samples.where((c) => c.countryId == countryId).toList();
  }
}
