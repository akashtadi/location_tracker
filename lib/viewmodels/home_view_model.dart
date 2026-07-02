import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/services/battery_service.dart';
import '../core/services/location_tracking_service.dart';
import '../data/models/location_record.dart';
import '../data/repositories/location_repository.dart';
import '../utils/permission_utils.dart';

/// Holds all state for the home screen plus the logic to change it.
///
/// Depends only on abstract types — [LocationRepository], [BatteryService],
/// [LocationTrackingService] — never on concrete SQLite / platform-channel /
/// background-service classes. That's Dependency Inversion in practice: this
/// class doesn't know or care *how* persistence, battery reads, or
/// background tracking are implemented, only what they can do.
///
/// The View never mutates state directly — every screen/widget is
/// stateless and reacts to this ChangeNotifier via Provider.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel({
    required LocationRepository locationRepository,
    required BatteryService batteryService,
    required LocationTrackingService trackingService,
  }) : _locationRepository = locationRepository,
       _batteryService = batteryService,
       _trackingService = trackingService {
    _init();
  }

  final LocationRepository _locationRepository;
  final BatteryService _batteryService;
  final LocationTrackingService _trackingService;

  static const Duration _batteryRefreshInterval = Duration(seconds: 30);
  static const Duration _locationsRefreshInterval = Duration(seconds: 5);

  bool _isTracking = false;
  int _batteryLevel = -1;
  List<LocationRecord> _locations = <LocationRecord>[];
  bool _permissionDenied = false;

  Timer? _batteryTimer;
  Timer? _locationsRefreshTimer;

  bool get isTracking => _isTracking;
  int get batteryLevel => _batteryLevel;
  List<LocationRecord> get locations => List.unmodifiable(_locations);
  bool get permissionDenied => _permissionDenied;

  Future<void> _init() async {
    await _trackingService.initialize();
    _isTracking = await _trackingService.isRunning();
    await _refreshBattery();
    await _refreshLocations();

    _batteryTimer = Timer.periodic(
      _batteryRefreshInterval,
      (_) => _refreshBattery(),
    );
    if (_isTracking) {
      _startLocationsPolling();
    }
  }

  Future<void> start() async {
    final granted = await PermissionUtils.requestTrackingPermissions();
    if (!granted) {
      _permissionDenied = true;
      notifyListeners();
      return;
    }

    _permissionDenied = false;
    await _trackingService.start();
    _isTracking = true;
    _startLocationsPolling();
    notifyListeners();
  }

  Future<void> stop() async {
    await _trackingService.stop();
    _isTracking = false;
    _locationsRefreshTimer?.cancel();
    await _refreshLocations();
    notifyListeners();
  }

  /// The background isolate writes directly to the SQLite file, so the UI
  /// isolate has no in-memory signal when a new row lands — polling the
  /// repository is how the list view picks up new records while tracking.
  void _startLocationsPolling() {
    _locationsRefreshTimer?.cancel();
    _locationsRefreshTimer = Timer.periodic(
      _locationsRefreshInterval,
      (_) => _refreshLocations(),
    );
  }

  Future<void> _refreshBattery() async {
    _batteryLevel = await _batteryService.getBatteryLevel();
    if (_batteryLevel >= 0) {
      await _locationRepository.cacheBatteryLevel(_batteryLevel);
    }
    notifyListeners();
  }

  Future<void> _refreshLocations() async {
    _locations = await _locationRepository.getAllLocations();
    notifyListeners();
  }

  @override
  void dispose() {
    _batteryTimer?.cancel();
    _locationsRefreshTimer?.cancel();
    super.dispose();
  }
}
