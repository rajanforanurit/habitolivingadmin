library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

const String _updateRepo = String.fromEnvironment(
  'UPDATE_REPO',
  defaultValue: 'rajanforanurit/habitoliving',
);

const String _githubToken = String.fromEnvironment('GITHUB_UPDATE_TOKEN');

Map<String, String> get _githubHeaders => {
  'Accept': 'application/vnd.github+json',
  if (_githubToken.isNotEmpty) 'Authorization': 'Bearer $_githubToken',
};

class UpdateInfo {
  const UpdateInfo({
    required this.version,
    required this.downloadUrl,
    required this.releaseNotes,
  });

  final String version;

  final String downloadUrl;

  final String releaseNotes;
}

enum UpdateStatus { idle, checking, available, downloading, readyToInstall, error }

class UpdateService extends ChangeNotifier {
  UpdateService._();
  static final UpdateService instance = UpdateService._();

  UpdateStatus _status = UpdateStatus.idle;
  UpdateStatus get status => _status;

  UpdateInfo? _info;
  UpdateInfo? get info => _info;

  String? _error;
  String? get error => _error;

  String? _apkPath;
  String? get apkPath => _apkPath;

  DateTime? _lastChecked;

  static const Duration checkInterval = Duration(hours: 6);

  bool _initialised = false;

  Future<void> init() async {
    if (_initialised) return;
    _initialised = true;
    _installed = await _readInstalledVersion();
  }

  String? _installed;
  String? get installedVersion => _installed;

  Future<String?> _readInstalledVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return info.version;
    } catch (e) {
      debugPrint('UpdateService: cannot read installed version: $e');
      return null;
    }
  }

  static bool isNewer(String current, String candidate) {
    List<int>? a;
    List<int>? b;
    try {
      a = current.split('.').map(int.parse).toList();
      b = candidate.split('.').map(int.parse).toList();
    } catch (_) {
      return false;
    }
    final len = a.length > b.length ? a.length : b.length;
    for (var i = 0; i < len; i++) {
      final x = i < a.length ? a[i] : 0;
      final y = i < b.length ? b[i] : 0;
      if (x != y) return y > x;
    }
    return false;
  }

  Future<UpdateInfo?> check() async {
    if (_status == UpdateStatus.downloading) return _info;
    if (_lastChecked != null &&
        DateTime.now().difference(_lastChecked!) < checkInterval &&
        _status == UpdateStatus.available) {
      return _info;
    }
    _status = UpdateStatus.checking;
    _error = null;
    notifyListeners();
    debugPrint('UpdateService: checking $_updateRepo (token: ${_githubToken.isNotEmpty})');
    try {
      final response = await http
          .get(
            Uri.parse(
              'https://api.github.com/repos/$_updateRepo/releases/latest',
            ),
            headers: _githubHeaders,
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw Exception('GitHub returned ${response.statusCode}');
      }
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final tag = json['tag_name'] as String? ?? '';
      final version = tag.replaceFirst(RegExp(r'^v'), '');
      final assets = (json['assets'] as List?) ?? const [];
      String? apkUrl;
      for (final a in assets) {
        final map = a as Map<String, dynamic>;
        final name = map['name'] as String? ?? '';
        if (name.toLowerCase().endsWith('.apk')) {
          apkUrl = map['browser_download_url'] as String?;
          break;
        }
      }
      if (version.isEmpty || apkUrl == null) {
        throw Exception('Latest release has no version or APK asset');
      }
      final installed = _installed ?? await _readInstalledVersion();
      _installed = installed;
      debugPrint('UpdateService: installed=$installed latest=$version newer=${installed != null && isNewer(installed, version)}');
      if (installed == null || !isNewer(installed, version)) {
        _status = UpdateStatus.idle;
        _info = null;
        _lastChecked = DateTime.now();
        notifyListeners();
        return null;
      }
      _info = UpdateInfo(
        version: version,
        downloadUrl: apkUrl,
        releaseNotes: (json['body'] as String?) ?? '',
      );
      _status = UpdateStatus.available;
      _lastChecked = DateTime.now();
      notifyListeners();
      return _info;
    } catch (e) {
      debugPrint('UpdateService: check failed: $e');
      _status = UpdateStatus.error;
      _error = 'Could not check for updates. Please try again later.';
      notifyListeners();
      return null;
    }
  }

  Future<bool> download() async {
    final info = _info;
    if (info == null) return false;
    _status = UpdateStatus.downloading;
    _error = null;
    notifyListeners();
    try {
      final dir = await getDownloadsDirectory();
      if (dir == null) throw Exception('No downloads directory');
      final file = File('${dir.path}/habito-${info.version}.apk');
      final response = await http
          .get(Uri.parse(info.downloadUrl), headers: _githubHeaders)
          .timeout(const Duration(minutes: 5));
      if (response.statusCode != 200) {
        throw Exception('Download failed (${response.statusCode})');
      }
      await file.writeAsBytes(response.bodyBytes, flush: true);
      _apkPath = file.path;
      _status = UpdateStatus.readyToInstall;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('UpdateService: download failed: $e');
      _status = UpdateStatus.error;
      _error = 'Download failed. Check your connection and try again.';
      notifyListeners();
      return false;
    }
  }

  void dismiss() {
    _status = UpdateStatus.idle;
    _error = null;
    notifyListeners();
  }
}
