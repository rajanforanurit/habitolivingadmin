import 'dart:async';

import '../../models/json.dart';
import '../../models/resident.dart';
import '../api_client.dart';

class FilesApi {
  FilesApi(this._api);
  final ApiClient _api;

  Future<String> upload({
    required List<int> bytes,
    required String fileName,
    required String purpose,
    String mimeType = 'application/octet-stream',
    String visibility = 'PRIVATE',
  }) async {
    final data = await _api.upload(
      '/files?purpose=${Uri.encodeQueryComponent(purpose)}&visibility=${Uri.encodeQueryComponent(visibility)}',
      bytes: bytes,
      fileName: fileName,
      mimeType: mimeType,
    );
    final map = asMap(data);
    final id = asStringOrNull(map['id'] ?? at(map['file'], 'id'));
    if (id == null) {
      throw ModelParseException('file', 'upload response had no id');
    }
    return id;
  }

  Future<List<int>> fetch(String fileId) => _api.fetchBytes('/files/$fileId');
}

class NotificationsApi {
  NotificationsApi(this._api);
  final ApiClient _api;

  Future<PageResult<AppNotification>> list({
    int page = 1,
    int limit = 20,
    bool unreadOnly = false,
  }) async {
    final data = await _api.get(
      '/notifications',
      query: {
        'page': '$page',
        'limit': '$limit',
        if (unreadOnly) 'unread': 'true',
      },
    );
    return PageResult.from(data, _api.lastMeta, AppNotification.fromJson);
  }

  Future<int> unreadCount() async {
    final data = await _api.get('/notifications/unread-count');
    return asInt(asMap(data)['count']);
  }

  Future<void> markRead(String id) async {
    await _api.post('/notifications/$id/read');
  }

  Future<int> markAllRead() async {
    final data = await _api.post('/notifications/read-all');
    return asInt(asMap(data)['updated']);
  }
}

class PushTokenApi {
  PushTokenApi(this._api);
  final ApiClient _api;

  Future<void> register({
    required String token,
    required String platform,
    String? deviceId,
    String? deviceName,
    // Firebase project that issued [token], and which app this is, so the
    // backend picks the matching service account (see PushService.appKind).
    String? fcmProjectId,
    String? app,
  }) async {
    await _api.post(
      '/user/push-tokens',
      body: {
        'token': token,
        'platform': platform,
        if (deviceId != null && deviceId.isNotEmpty) 'deviceId': deviceId,
        if (deviceName != null && deviceName.isNotEmpty)
          'deviceName': deviceName,
        if (fcmProjectId != null && fcmProjectId.isNotEmpty)
          'fcmProjectId': fcmProjectId,
        if (app != null && app.isNotEmpty) 'app': app,
      },
    );
  }

  Future<void> remove(String token) async {
    await _api.post('/user/push-tokens/remove', body: {'token': token});
  }

  Future<Map<String, dynamic>> health() async {
    final data = await _api.get('/user/push-tokens/health');
    return reqMap(data, field: 'pushHealth');
  }
}
