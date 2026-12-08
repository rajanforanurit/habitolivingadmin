import 'package:flutter/foundation.dart';

import '../models/json.dart';
import '../models/user.dart';
import 'api_client.dart';

enum AuthStatus { unknown, unauthenticated, authenticated }

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final ApiClient _api = ApiClient.instance;

  final ValueNotifier<AuthStatus> status = ValueNotifier<AuthStatus>(
    AuthStatus.unknown,
  );

  AuthIdentity? _identity;
  AuthIdentity? get identity => _identity;

  String? startupConnectivityError;

  Future<void> restoreSession() async {
    final hasTokens = await _api.restoreTokens();
    if (!hasTokens) {
      status.value = AuthStatus.unauthenticated;
      return;
    }
    try {
      _identity = await me();
      await _ensureSocietyContext();
      status.value = AuthStatus.authenticated;
    } on ApiNetworkException {
      startupConnectivityError = kNetworkErrorMessage;
      _identity = null;
      status.value = AuthStatus.unauthenticated;
    } on ApiException {
      await _api.clearTokens();
      _identity = null;
      startupConnectivityError = null;
      status.value = AuthStatus.unauthenticated;
    } catch (e) {
      debugPrint('Session restore failed (network): $e');
      startupConnectivityError = kNetworkErrorMessage;
      _identity = null;
      status.value = AuthStatus.unauthenticated;
    }
  }

  Future<AuthIdentity> refreshIdentity() async {
    final identity = await me();
    _identity = identity;
    await _ensureSocietyContext();
    return identity;
  }

  bool _ensuringSociety = false;

  Future<void> _ensureSocietyContext() async {
    if (_ensuringSociety) return;
    final identity = _identity;
    if (identity == null) return;
    if (identity.activeSocietyId != null) {
      debugPrint('Auto-switch: already has society ${identity.activeSocietyId}');
      return;
    }
    final active = identity.societies
        .where((s) => s.status == 'ACTIVE')
        .toList();
    if (active.isEmpty) {
      debugPrint('Auto-switch: no ACTIVE society for resident');
      return;
    }
    debugPrint('Auto-switch: switching to ${active.first.societyId} (${active.first.societyName})');
    _ensuringSociety = true;
    try {
      await switchSociety(active.first.societyId);
      debugPrint('Auto-switch: success, new token has society context');
    } catch (e) {
      debugPrint('Auto-switch failed: $e');
    } finally {
      _ensuringSociety = false;
    }
  }

  Future<void> loginWithPassword(
    String identifier,
    String password, {
    String? societyId,
  }) async {
    final data = await _api.post(
      '/auth/login',
      body: {
        'identifier': identifier,
        'password': password,
        if (societyId != null && societyId.isNotEmpty) 'societyId': societyId,
      },
      auth: false,
    );
    await _applyLoginResponse(data);
  }

  Future<OtpRequestResult> requestOtp(
    String mobile, {
    OtpPurpose purpose = OtpPurpose.login,
  }) async {
    final data = await _api.post(
      '/auth/otp/request',
      body: {'mobile': mobile, 'purpose': purpose.wire},
      auth: false,
    );
    final map = asMap(data);
    return OtpRequestResult(
      message: asString(map['message'], fallback: 'OTP sent.'),
      expiresInSeconds: asInt(map['expiresInSeconds']),
      devOtp: asStringOrNull(map['devOtp']),
    );
  }

  Future<void> loginWithOtp(
    String mobile,
    String otp, {
    String? societyId,
  }) async {
    final data = await _api.post(
      '/auth/login/otp',
      body: {
        'mobile': mobile,
        'otp': otp,
        if (societyId != null && societyId.isNotEmpty) 'societyId': societyId,
      },
      auth: false,
    );
    await _applyLoginResponse(data);
  }

  Future<void> register({
    required String name,
    required String mobile,
    required String password,
    required String otp,
    String? email,
  }) async {
    final data = await _api.post(
      '/auth/register',
      body: {
        'name': name,
        'mobile': mobile,
        'password': password,
        'otp': otp,
        if (email != null && email.isNotEmpty) 'email': email,
      },
      auth: false,
    );
    await _applyLoginResponse(data);
  }

  Future<OtpRequestResult> requestPasswordReset(String mobile) =>
      requestOtp(mobile, purpose: OtpPurpose.resetPassword);

  Future<void> resetPassword({
    required String mobile,
    required String otp,
    required String newPassword,
  }) async {
    await _api.post(
      '/auth/password/reset',
      body: {'mobile': mobile, 'otp': otp, 'newPassword': newPassword},
      auth: false,
    );
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _api.post(
      '/auth/password/change',
      body: {'currentPassword': currentPassword, 'newPassword': newPassword},
    );
  }

  Future<AuthIdentity> me() async {
    final data = await _api.get('/auth/me');
    return AuthIdentity.fromJson(reqMap(data, field: 'data'));
  }

  Future<void> switchSociety(String societyId) async {
    final data = await _api.post(
      '/auth/switch-society',
      body: {'societyId': societyId},
    );
    await _applyLoginResponse(data);
  }

  Future<void> logout() async {
    try {
      await _api.post(
        '/auth/logout',
        body: {'refreshToken': _api.refreshToken},
      );
    } on ApiException catch (e) {
      debugPrint('Logout call failed (continuing): $e');
    }
    await _api.clearTokens();
    _identity = null;
    status.value = AuthStatus.unauthenticated;
  }

  Future<List<SocietySearchResult>> searchSocieties(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];
    final data = await _api.get(
      '/auth/societies/search',
      query: {'q': trimmed},
    );
    return asMapList(
      data,
    ).map(SocietySearchResult.fromJson).toList(growable: false);
  }

  Future<void> _applyLoginResponse(dynamic data) async {
    final map = reqMap(data, field: 'data');
    final tokens = AuthTokens.fromJson(map);
    await _api.saveTokens(tokens);
    try {
      _identity = await me();
    } on ApiException {
      _identity = AuthIdentity.fromJson(map);
    }
    await _ensureSocietyContext();
    startupConnectivityError = null;
    status.value = AuthStatus.authenticated;
  }
}

enum OtpPurpose {
  register,
  login,
  resetPassword;

  String get wire => switch (this) {
    OtpPurpose.register => 'REGISTER',
    OtpPurpose.login => 'LOGIN',
    OtpPurpose.resetPassword => 'RESET_PASSWORD',
  };
}

class OtpRequestResult {
  const OtpRequestResult({
    required this.message,
    required this.expiresInSeconds,
    this.devOtp,
  });

  final String message;
  final int expiresInSeconds;

  final String? devOtp;

  bool get hasDevOtp => devOtp != null && devOtp!.isNotEmpty;
}

class SocietySearchResult {
  const SocietySearchResult({
    required this.id,
    required this.name,
    this.code,
    this.city,
    this.state,
    this.type,
    this.status,
  });

  factory SocietySearchResult.fromJson(Map<String, dynamic> json) {
    final address = asMapOrNull(json['address']);
    return SocietySearchResult(
      id: asString(json['id']),
      name: asString(json['name'], fallback: 'Society'),
      code: asStringOrNull(json['code']),
      city: asStringOrNull(at(address, 'city') ?? json['city']),
      state: asStringOrNull(at(address, 'state') ?? json['state']),
      type: asStringOrNull(json['type']) == null
          ? null
          : humanize(asString(json['type'])),
      status: asStringOrNull(json['status']) == null
          ? null
          : humanize(asString(json['status'])),
    );
  }

  final String id;
  final String name;
  final String? code;
  final String? city;
  final String? state;
  final String? type;
  final String? status;

  String? get location {
    final parts = [
      city,
      state,
    ].whereType<String>().where((p) => p.trim().isNotEmpty);
    return parts.isEmpty ? null : parts.join(', ');
  }
}
