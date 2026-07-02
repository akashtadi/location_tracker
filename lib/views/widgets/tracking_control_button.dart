import 'package:flutter/material.dart';

import '../../common/widgets/primary_button.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_strings.dart';

/// Wraps [PrimaryButton] with the START/STOP-specific label, color and
/// action so [HomeScreen] doesn't need to branch on tracking state itself.
class TrackingControlButton extends StatelessWidget {
  const TrackingControlButton({
    super.key,
    required this.isTracking,
    required this.onStart,
    required this.onStop,
  });

  final bool isTracking;
  final VoidCallback onStart;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    return PrimaryButton(
      label: isTracking ? AppStrings.stopButton : AppStrings.startButton,
      color: isTracking ? AppColors.stopAction : AppColors.startAction,
      onPressed: isTracking ? onStop : onStart,
    );
  }
}
