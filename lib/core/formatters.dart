import 'package:intl/intl.dart';

/// Utilitas format angka & tanggal.
class Fmt {
  static final NumberFormat _money = NumberFormat('#,##0.00');
  static final NumberFormat _moneyCompact = NumberFormat('#,##0.##');
  static final DateFormat _date = DateFormat('dd MMM yyyy', 'en_US');
  static final DateFormat _dateTime = DateFormat('dd MMM yyyy HH:mm', 'en_US');
  static final DateFormat _monthDay = DateFormat('dd MMM', 'en_US');
  static final DateFormat _isoDate = DateFormat('yyyy-MM-dd');
  static final DateFormat _monthTitle = DateFormat('MMMM yyyy', 'en_US');

  static String money(double? value, {String? symbol}) {
    if (value == null) return '-';
    final s = _money.format(value);
    return symbol == null ? s : '$symbol$s';
  }

  static String number(double? value) =>
      value == null ? '-' : _moneyCompact.format(value);

  static String signedMoney(double? value, {String? symbol}) {
    if (value == null) return '-';
    final prefix = value > 0 ? '+' : (value < 0 ? '' : '');
    return '$prefix${money(value, symbol: symbol)}';
  }

  static String percent(double? value, {int digits = 2}) {
    if (value == null) return '-';
    return '${value.toStringAsFixed(digits)}%';
  }

  static String ratio(double? value) =>
      value == null ? '-' : value.toStringAsFixed(2);

  static String date(DateTime? d) => d == null ? '-' : _date.format(d);
  static String dateTime(DateTime? d) =>
      d == null ? '-' : _dateTime.format(d);
  static String monthDay(DateTime d) => _monthDay.format(d);
  static String iso(DateTime d) => _isoDate.format(d);
  static String monthTitle(DateTime d) => _monthTitle.format(d);

  static DateTime? parseDate(String? s) =>
      (s == null || s.isEmpty) ? null : DateTime.tryParse(s);
}
