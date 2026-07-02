/// Contract for reading the device battery percentage. The ViewModel
/// depends on this abstract type, not on [NativeBatteryService] or the
/// platform channel directly (Dependency Inversion).
abstract class BatteryService {
  /// Returns battery percentage 0-100, or -1 if unavailable
  /// (e.g. running on the iOS Simulator, which has no real battery).
  Future<int> getBatteryLevel();
}
