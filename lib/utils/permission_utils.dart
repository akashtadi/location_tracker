import 'dart:io';

import 'package:permission_handler/permission_handler.dart';

/// Centralizes the runtime permission flow needed for background tracking.
/// Kept out of the ViewModel/UI so the multi-step Android permission dance
/// (foreground location -> background location -> notifications ->
/// battery-optimization exemption) lives in exactly one place.
class PermissionUtils {
  PermissionUtils._();

  /// Requests everything background tracking needs. Returns true only if
  /// the minimum required permission (foreground location) was granted;
  /// background location and battery-optimization exemption are requested
  /// best-effort since some OEMs restrict them further.
  static Future<bool> requestTrackingPermissions() async {
    final locationStatus = await Permission.locationWhenInUse.request();
    if (!locationStatus.isGranted) {
      return false;
    }

    await Permission.locationAlways.request();

    if (Platform.isAndroid) {
      await Permission.notification.request();
      await Permission.ignoreBatteryOptimizations.request();
    }

    return true;
  }

  static Future<bool> hasLocationPermission() async {
    final status = await Permission.locationWhenInUse.status;
    return status.isGranted;
  }

  static Future<void> openSettings() => openAppSettings();
}
