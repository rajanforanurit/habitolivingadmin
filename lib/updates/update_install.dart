import 'package:flutter/services.dart';

class UpdateInstall {
  UpdateInstall._();

  static const MethodChannel _channel = MethodChannel(
    'com.anuritinnovation.habitoliving/updater',
  );

  static Future<bool> install(String path) async {
    try {
      final ok = await _channel.invokeMethod<bool>('installApk', {
        'path': path,
      });
      return ok ?? false;
    } on PlatformException {
      return false;
    }
  }
}
