import 'package:flutter/material.dart';

import '../../constant/app_colors.dart';

/// Reusable app bar for screens across Blood Bridge.
///
/// ```dart
/// Scaffold(
///   appBar: AppAppBar(
///     title: 'Create Request'.lang,
///     subtitle: 'Post request subtitle'.lang,
///     onBack: () => Get.back(),
///   ),
/// )
/// ```
class AppAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AppAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.leading,
    this.actions,
    this.useGradient = true,
    this.backgroundColor = Colors.white,
    this.foregroundColor = Colors.white,
    this.showBottomBorder = false,
    this.centerTitle = false,
    this.titleWidget,
    this.toolbarHeight,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? leading;
  final List<Widget>? actions;
  final bool useGradient;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool showBottomBorder;
  final bool centerTitle;
  final Widget? titleWidget;
  final double? toolbarHeight;

  static const Color _gradientStart = AppColors.primary;
  static const Color _gradientEnd = Colors.white;

  bool get _hasSubtitle => subtitle != null && subtitle!.isNotEmpty;

  double get _toolbarHeight => toolbarHeight ?? (_hasSubtitle ? 64 : 56);

  @override
  Size get preferredSize {
    final borderHeight = showBottomBorder ? 1.0 : 0.0;
    return Size.fromHeight(_toolbarHeight + borderHeight);
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: useGradient ? Colors.transparent : backgroundColor,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      centerTitle: centerTitle,
      toolbarHeight: _toolbarHeight,
      leading: _buildLeading(context),
      title: titleWidget ?? _buildTitle(),
      actions: actions,
      flexibleSpace: useGradient
          ? Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    _gradientStart,
                    _gradientEnd,
                  ],
                ),
              ),
            )
          : null,
      bottom: showBottomBorder
          ? PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: AppColors.border),
            )
          : null,
    );
  }

  Widget? _buildLeading(BuildContext context) {
    if (leading != null) return leading;
    if (onBack == null) return null;

    return IconButton(
      onPressed: onBack,
      icon: Icon(
        Icons.arrow_back_ios_new_rounded,
        size: 20,
        color: foregroundColor,
      ),
    );
  }

  Widget _buildTitle() {
    if (!_hasSubtitle) {
      return Text(
        title,
        style: TextStyle(
          fontSize: 15,
        //  fontWeight: FontWeight.w500,
          color: foregroundColor,
        ),
      );
    }

    return Column(
      crossAxisAlignment:
          centerTitle ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 20,
           fontWeight: FontWeight.w600,
            color: foregroundColor,
          ),
        ),
        Text(
          subtitle!,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: useGradient
                ? foregroundColor.withValues(alpha: 0.88)
                : AppColors.textMuted,
          ),
        ),
      ],
    );
  }
}

/// Circle avatar action commonly used in app bars.
class AppAppBarCountBadge extends StatelessWidget {
  const AppAppBarCountBadge({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 16),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '$count',
            style:  TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

/// Circle avatar action commonly used in app bars.
class AppAppBarAvatar extends StatelessWidget {
  const AppAppBarAvatar({
    super.key,
    required this.initials,
    this.onTap,
    this.radius = 22,
  });

  final String initials;
  final VoidCallback? onTap;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final avatar = CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFF1E4D8),
      child: Text(
        initials,
        style: const TextStyle(
          color: Color(0xFF7A5C4A),
          fontWeight: FontWeight.w700,
          fontSize: 16,
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 16),
      child: onTap == null
          ? avatar
          : GestureDetector(onTap: onTap, child: avatar),
    );
  }
}
