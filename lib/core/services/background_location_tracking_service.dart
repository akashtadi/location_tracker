import 'dart:async';
import 'dart:ui';

import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:geolocator/geolocator.dart';

import '../../data/datasources/location_database.dart';
import '../../data/models/location_record.dart';
import '../../data/repositories/location_repository_impl.dart';
import 'location_tracking_service.dart';

/// How often a GPS fix is captured while tracking is active.
const Duration kTrackingInterval = Duration(seconds: 60);

/// Concrete implementation using `flutter_background_service` to run a real
/// Android **foreground service** (not `WorkManager`, whose minimum interval
/// is 15 minutes and can't satisfy the 60-second requirement). A foreground
/// service is what lets tracking survive the app being minimized, the screen
/// locked, and — because Android won't kill a foreground service just for
/// having its task swiped away — a force-kill from recents too (subject to
/// the device's OEM battery-saver settings, which the user must exempt this
/// app from; that one part is outside what any app can control).
///
/// On iOS this runs in "best effort" mode: Apple's background execution
/// model does not allow any app to resume after the user force-quits it,
/// regardless of implementation, so the 60s loop only continues while the
/// app is backgrounded/locked, not force-killed.
class BackgroundLocationTrackingService implements LocationTrackingService {
  final FlutterBackgroundService _service = FlutterBackgroundService();

  @override
  Future<void> initialize() async {
    await _service.configure(
      androidConfiguration: AndroidConfiguration(
        onStart: _onServiceStart,
        autoStart: false,
        isForegroundMode: true,
        // Deliberately not passing a custom notificationChannelId: the
        // plugin only auto-creates the notification channel when this is
        // left null. A custom channel requires the app to create that
        // channel natively first — skipping that caused the service to
        // crash with CannotPostForegroundServiceNotificationException on
        // startForeground().
        initialNotificationTitle: 'Location Tracker',
        initialNotificationContent: 'Tracking your location every 60 seconds',
        foregroundServiceNotificationId: 888,
        foregroundServiceTypes: [AndroidForegroundType.location],
      ),
      iosConfiguration: IosConfiguration(
        autoStart: false,
        onForeground: _onServiceStart,
        onBackground: _onIosBackground,
      ),
    );
  }

  @override
  Future<void> start() async {
    await _service.startService();
  }

  @override
  Future<void> stop() async {
    _service.invoke('stopService');
  }

  @override
  Future<bool> isRunning() {
    return _service.isRunning();
  }
}

/// Runs in a separate isolate/engine from the UI, so plugins must be
/// re-registered here via [DartPluginRegistrant] before geolocator or
/// sqflite can be used.
@pragma('vm:entry-point')
void _onServiceStart(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();

  if (service is AndroidServiceInstance) {
    service.on('stopService').listen((event) => service.stopSelf());
  }

  final repository = LocationRepositoryImpl(LocationDatabase.instance);

  Future<void> captureLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      await repository.saveLocation(
        LocationRecord(
          latitude: position.latitude,
          longitude: position.longitude,
          timestamp: DateTime.now(),
          accuracy: position.accuracy,
        ),
      );

      // Silently refresh the ongoing notification's content — same
      // notification, no sound/vibration — so it shows the battery
      // percentage alongside the latest fix while backgrounded/locked.
      if (service is AndroidServiceInstance) {
        final battery = await repository.getCachedBatteryLevel();
        final batteryText = battery == null ? '--' : '$battery%';
        await service.setForegroundNotificationInfo(
          title: 'Location Tracker · Battery $batteryText',
          content:
              'Lat ${position.latitude.toStringAsFixed(4)}, '
              'Lng ${position.longitude.toStringAsFixed(4)}',
        );
      }
    } catch (_) {
      // Transient GPS/permission errors are skipped; the next tick retries.
    }
  }

  await captureLocation();
  Timer.periodic(kTrackingInterval, (_) => captureLocation());
}

@pragma('vm:entry-point')
Future<bool> _onIosBackground(ServiceInstance service) async {
  DartPluginRegistrant.ensureInitialized();
  return true;
}
