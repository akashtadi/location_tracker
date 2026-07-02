import 'package:flutter/services.dart';

import 'battery_service.dart';

/// Concrete implementation backed by the native platform channel
/// (Kotlin `BatteryManager` on Android, `UIDevice` on iOS — see
/// android/.../MainActivity.kt and ios/Runner/AppDelegate.swift).
class NativeBatteryService implements BatteryService {
  static const MethodChannel _channel = MethodChannel(
    'com.locationtracker/battery',
  );

  @override
  Future<int> getBatteryLevel() async {
    try {
      final level = await _channel.invokeMethod<int>('getBatteryLevel');
      return level ?? -1;
    } on PlatformException {
      return -1;
    }
  }
}
