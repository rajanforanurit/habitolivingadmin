import 'package:intl/intl.dart';

class Fmt {
  Fmt._();

  static final _inr = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static final _inrPaise = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static String money(num? amount) {
    if (amount == null) return '—';
    if (amount == amount.roundToDouble()) return _inr.format(amount);
    return _inrPaise.format(amount);
  }

  static String amount(num? amount) {
    if (amount == null) return '—';
    return NumberFormat('#,##0', 'en_IN').format(amount.round());
  }

  static String moneyCompact(num? amount) {
    if (amount == null) return '—';
    final v = amount.toDouble();
    final abs = v.abs();
    if (abs >= 1e7) return '₹${(v / 1e7).toStringAsFixed(1)}Cr';
    if (abs >= 1e5) return '₹${(v / 1e5).toStringAsFixed(1)}L';
    if (abs >= 1e3) return '₹${(v / 1e3).toStringAsFixed(1)}k';
    return '₹${v.round()}';
  }

  static final _dayMonth = DateFormat('d MMM');
  static final _dayMonthYear = DateFormat('d MMM yyyy');
  static final _weekdayDayMonth = DateFormat('EEE, d MMM');
  static final _monthYear = DateFormat('MMM yyyy');
  static final _time = DateFormat('h:mm a');
  static final _dayMonthTime = DateFormat('d MMM, h:mm a');

  static String date(DateTime? value) {
    if (value == null) return '—';
    final now = DateTime.now();
    if (value.year == now.year) return _dayMonth.format(value);
    return _dayMonthYear.format(value);
  }

  static String dateFull(DateTime? value) =>
      value == null ? '—' : _dayMonthYear.format(value);

  static String weekdayDate(DateTime? value) =>
      value == null ? '—' : _weekdayDayMonth.format(value);

  static String monthYear(DateTime? value) =>
      value == null ? '—' : _monthYear.format(value);

  static String time(DateTime? value) =>
      value == null ? '—' : _time.format(value);

  static String dateTime(DateTime? value) =>
      value == null ? '—' : _dayMonthTime.format(value);

  static String relative(DateTime? value) {
    if (value == null) return '—';
    final now = DateTime.now();
    final diff = now.difference(value);
    if (diff.inSeconds < 45) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24 && now.day == value.day) {
      return '${diff.inHours}h ago';
    }
    if (now.day == value.day) return '${diff.inHours}h ago';
    final yesterday = now.subtract(const Duration(days: 1));
    if (value.year == yesterday.year &&
        value.month == yesterday.month &&
        value.day == yesterday.day) {
      return 'yesterday';
    }
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return date(value);
  }

  static String isoDay(DateTime? value) {
    if (value == null) return '';
    final m = value.month.toString().padLeft(2, '0');
    final d = value.day.toString().padLeft(2, '0');
    return '${value.year}-$m-$d';
  }

  static String phone(String? value) {
    if (value == null || value.trim().isEmpty) return '—';
    var digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length > 10 && digits.startsWith('91')) {
      digits = digits.substring(2);
    } else if (digits.length > 10 && digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    if (digits.length == 10) {
      return '+91 ${digits.substring(0, 5)} ${digits.substring(5)}';
    }
    return value;
  }

  static String plate(String? value) {
    if (value == null || value.trim().isEmpty) return '—';
    final cleaned = value.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
    if (cleaned.length >= 10) {
      return '${cleaned.substring(0, 2)} ${cleaned.substring(2, 5)} ${cleaned.substring(5, 8)} ${cleaned.substring(8)}';
    }
    return cleaned;
  }

  static String fileSize(int? bytes) {
    if (bytes == null || bytes <= 0) return '—';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  static String count(int value, String noun) =>
      value == 1 ? '1 $noun' : '$value ${noun}s';

  static String initials(String? name) {
    if (name == null || name.trim().isEmpty) return '?';
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }
}
