import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_services.dart';
import 'socket_service.dart';

class AlarmConfig {
  AlarmConfig._();

  static const String soundAsset = 'sounds/alarm_beep.mp3';

  static const Duration cooldown = Duration(minutes: 5);

  static const Duration holdToConfirm = Duration(seconds: 2);

  static const String societyScope = 'SOCIETY';
}

class SocietyAlarm {
  const SocietyAlarm({
    required this.id,
    this.societyId,
    this.flat,
    this.message,
    this.raisedById,
    this.raisedByName,
  });

  factory SocietyAlarm.fromEvent(RealtimeEvent event) {
    final d = event.data;
    String? str(dynamic v) => v is String && v.trim().isNotEmpty ? v : null;
    return SocietyAlarm(
      id: str(d['id']) ?? '${DateTime.now().millisecondsSinceEpoch}',
      societyId: str(d['societyId']),
      flat: str(d['flat'] ?? d['flatLabel']),
      message: str(d['message']),
      raisedById: str(d['raisedById'] ?? d['userId']),
      raisedByName: str(d['raisedByName'] ?? d['name']),
    );
  }

  final String id;
  final String? societyId;
  final String? flat;
  final String? message;
  final String? raisedById;
  final String? raisedByName;
}

class AlarmService extends ChangeNotifier {
  AlarmService._();
  static final AlarmService instance = AlarmService._();

  static const _kLastRaised = 'alarm.lastRaisedAt';

  DateTime? _lastRaisedAt;
  bool _loaded = false;
  bool _sending = false;
  final AudioPlayer _player = AudioPlayer();
  final Set<String> _seen = <String>{};

  bool get isSending => _sending;

  Duration get cooldownRemaining {
    final last = _lastRaisedAt;
    if (last == null) return Duration.zero;
    final left = AlarmConfig.cooldown - DateTime.now().difference(last);
    return left.isNegative ? Duration.zero : left;
  }

  bool get canRaise => !_sending && cooldownRemaining == Duration.zero;

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final ms = prefs.getInt(_kLastRaised);
      if (ms != null) {
        _lastRaisedAt = DateTime.fromMillisecondsSinceEpoch(ms);
      }
    } catch (_) {
    }
    notifyListeners();
  }

  Future<void> raise({String? flatLabel, String? message}) async {
    await load();
    if (!canRaise) {
      throw StateError('An alarm was raised recently. Please wait.');
    }
    _sending = true;
    notifyListeners();
    try {
      await AppServices.instance.resident.raiseSocietyAlarm(
        flatLabel: flatLabel,
        message: message,
      );
      _lastRaisedAt = DateTime.now();
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt(_kLastRaised, _lastRaisedAt!.millisecondsSinceEpoch);
      } catch (_) {
      }
    } finally {
      _sending = false;
      notifyListeners();
    }
  }

  void Function() listen(void Function(SocietyAlarm alarm) onAlarm) {
    void handle(RealtimeEvent event) {
      if (event.data['scope'] != AlarmConfig.societyScope) return;
      final alarm = SocietyAlarm.fromEvent(event);

      final session = AppServices.instance.session;
      if (alarm.societyId != null &&
          alarm.societyId != session.activeSocietyId) {
        return;
      }
      if (alarm.raisedById != null && alarm.raisedById == session.user?.id) {
        return;
      }
      if (!_seen.add(alarm.id)) return;
      if (_seen.length > 50) _seen.remove(_seen.first);

      onAlarm(alarm);
    }

    final socket = AppServices.instance.socket;
    final cancels = <void Function()>[
      socket.on(Events.emergencyAlert, handle),
      socket.on('emergency:panic', handle),
    ];
    return () {
      for (final c in cancels) {
        c();
      }
    };
  }

  Future<void> playAlert() async {
    unawaited(HapticFeedback.heavyImpact());
    try {
      await rootBundle.load('assets/${AlarmConfig.soundAsset}');
    } catch (_) {
      unawaited(SystemSound.play(SystemSoundType.alert));
      return;
    }
    try {
      await _player.stop();
      await _player.play(AssetSource(AlarmConfig.soundAsset));
    } catch (e) {
      debugPrint('Alarm sound failed, using system alert: $e');
      unawaited(SystemSound.play(SystemSoundType.alert));
    }
  }

  Future<void> stopAlert() async {
    try {
      await _player.stop();
    } catch (_) {}
  }
}
