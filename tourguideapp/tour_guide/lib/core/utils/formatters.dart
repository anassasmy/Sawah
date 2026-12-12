/// Small text helpers shared by several screens.
class Formatters {
  Formatters._();

  /// (12500, 'EGP') -> "12,500 EGP"
  static String money(int amount, String currency) {
    final digits = amount.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return '$buffer $currency';
  }

  /// Ticket text: null -> "Price on site", 0 -> "Free entry", 700 -> "700 EGP"
  static String ticket(int? price, String currency) {
    if (price == null) return 'Price on site';
    if (price == 0) return 'Free entry';
    return money(price, currency);
  }

  /// 3.0 -> "3 h", 2.5 -> "2.5 h"
  static String hours(double value) {
    final text = value == value.roundToDouble() ? value.toInt().toString() : value.toStringAsFixed(1);
    return '$text h';
  }

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static const List<String> _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  /// 2026-12-12 -> "Sat 12 Dec". Used on the day headers of the plan.
  static String dayDate(DateTime date) =>
      '${_weekdays[date.weekday - 1]} ${date.day} ${_months[date.month - 1]}';

  /// 2026-12-12 -> "12 Dec 2026". Used on the trip start date.
  static String fullDate(DateTime date) =>
      '${date.day} ${_months[date.month - 1]} ${date.year}';

  /// "nour.ahmed@mail.com" -> "Nour"
  static String firstNameFromEmail(String? email) {
    final name = (email ?? '').split('@').first.split(RegExp(r'[._\-0-9]')).first;
    if (name.isEmpty) return 'Traveler';
    return name[0].toUpperCase() + name.substring(1);
  }
}

/// Shown under prices: they are averages to help plan, not fixed fees.
const String kEstimatedPriceNote =
    'Estimated average price for reference only, to help you plan your expected expenses.';
