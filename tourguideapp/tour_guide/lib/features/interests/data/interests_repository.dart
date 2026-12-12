/// One interest the user can pick on the Interests screen.
class Interest {
  const Interest({required this.id, required this.label, required this.emoji});

  final String id;
  final String label;
  final String emoji;
}

/// The 8 interests shown on the Interests screen.
const List<Interest> kInterests = [
  Interest(id: 'history', label: 'History & Culture', emoji: '🏛️'),
  Interest(id: 'adventure', label: 'Adventure & Outdoor', emoji: '⛰️'),
  Interest(id: 'food', label: 'Food & Dining', emoji: '🍜'),
  Interest(id: 'nightlife', label: 'Entertainment & Nightlife', emoji: '🎶'),
  Interest(id: 'art', label: 'Art & Lifestyle', emoji: '🎨'),
  Interest(id: 'wellness', label: 'Relaxation & Wellness', emoji: '🧘'),
  Interest(id: 'sports', label: 'Sports & Activities', emoji: '⚽'),
  Interest(id: 'family', label: 'Family & Social', emoji: '👨‍👩‍👧'),
];

/// Saves which interests the user picked.
/// [PrefsInterestsRepository] is the real one; [MockInterestsRepository] is for testing.
abstract class InterestsRepository {
  Future<Set<String>> load();

  Future<void> save(Set<String> ids);
}

/// Test repository that keeps the picked interests in memory.
class MockInterestsRepository implements InterestsRepository {
  Set<String> _saved = {};

  @override
  Future<Set<String>> load() async => {..._saved};

  @override
  Future<void> save(Set<String> ids) async => _saved = {...ids};
}
