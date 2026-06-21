import 'package:flutter/material.dart';

import '../../constant/app_colors.dart';

class AppRefreshable extends StatelessWidget {
  const AppRefreshable({
    super.key,
    required this.onRefresh,
    required this.child,
    this.padding,
  });

  final Future<void> Function() onRefresh;
  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: onRefresh,
      child: padding != null
          ? ListView(
              padding: padding,
              physics: const AlwaysScrollableScrollPhysics(),
              children: [child],
            )
          : child,
    );
  }
}
