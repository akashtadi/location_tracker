import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_dimens.dart';
import '../../constants/app_strings.dart';

/// Displays the battery percentage read from the native platform channel.
class BatteryBadge extends StatelessWidget {
  const BatteryBadge({super.key, required this.batteryLevel});

  final int batteryLevel;

  @override
  Widget build(BuildContext context) {
    final bool isKnown = batteryLevel >= 0;
    final Color indicatorColor = !isKnown
        ? AppColors.textSecondary
        : batteryLevel <= 20
        ? AppColors.batteryLow
        : AppColors.batteryGood;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppDimens.paddingM,
        vertical: AppDimens.paddingS,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusM),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.battery_std, color: indicatorColor, size: AppDimens.iconM),
          SizedBox(width: AppDimens.paddingS),
          Text(
            '${AppStrings.batteryLabel}: ${isKnown ? '$batteryLevel%' : '--'}',
            style: TextStyle(
              fontSize: AppDimens.fontM,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
