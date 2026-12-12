import 'dart:convert';

import 'package:hive/hive.dart';

import '../logic/plan_cubit.dart';
import 'plan_repository.dart';

/// Saves the plan with Hive. Box "plan": key = "user id|country id", value = JSON string.
/// So each account keeps its own plan for each country.
class HivePlanRepository implements PlanRepository {
  HivePlanRepository(this._box, {required this.userId});

  static const String boxName = 'plan';

  final Box<String> _box;

  /// The logged-in user's id (Firebase uid).
  final String Function() userId;

  String _key(String countryId) => '${userId()}|$countryId';

  @override
  Future<PlanState?> load(String countryId) async {
    final text = _box.get(_key(countryId));
    if (text == null) return null;
    return planFromJson(jsonDecode(text) as Map<String, dynamic>);
  }

  @override
  Future<void> save(PlanState plan) async {
    if (plan.countryId.isEmpty) return;
    await _box.put(_key(plan.countryId), jsonEncode(planToJson(plan)));
  }
}
