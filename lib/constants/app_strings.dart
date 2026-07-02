/// Single source of truth for every user-facing string in the app.
/// Screens must never hardcode text — they read from here so copy changes
/// happen in one place.
class AppStrings {
  AppStrings._();

  static const String appTitle = 'Location Tracker';
  static const String homeTitle = 'Location Tracker';

  static const String startButton = 'START';
  static const String stopButton = 'STOP';

  static const String trackingActive = 'Tracking active';
  static const String trackingStopped = 'Tracking stopped';

  static const String batteryLabel = 'Battery';

  static const String recordedLocationsTitle = 'Recorded Locations';
  static const String noLocationsYet =
      'No locations recorded yet.\nTap START to begin tracking.';

  static const String latitudeLabel = 'Lat';
  static const String longitudeLabel = 'Lng';
  static const String accuracyLabel = 'Accuracy';

  static const String locationPermissionDeniedTitle =
      'Location permission required';
  static const String locationPermissionDeniedMessage =
      'This app needs location access, including "Always" access, to track '
      'your position in the background. Please enable it in Settings.';
  static const String openSettings = 'Open Settings';
  static const String cancel = 'Cancel';
}
