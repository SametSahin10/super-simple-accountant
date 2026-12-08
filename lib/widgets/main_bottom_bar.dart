import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:super_simple_accountant/extensions.dart';

class MainBottomBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;

  const MainBottomBar({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnimatedBottomNavigationBar.builder(
      itemCount: 2,
      activeIndex: selectedIndex,
      gapLocation: GapLocation.center,
      notchSmoothness: NotchSmoothness.softEdge,
      leftCornerRadius: 24,
      rightCornerRadius: 24,
      height: 66,
      elevation: 0,
      backgroundColor: colors.card,
      borderColor: colors.border,
      borderWidth: 1,
      shadow: Shadow(
        color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.08),
        blurRadius: 10,
      ),
      onTap: onTabSelected,
      tabBuilder: (index, isActive) => _NavTabContent(
        index: index,
        isActive: isActive,
      ),
    );
  }
}

class _NavTabContent extends StatelessWidget {
  final int index;
  final bool isActive;

  const _NavTabContent({
    required this.index,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final tint = isActive ? primaryColor : colors.textSecondary;
    final isHome = index == 0;
    final iconData = isHome
        ? (isActive ? Icons.home_rounded : Icons.home_outlined)
        : (isActive ? Icons.bar_chart_rounded : Icons.bar_chart_outlined);
    final label = isHome
        ? context.l10n.home_bottom_navigation_label
        : context.l10n.reports_bottom_navigation_label;

    return Column(
      key: ValueKey(isHome ? 'nav_home_tab' : 'nav_reports_tab'),
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(iconData, color: tint, size: 24),
        const SizedBox(height: 3),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            color: tint,
          ),
        ),
      ],
    );
  }
}
