// Widget tests for pure-UI components only. HomeScreen itself depends on
// SQLite/geolocator/native battery platform channels through HomeViewModel,
// which need a real device/emulator to exercise meaningfully — that's
// covered by manual testing (see README), not here.

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:location_tracker/constants/app_strings.dart';
import 'package:location_tracker/views/widgets/tracking_control_button.dart';

Widget _wrap(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    builder: (context, _) => MaterialApp(home: Scaffold(body: child)),
  );
}

void main() {
  testWidgets('shows START and triggers onStart when not tracking', (
    tester,
  ) async {
    var startTapped = false;

    await tester.pumpWidget(
      _wrap(
        TrackingControlButton(
          isTracking: false,
          onStart: () => startTapped = true,
          onStop: () {},
        ),
      ),
    );

    expect(find.text(AppStrings.startButton), findsOneWidget);
    await tester.tap(find.byType(ElevatedButton));
    expect(startTapped, isTrue);
  });

  testWidgets('shows STOP and triggers onStop when tracking', (tester) async {
    var stopTapped = false;

    await tester.pumpWidget(
      _wrap(
        TrackingControlButton(
          isTracking: true,
          onStart: () {},
          onStop: () => stopTapped = true,
        ),
      ),
    );

    expect(find.text(AppStrings.stopButton), findsOneWidget);
    await tester.tap(find.byType(ElevatedButton));
    expect(stopTapped, isTrue);
  });
}
