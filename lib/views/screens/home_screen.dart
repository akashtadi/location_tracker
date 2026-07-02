import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../common/widgets/custom_app_bar.dart';
import '../../common/widgets/custom_scaffold.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_dimens.dart';
import '../../constants/app_strings.dart';
import '../../utils/permission_utils.dart';
import '../../viewmodels/home_view_model.dart';
import '../widgets/battery_badge.dart';
import '../widgets/location_list_tile.dart';
import '../widgets/tracking_control_button.dart';

/// Stateless by design — every value shown here comes from [HomeViewModel]
/// via Provider; the screen holds no state of its own.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();

    return CustomScaffold(
      appBar: const CustomAppBar(title: AppStrings.homeTitle),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: AppDimens.paddingM),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                viewModel.isTracking
                    ? AppStrings.trackingActive
                    : AppStrings.trackingStopped,
                style: TextStyle(
                  fontSize: AppDimens.fontM,
                  fontWeight: FontWeight.w600,
                  color: viewModel.isTracking
                      ? AppColors.startAction
                      : AppColors.textSecondary,
                ),
              ),
              BatteryBadge(batteryLevel: viewModel.batteryLevel),
            ],
          ),
          SizedBox(height: AppDimens.paddingM),
          TrackingControlButton(
            isTracking: viewModel.isTracking,
            onStart: () => context.read<HomeViewModel>().start(),
            onStop: () => context.read<HomeViewModel>().stop(),
          ),
          if (viewModel.permissionDenied) ...[
            SizedBox(height: AppDimens.paddingS),
            const _PermissionDeniedNotice(),
          ],
          SizedBox(height: AppDimens.paddingL),
          Text(
            AppStrings.recordedLocationsTitle,
            style: TextStyle(
              fontSize: AppDimens.fontL,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: AppDimens.paddingS),
          Expanded(
            child: viewModel.locations.isEmpty
                ? Center(
                    child: Text(
                      AppStrings.noLocationsYet,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppDimens.fontM,
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: viewModel.locations.length,
                    itemBuilder: (context, index) =>
                        LocationListTile(record: viewModel.locations[index]),
                  ),
          ),
          SizedBox(height: AppDimens.paddingM),
        ],
      ),
    );
  }
}

class _PermissionDeniedNotice extends StatelessWidget {
  const _PermissionDeniedNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppDimens.paddingM),
      decoration: BoxDecoration(
        color: AppColors.stopAction.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppDimens.radiusM),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.locationPermissionDeniedTitle,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.stopAction,
            ),
          ),
          SizedBox(height: AppDimens.paddingXs),
          Text(
            AppStrings.locationPermissionDeniedMessage,
            style: TextStyle(color: AppColors.textPrimary),
          ),
          SizedBox(height: AppDimens.paddingS),
          TextButton(
            onPressed: PermissionUtils.openSettings,
            child: Text(AppStrings.openSettings),
          ),
        ],
      ),
    );
  }
}
