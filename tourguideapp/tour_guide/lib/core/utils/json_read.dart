/// Helpers for reading JSON that may be missing a field or hold the wrong type.
///
/// Firestore documents are written by hand in the console, so a missing field
/// or a number saved as text is normal. One bad document should never crash a
/// whole list, so every model reads its fields through these.
class JsonRead {
  JsonRead._();

  static String text(Object? value, {String fallback = ''}) => value is String ? value : fallback;

  static int integer(Object? value, {int fallback = 0}) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  static double decimal(Object? value, {double fallback = 0}) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? fallback;
    return fallback;
  }

  /// null when the field is missing, so "price not known" stays different from 0 (free).
  static int? integerOrNull(Object? value) {
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static List<String> texts(Object? value) {
    if (value is List) return [for (final item in value) if (item is String) item];
    return const [];
  }

  static List<Map<String, dynamic>> maps(Object? value) {
    if (value is List) {
      return [for (final item in value) if (item is Map) Map<String, dynamic>.from(item)];
    }
    return const [];
  }

  static Map<String, dynamic> map(Object? value) {
    if (value is Map) return Map<String, dynamic>.from(value);
    return const {};
  }
}
