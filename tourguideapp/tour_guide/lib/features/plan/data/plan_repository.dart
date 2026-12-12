import '../../../core/utils/json_read.dart';
import '../../hotels/data/hotel.dart';
import '../../places/data/place.dart';
import '../logic/plan_cubit.dart';

/// Saves the visit plan so it is still there after closing the app.
abstract class PlanRepository {
  /// The saved plan for [countryId], or null if there is none.
  Future<PlanState?> load(String countryId);

  Future<void> save(PlanState plan);
}

/// Test repository that keeps the plan in memory.
class MockPlanRepository implements PlanRepository {
  PlanState? _saved;

  @override
  Future<PlanState?> load(String countryId) async =>
      _saved?.countryId == countryId ? _saved : null;

  @override
  Future<void> save(PlanState plan) async => _saved = plan;
}

Map<String, dynamic> planToJson(PlanState plan) => {
      'countryId': plan.countryId,
      'days': plan.days,
      'startDate': plan.startDate?.toIso8601String(),
      'hotel': plan.hotel?.toJson(),
      'items': [
        for (final item in plan.items)
          {'day': item.day, 'note': item.note, 'place': item.place.toJson()},
      ],
    };

/// Reads a plan saved by this version or an older one. Missing fields get
/// sensible defaults, so a plan saved before notes and dates existed still opens.
PlanState planFromJson(Map<String, dynamic> json) {
  final hotel = json['hotel'];
  final startDate = DateTime.tryParse(JsonRead.text(json['startDate']));
  return PlanState(
    countryId: JsonRead.text(json['countryId']),
    days: JsonRead.integer(json['days'], fallback: 3).clamp(1, PlanState.maxDays).toInt(),
    startDate: startDate,
    hotel: hotel is Map ? Hotel.fromJson(Map<String, dynamic>.from(hotel)) : null,
    items: [
      for (final item in JsonRead.maps(json['items']))
        if (item['place'] is Map)
          PlanItem(
            day: JsonRead.integer(item['day'], fallback: 1).clamp(1, PlanState.maxDays).toInt(),
            note: JsonRead.text(item['note']),
            place: Place.fromJson(Map<String, dynamic>.from(item['place'] as Map)),
          ),
    ],
  );
}
