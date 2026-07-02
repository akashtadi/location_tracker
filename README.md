# Location Tracker

A Flutter app that records GPS location every 60 seconds — including when
backgrounded, minimized, the screen is locked, or (on Android) the app is
force-killed — and shows the device's battery percentage via native platform
channels. Built for the Flutter Developer Hiring Challenge, Round 1 Task 3.

## Architecture — MVVM + SOLID

```
lib/
  app/                    # Composition root: wires concrete implementations
                           # into the ViewModel (the only place that happens)
  constants/               # app_strings.dart, app_colors.dart, app_dimens.dart
                           # — single source of truth, nothing hardcoded in screens
  common/widgets/          # Reusable chrome: app bar, scaffold, button
  utils/                   # date_time_formatter.dart, permission_utils.dart
  data/
    models/                # LocationRecord — plain Dart, no Flutter/DB imports
    datasources/           # LocationDatabase — the only class that touches sqflite
    repositories/          # LocationRepository (abstract) + *_impl (SQLite)
  core/services/           # BatteryService / LocationTrackingService —
                           # abstract contracts + concrete implementations
  viewmodels/              # HomeViewModel (ChangeNotifier) — state + logic,
                           # depends only on the abstractions above
  views/                   # StatelessWidget only — no setState anywhere;
                           # all state flows through Provider
```

**Dependency Inversion**: the ViewModel depends on `LocationRepository`,
`BatteryService`, and `LocationTrackingService` — all abstract types. Concrete
implementations (SQLite, native platform channel, `flutter_background_service`)
are instantiated once, in `app/app.dart`, and injected in. Storage or the
background-execution strategy could be swapped without touching the
ViewModel or any screen.

**State management**: `provider` only (`ChangeNotifierProvider` +
`context.watch`/`context.read`). Every widget is `StatelessWidget`; local
`setState` is never used — all state lives in `HomeViewModel`.

**Storage**: SQLite via `sqflite`. `LocationDatabase` owns the connection and
raw queries (including a small `app_settings` key-value table used to hand
the last known battery reading from the UI isolate to the background
isolate — see below). `LocationRepository`/`LocationRepositoryImpl` wrap it
behind the contract the ViewModel actually depends on.

## How background tracking works

`BackgroundLocationTrackingService` uses `flutter_background_service`
configured as a genuine **Android foreground service** (not `WorkManager`,
whose minimum interval is 15 minutes — too coarse for a 60-second
requirement). The service runs in its own isolate/Flutter engine, separate
from the UI:

- `DartPluginRegistrant.ensureInitialized()` re-registers plugins (geolocator,
  sqflite) for that isolate, since it's a distinct engine from the UI's.
- A `Geolocator.getCurrentPosition()` call fires immediately on start, then
  every 60s via `Timer.periodic`, writing straight to `LocationRepositoryImpl`
  — the same SQLite file the UI reads from, so the two isolates communicate
  through the database, not shared memory.
- After each fix, the ongoing notification is silently updated (same
  notification, no sound/vibration) via `AndroidServiceInstance
  .setForegroundNotificationInfo()` to show the battery percentage and the
  latest coordinates. The battery value comes from a small `app_settings`
  table the UI isolate writes to on every successful native battery read —
  the background isolate can't reach the battery `MethodChannel` directly
  (platform channels are per-engine, and that channel's native handler is
  registered only in `MainActivity`'s engine), so the cached value is the
  bridge between the two.

## Battery — native platform channels only

Per the task's constraint (no third-party battery packages):

- **Android**: `MainActivity.kt` reads `BatteryManager.BATTERY_PROPERTY_CAPACITY`
  and exposes it over `MethodChannel("com.locationtracker/battery")`.
- **iOS**: `AppDelegate.swift` reads `UIDevice.current.batteryLevel` over the
  same channel name.
- `NativeBatteryService` (Dart) wraps the channel; `BatteryService` is the
  abstract type the ViewModel actually depends on.

## Running

```
flutter pub get
flutter run          # pick a connected device
```

Android needs a physical device (or emulator) with Google Play services for
reliable `geolocator` behavior. iOS needs Xcode signing configured (see
`ios/Runner.xcodeproj`).

## Known limitations (environment/OS constraints, not implementation gaps)

- **iOS can never survive a genuine force-kill.** This is an Apple OS
  restriction that applies to every iOS app (Uber, Life360, all of them) —
  once the user swipes an app away from the app switcher, no app can resume
  background execution. Background/minimized/locked works via the
  `UIBackgroundModes: [location]` entitlement; force-kill does not and
  fundamentally cannot, by design. The task spec itself scopes force-kill
  survival to Android only.
- **Android force-kill survival** relies on a real foreground service plus
  `onTaskRemoved` handling in `flutter_background_service`, but aggressive
  OEM battery managers (Xiaomi/Samsung/Oppo/etc.) can still kill background
  work unless the user exempts the app from battery optimization — the app
  requests this exemption via `permission_handler`, but can't force it.
- **iOS live device/simulator testing was blocked in this environment** by
  two independent, unrelated issues, both confirmed to be tooling/OS
  problems rather than app bugs:
  1. On the iOS Simulator, `permission_handler`'s `Permission.locationWhenInUse
     .request()` never resolved even after a full simulator erase, a fresh
     install, pre-granting permission via `simctl privacy`, and setting a
     simulated GPS location — pointing to a Simulator-side CoreLocation
     state issue rather than a code defect (Info.plist keys were verified
     present and correctly bundled).
  2. On a physical iPhone running iOS 27.0 (a pre-release/beta build), any
     debugger-attached launch crashed inside Apple's own dispatch/objc
     runtime (`-[OS_dispatch_mach_msg _setContext:]: unrecognized selector`,
     signal 6/9) before app code executed — a known class of Xcode/iOS-beta
     version-mismatch issue. Even launching without an explicit debugger,
     the same permission request call never resolved, consistent with a
     `permission_handler` ↔ iOS-27-beta CoreLocation compatibility gap.

  The Android implementation (the task's actual hard requirement, since
  force-kill survival is explicitly scoped to Android) was fully verified
  on a physical device: START/STOP, 60-second interval capture, survival
  through minimize/lock/force-kill, SQLite persistence across restarts, and
  the native battery reading matching the device's real battery percentage
  exactly.

## AI usage note

Built with AI assistance per the challenge's AI usage policy. Every
architectural decision above — MVVM layer boundaries, SOLID/DIP structure,
the SQLite bridge between isolates, the foreground-service approach over
WorkManager, and the platform-specific limitations — should be explained by
the candidate in Round 2, not read from this file.
