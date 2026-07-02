/// Contract for starting/stopping the 60-second background GPS capture.
/// The ViewModel depends on this abstract type, not on
/// [BackgroundLocationTrackingService] or the `flutter_background_service`
/// package directly.
abstract class LocationTrackingService {
  /// Registers the background isolate entry point. Call once, at app start.
  Future<void> initialize();

  Future<void> start();

  Future<void> stop();

  Future<bool> isRunning();
}
