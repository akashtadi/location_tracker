import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_dimens.dart';
import '../../constants/app_strings.dart';
import '../../data/models/location_record.dart';
import '../../utils/date_time_formatter.dart';

/// Renders a single recorded GPS fix (timestamp, lat/lng, accuracy).
class LocationListTile extends StatelessWidget {
  const LocationListTile({super.key, required this.record});

  final LocationRecord record;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: AppDimens.paddingS),
      padding: EdgeInsets.all(AppDimens.paddingM),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusM),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DateTimeFormatter.format(record.timestamp),
            style: TextStyle(
              fontSize: AppDimens.fontM,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: AppDimens.paddingXs),
          Text(
            '${AppStrings.latitudeLabel}: ${record.latitude.toStringAsFixed(6)}   '
            '${AppStrings.longitudeLabel}: ${record.longitude.toStringAsFixed(6)}',
            style: TextStyle(
              fontSize: AppDimens.fontS,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            '${AppStrings.accuracyLabel}: ${record.accuracy.toStringAsFixed(1)} m',
            style: TextStyle(
              fontSize: AppDimens.fontS,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
