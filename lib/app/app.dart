import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../constants/app_colors.dart';
import '../constants/app_strings.dart';
import '../core/services/background_location_tracking_service.dart';
import '../core/services/native_battery_service.dart';
import '../data/datasources/location_database.dart';
import '../data/repositories/location_repository_impl.dart';
import '../viewmodels/home_view_model.dart';
import '../views/screens/home_screen.dart';

/// Composition root: the only place concrete implementations
/// (SQLite repository, native battery channel, background tracking
/// service) are created and wired into [HomeViewModel]'s abstract-typed
/// constructor. Every other layer only ever sees the abstractions.
class LocationTrackerApp extends StatelessWidget {
  const LocationTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      builder: (context, child) {
        return ChangeNotifierProvider(
          create: (_) => HomeViewModel(
            locationRepository: LocationRepositoryImpl(
              LocationDatabase.instance,
            ),
            batteryService: NativeBatteryService(),
            trackingService: BackgroundLocationTrackingService(),
          ),
          child: MaterialApp(
            title: AppStrings.appTitle,
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              scaffoldBackgroundColor: AppColors.background,
              colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
            ),
            home: const HomeScreen(),
          ),
        );
      },
    );
  }
}
