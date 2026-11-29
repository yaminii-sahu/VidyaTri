import 'package:flutter/material.dart';

/// Screen form factor categorization based on Material 3 design breakpoints
enum DeviceScreenType {
  compact,  // Phones (< 600dp)
  medium,   // Foldables / Small Tablets (600dp - 840dp)
  expanded, // Tablets / Desktop (> 840dp)
}

class ResponsiveLayout {
  static const double compactBreakpoint = 600.0;
  static const double mediumBreakpoint = 840.0;
  static const double desktopBreakpoint = 1200.0;

  static DeviceScreenType getDeviceType(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < compactBreakpoint) {
      return DeviceScreenType.compact;
    } else if (width < mediumBreakpoint) {
      return DeviceScreenType.medium;
    } else {
      return DeviceScreenType.expanded;
    }
  }

  static bool isCompact(BuildContext context) =>
      MediaQuery.of(context).size.width < compactBreakpoint;

  static bool isMedium(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= compactBreakpoint && width < mediumBreakpoint;
  }

  static bool isExpanded(BuildContext context) =>
      MediaQuery.of(context).size.width >= mediumBreakpoint;

  static int getGridCrossAxisCount(BuildContext context, {int compact = 1, int medium = 2, int expanded = 3}) {
    if (isCompact(context)) return compact;
    if (isMedium(context)) return medium;
    return expanded;
  }

  static double getMaxContentWidth(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1200) return 1100;
    if (width > 840) return 800;
    return double.infinity;
  }

  static EdgeInsets getScreenPadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= mediumBreakpoint) {
      return const EdgeInsets.symmetric(horizontal: 32, vertical: 24);
    } else if (width >= compactBreakpoint) {
      return const EdgeInsets.symmetric(horizontal: 24, vertical: 20);
    }
    return const EdgeInsets.all(16);
  }
}

/// A responsive constraint wrapper that centers content nicely on wide screens, tablets, and desktops
class ResponsiveContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;

  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = 1100,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding ?? EdgeInsets.zero,
          child: child,
        ),
      ),
    );
  }
}
