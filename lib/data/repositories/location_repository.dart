import '../models/location_record.dart';

/// Contract the rest of the app depends on. The ViewModel calls this
/// abstract type — never [LocationDatabase] or [LocationRepositoryImpl]
/// directly. This is the Dependency Inversion piece of the architecture:
/// storage could be swapped (SQLite -> something else) without touching
/// the ViewModel or UI.
abstract class LocationRepository {
  Future<void> saveLocation(LocationRecord record);
  Future<List<LocationRecord>> getAllLocations();
  Future<void> clearAllLocations();

  /// Caches the last known battery reading so the background isolate can
  /// include it in the tracking notification without needing the
  /// UI-isolate-only battery platform channel.
  Future<void> cacheBatteryLevel(int level);
  Future<int?> getCachedBatteryLevel();
}
