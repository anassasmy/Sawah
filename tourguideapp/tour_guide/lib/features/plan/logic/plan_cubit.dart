import 'package:flutter_bloc/flutter_bloc.dart';

import '../../hotels/data/hotel.dart';
import '../../places/data/place.dart';
import '../data/plan_repository.dart';

/// One place in the plan and the day it is on (1 = first day).
class PlanItem {
  const PlanItem({required this.place, required this.day, this.note = ''});

  final Place place;
  final int day;

  /// What the user wrote about this visit, e.g. "go early, closes at 4".
  /// Empty string when there is no note.
  final String note;

  PlanItem copyWith({int? day, String? note}) =>
      PlanItem(place: place, day: day ?? this.day, note: note ?? this.note);
}

/// What adding a place would change in the plan.
class PlanImpact {
  const PlanImpact({required this.day, required this.addsDay, required this.overLimit});

  /// The day the place would go on.
  final int day;

  /// True when there is no room left, so a new day (and hotel night) is added.
  final bool addsDay;

  /// True when the plan is already at the most days, so the day goes over the limit.
  final bool overLimit;
}

/// The user's visit plan: number of days, the places on each day, and the hotel.
class PlanState {
  const PlanState({
    this.countryId = '',
    this.days = 3,
    this.items = const [],
    this.hotel,
    this.startDate,
  });

  /// How many hours of visits fit in one day.
  static const double hoursPerDay = 8;
  static const int maxDays = 7;

  /// The country this plan is for.
  final String countryId;

  final int days;
  final List<PlanItem> items;
  final Hotel? hotel;

  /// First day of the trip. null until the user picks a date.
  final DateTime? startDate;

  bool contains(String placeId) => items.any((i) => i.place.id == placeId);

  PlanItem? itemOf(String placeId) {
    for (final item in items) {
      if (item.place.id == placeId) return item;
    }
    return null;
  }

  List<PlanItem> itemsForDay(int day) => items.where((i) => i.day == day).toList();

  double hoursForDay(int day) =>
      itemsForDay(day).fold(0.0, (sum, i) => sum + i.place.visitHours);

  double get totalHours => items.fold(0.0, (sum, i) => sum + i.place.visitHours);

  /// Tickets with a known price. See [hasUnknownTickets].
  int get ticketsCost => items.fold(0, (sum, i) => sum + (i.place.ticketPrice ?? 0));

  /// True when some places in the plan have no listed ticket price.
  bool get hasUnknownTickets => items.any((i) => i.place.ticketPrice == null);

  /// Nights in the hotel. A 3 day trip is 2 nights: you sleep between the days,
  /// not on the last one.
  int get nights => days <= 1 ? 0 : days - 1;

  int get hotelCost => (hotel?.pricePerNight ?? 0) * nights;

  int get totalCost => ticketsCost + hotelCost;

  /// The date of [day], or null when the trip has no start date yet.
  DateTime? dateOfDay(int day) {
    final start = startDate;
    if (start == null) return null;
    return DateTime(start.year, start.month, start.day).add(Duration(days: day - 1));
  }

  /// Works out where a place would go if the user added it.
  PlanImpact impactOf(Place place) {
    for (var day = 1; day <= days; day++) {
      if (hoursForDay(day) + place.visitHours <= hoursPerDay) {
        return PlanImpact(day: day, addsDay: false, overLimit: false);
      }
    }
    if (days < maxDays) return PlanImpact(day: days + 1, addsDay: true, overLimit: false);

    // No room and no more days: put it on the lightest day.
    var lightest = 1;
    for (var day = 2; day <= days; day++) {
      if (hoursForDay(day) < hoursForDay(lightest)) lightest = day;
    }
    return PlanImpact(day: lightest, addsDay: false, overLimit: true);
  }

  PlanState copyWith({
    int? days,
    List<PlanItem>? items,
    Hotel? hotel,
    bool clearHotel = false,
    DateTime? startDate,
    bool clearStartDate = false,
  }) {
    return PlanState(
      countryId: countryId,
      days: days ?? this.days,
      items: items ?? this.items,
      hotel: clearHotel ? null : (hotel ?? this.hotel),
      startDate: clearStartDate ? null : (startDate ?? this.startDate),
    );
  }
}

/// Builds the visit plan (Flutter Advanced - Session 3: Cubit).
/// Every change is saved right away with [PlanRepository] (Hive on the phone).
class PlanCubit extends Cubit<PlanState> {
  PlanCubit(this._repository) : super(const PlanState());

  final PlanRepository _repository;

  /// True while [load] is emitting. Opening a country must not save an empty
  /// plan over the one already on the phone.
  bool _loading = false;

  /// Forgets the plan in memory (another account logged in). Nothing is saved.
  void reset() {
    _loading = true;
    emit(const PlanState());
    _loading = false;
  }

  /// Opens the saved plan for this country, or starts a new one.
  Future<void> load(String countryId) async {
    _loading = true;
    try {
      final saved = await _repository.load(countryId);
      emit(saved ?? PlanState(countryId: countryId));
    } finally {
      _loading = false;
    }
  }

  @override
  void onChange(Change<PlanState> change) {
    super.onChange(change);
    if (_loading) return;
    _repository.save(change.nextState);
  }

  void setDays(int days) {
    final value = days < 1 ? 1 : (days > PlanState.maxDays ? PlanState.maxDays : days);
    // Places on removed days move to the new last day.
    final items = [
      for (final item in state.items)
        item.day > value ? item.copyWith(day: value) : item,
    ];
    emit(state.copyWith(days: value, items: items));
  }

  /// First day of the trip. Every day in the plan gets a date from it.
  void setStartDate(DateTime date) =>
      emit(state.copyWith(startDate: DateTime(date.year, date.month, date.day)));

  void clearStartDate() => emit(state.copyWith(clearStartDate: true));

  /// Adds a place on the first day with enough time (see [PlanState.impactOf]).
  void add(Place place) {
    if (state.contains(place.id)) return;
    final impact = state.impactOf(place);
    emit(state.copyWith(
      days: impact.addsDay ? impact.day : state.days,
      items: [...state.items, PlanItem(place: place, day: impact.day)],
    ));
  }

  /// Puts a place on the day the user picked (from the place details page).
  /// Loads that country's plan first, so a saved plan is never overwritten.
  /// If the place is already in the plan, it moves to [day].
  Future<void> addToDay(Place place, int day) async {
    if (state.countryId != place.countryId) await load(place.countryId);
    if (state.contains(place.id)) {
      moveTo(place.id, day);
      return;
    }
    emit(state.copyWith(
      days: day > state.days ? day : state.days,
      items: [...state.items, PlanItem(place: place, day: day)],
    ));
  }

  void remove(String placeId) {
    emit(state.copyWith(items: state.items.where((i) => i.place.id != placeId).toList()));
  }

  void moveTo(String placeId, int day) {
    emit(state.copyWith(items: [
      for (final item in state.items)
        item.place.id == placeId ? item.copyWith(day: day) : item,
    ]));
  }

  /// Writes (or clears) the note on one place in the plan.
  void setNote(String placeId, String note) {
    emit(state.copyWith(items: [
      for (final item in state.items)
        item.place.id == placeId ? item.copyWith(note: note) : item,
    ]));
  }

  /// Swaps two days, so the user can change the order of the trip.
  void swapDays(int a, int b) {
    if (a == b) return;
    emit(state.copyWith(items: [
      for (final item in state.items)
        item.day == a
            ? item.copyWith(day: b)
            : item.day == b
                ? item.copyWith(day: a)
                : item,
    ]));
  }

  void setHotel(Hotel hotel) => emit(state.copyWith(hotel: hotel));

  void removeHotel() => emit(state.copyWith(clearHotel: true));

  /// Starts an empty plan for the same country.
  void clear() => emit(PlanState(countryId: state.countryId, startDate: state.startDate));
}
