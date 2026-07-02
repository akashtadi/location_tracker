import '../datasources/location_database.dart';
import '../models/location_record.dart';
import 'location_repository.dart';

/// Concrete implementation backed by SQLite. Thin on purpose — it just
/// forwards to [LocationDatabase]; the contract lives in [LocationRepository]
/// so callers never depend on this class directly.
class LocationRepositoryImpl implements LocationRepository {
  LocationRepositoryImpl(this._database);

  final LocationDatabase _database;

  @override
  Future<void> saveLocation(LocationRecord record) {
    return _database.insert(record);
  }

  @override
  Future<List<LocationRecord>> getAllLocations() {
    return _database.getAll();
  }

  @override
  Future<void> clearAllLocations() {
    return _database.clear();
  }

  @override
  Future<void> cacheBatteryLevel(int level) {
    return _database.setSetting(
      LocationDatabase.batteryLevelKey,
      level.toString(),
    );
  }

  @override
  Future<int?> getCachedBatteryLevel() async {
    final value = await _database.getSetting(LocationDatabase.batteryLevelKey);
    return value == null ? null : int.tryParse(value);
  }
}
