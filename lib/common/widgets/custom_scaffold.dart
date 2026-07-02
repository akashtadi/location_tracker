import 'package:flutter/material.dart';

import '../../constants/app_colors.dart';
import '../../constants/app_dimens.dart';

/// Consistent screen wrapper — background color, safe area and horizontal
/// padding live here once, so individual screens only supply their body.
class CustomScaffold extends StatelessWidget {
  const CustomScaffold({super.key, required this.body, this.appBar});

  final Widget body;
  final PreferredSizeWidget? appBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: appBar,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: AppDimens.paddingM),
          child: body,
        ),
      ),
    );
  }
}
