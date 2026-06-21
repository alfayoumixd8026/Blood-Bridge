import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../../constant/app_colors.dart';

/// Unified shimmer wrapper — use everywhere in the app.
///
/// ```dart
/// // Ready-made screens
/// AppShimmer.homePage();
/// AppShimmer.requestPage();
/// AppShimmer.list(count: 3);
///
/// // Custom layout
/// AppShimmer(
///   child: Column(
///     children: [
///       AppShimmerBox(height: 20, width: 120),
///       AppShimmerCircle(size: 48),
///     ],
///   ),
/// );
/// ```
class AppShimmer extends StatelessWidget {
  const AppShimmer({
    super.key,
    required this.child,
    this.baseColor,
    this.highlightColor,
    this.enabled = true,
  });

  final Widget child;
  final Color? baseColor;
  final Color? highlightColor;
  final bool enabled;

  static const Color defaultBaseColor = Color(0xFFECE8E9);
  static const Color defaultHighlightColor = Color(0xFFF8F4F5);

  /// Generic list loading for simple screens.
  static Widget list({
    Key? key,
    int count = 3,
    EdgeInsetsGeometry padding = const EdgeInsets.fromLTRB(20, 16, 20, 24),
    double itemHeight = 120,
    double spacing = 14,
    double radius = 20,
  }) {
    return AppShimmer(
      key: key,
      child: ListView.separated(
        padding: padding,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: count,
        separatorBuilder: (_, _) => SizedBox(height: spacing),
        itemBuilder: (_, _) => AppShimmerBox(
          height: itemHeight,
          radius: radius,
        ),
      ),
    );
  }

  /// Home feed skeleton.
  static Widget homePage({
    Key? key,
    EdgeInsetsGeometry? padding,
  }) {
    return AppShimmer(
      key: key,
      child: ListView(
        padding: padding ?? const EdgeInsets.fromLTRB(20, 16, 20, 24),
        physics: const NeverScrollableScrollPhysics(),
        children: const [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppShimmerCircle(size: 42),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppShimmerBox(height: 28, width: 160, radius: 8),
                    SizedBox(height: 8),
                    AppShimmerBox(height: 16, width: 220, radius: 8),
                  ],
                ),
              ),
              AppShimmerCircle(size: 40),
            ],
          ),
          SizedBox(height: 14),
          AppShimmerBox(height: 120, radius: 22),
          SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: AppShimmerBox(height: 88, radius: 16)),
              SizedBox(width: 10),
              Expanded(child: AppShimmerBox(height: 88, radius: 16)),
              SizedBox(width: 10),
              Expanded(child: AppShimmerBox(height: 88, radius: 16)),
            ],
          ),
          SizedBox(height: 16),
          AppShimmerBox(height: 100, radius: 20),
          SizedBox(height: 22),
          Row(
            children: [
              AppShimmerBox(height: 22, width: 140, radius: 8),
              Spacer(),
              AppShimmerBox(height: 18, width: 80, radius: 8),
            ],
          ),
          SizedBox(height: 14),
          AppShimmerCard(lines: 2, action: true),
          SizedBox(height: 14),
          AppShimmerCard(lines: 2, action: true),
        ],
      ),
    );
  }

  /// Request screen skeleton.
  static Widget requestPage({Key? key}) {
    return AppShimmer(
      key: key,
      child: ListView(
        padding: const EdgeInsets.all(20),
        physics: const NeverScrollableScrollPhysics(),
        children: const [
          AppShimmerBox(height: 120, radius: 20),
          SizedBox(height: 16),
          AppShimmerBox(height: 48, radius: 24),
          SizedBox(height: 18),
          AppShimmerBox(height: 420, radius: 20),
        ],
      ),
    );
  }

  /// My requests list skeleton.
  static Widget myRequestsPage({
    Key? key,
    EdgeInsetsGeometry? padding,
  }) {
    return AppShimmer.list(
      key: key,
      count: 3,
      itemHeight: 160,
      padding: padding ?? const EdgeInsets.fromLTRB(20, 16, 20, 24),
    );
  }

  /// Profile screen skeleton.
  static Widget profilePage({
    Key? key,
    EdgeInsetsGeometry? padding,
  }) {
    return AppShimmer(
      key: key,
      child: ListView(
        padding: padding ?? const EdgeInsets.fromLTRB(20, 8, 20, 24),
        physics: const NeverScrollableScrollPhysics(),
        children: const [
          AppShimmerBox(height: 180, radius: 22),
          SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: AppShimmerBox(height: 72, radius: 14)),
              SizedBox(width: 10),
              Expanded(child: AppShimmerBox(height: 72, radius: 14)),
              SizedBox(width: 10),
              Expanded(child: AppShimmerBox(height: 72, radius: 14)),
            ],
          ),
          SizedBox(height: 18),
          AppShimmerBox(height: 78, radius: 18),
          SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: AppShimmerBox(height: 132, radius: 18)),
              SizedBox(width: 12),
              Expanded(child: AppShimmerBox(height: 132, radius: 18)),
            ],
          ),
          SizedBox(height: 12),
          AppShimmerBox(height: 50, radius: 16),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;

    return Shimmer.fromColors(
      baseColor: baseColor ?? defaultBaseColor,
      highlightColor: highlightColor ?? defaultHighlightColor,
      child: child,
    );
  }
}

/// Rectangular shimmer placeholder — must be inside [AppShimmer].
class AppShimmerBox extends StatelessWidget {
  const AppShimmerBox({
    super.key,
    required this.height,
    this.width,
    this.radius = 12,
    this.color = Colors.white,
  });

  final double height;
  final double? width;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Circular shimmer placeholder — must be inside [AppShimmer].
class AppShimmerCircle extends StatelessWidget {
  const AppShimmerCircle({
    super.key,
    required this.size,
    this.color = Colors.white,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}

/// Card skeleton with optional text lines and action row.
class AppShimmerCard extends StatelessWidget {
  const AppShimmerCard({
    super.key,
    this.lines = 2,
    this.action = false,
    this.padding = const EdgeInsets.all(16),
  });

  final int lines;
  final bool action;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppShimmerCircle(size: 52),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (var i = 0; i < lines; i++) ...[
                      if (i > 0) const SizedBox(height: 8),
                      AppShimmerBox(
                        height: i == 0 ? 16 : 14,
                        width: i == 0 ? double.infinity : 100,
                        radius: 8,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const AppShimmerBox(height: 24, width: 72, radius: 12),
            ],
          ),
          if (action) ...[
            const SizedBox(height: 16),
            const Row(
              children: [
                Expanded(child: AppShimmerBox(height: 48, radius: 16)),
                SizedBox(width: 10),
                AppShimmerBox(height: 48, width: 48, radius: 16),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
