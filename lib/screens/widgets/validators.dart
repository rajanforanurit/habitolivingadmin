import 'package:habitoliving_shared/services/phone.dart';

class Validators {
  Validators._();

  static String? required(String? v, [int min = 2]) =>
      (v == null || v.trim().length < min) ? 'Required' : null;

  /// Indian mobile number: exactly 10 digits (see [IndianMobile]).
  static String? mobile(String? v) => IndianMobile.validate(v);

  static String? optionalMobile(String? v) => IndianMobile.validateOptional(v);

  static String? optionalEmail(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return null;
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t) ? null : 'Enter a valid email';
  }

  static String? password(String? v) {
    final t = v ?? '';
    if (t.length < 8) return 'At least 8 characters';
    if (t.length > 72) return 'At most 72 characters';
    if (!RegExp(r'[a-z]').hasMatch(t)) return 'Add a lowercase letter';
    if (!RegExp(r'[A-Z]').hasMatch(t)) return 'Add an uppercase letter';
    if (!RegExp(r'\d').hasMatch(t)) return 'Add a digit';
    return null;
  }
}
