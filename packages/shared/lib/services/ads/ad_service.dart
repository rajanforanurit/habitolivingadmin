import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';

class AdService {
  AdService._();
  static final AdService instance = AdService._();

  Future<bool>? _init;

  Future<bool> ensureInitialised() {
    return _init ??= _initialise();
  }

  Future<bool> _initialise() async {
    if (!AdConfig.supported) return false;
    try {
      await MobileAds.instance.initialize();
      return true;
    } catch (e) {
      debugPrint('MobileAds init failed (ads disabled): $e');
      return false;
    }
  }

  AdRequest request() => const AdRequest(keywords: AdConfig.keywords);
}
