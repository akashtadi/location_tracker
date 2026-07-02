import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Single source of truth for spacing, radius, font size and component
/// sizing. Built on flutter_screenutil (`.w`/`.h`/`.r`/`.sp`) so every value
/// scales consistently across device sizes instead of being a fixed pixel
/// number picked per-screen.
class AppDimens {
  AppDimens._();

  static double get paddingXs => 4.w;
  static double get paddingS => 8.w;
  static double get paddingM => 16.w;
  static double get paddingL => 24.w;
  static double get paddingXl => 32.w;

  static double get radiusS => 8.r;
  static double get radiusM => 12.r;
  static double get radiusL => 20.r;

  static double get fontS => 12.sp;
  static double get fontM => 14.sp;
  static double get fontL => 18.sp;
  static double get fontXl => 24.sp;

  static double get buttonHeight => 52.h;
  static double get iconS => 18.w;
  static double get iconM => 24.w;
  static double get listTileHeight => 72.h;
}
