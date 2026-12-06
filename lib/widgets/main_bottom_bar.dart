import 'package:flutter/material.dart';
import 'package:super_simple_accountant/extensions.dart';

class MainBottomBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabSelected;
  final VoidCallback onVoiceTap;
  final VoidCallback onVoiceLongPress;

  const MainBottomBar({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
    required this.onVoiceTap,
    required this.onVoiceLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              Expanded(
                child: _NavTabButton(
                  key: const ValueKey('nav_home_tab'),
                  icon: Icons.home_outlined,
                  selectedIcon: Icons.home_rounded,
                  label: context.l10n.home_bottom_navigation_label,
                  selected: selectedIndex == 0,
                  onTap: () => onTabSelected(0),
                ),
              ),
              _CenterVoiceButton(
                label: context.l10n.voiceAction,
                onTap: onVoiceTap,
                onLongPress: onVoiceLongPress,
              ),
              Expanded(
                child: _NavTabButton(
                  key: const ValueKey('nav_reports_tab'),
                  icon: Icons.bar_chart_outlined,
                  selectedIcon: Icons.bar_chart_rounded,
                  label: context.l10n.reports_bottom_navigation_label,
                  selected: selectedIndex == 1,
                  onTap: () => onTabSelected(1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CenterVoiceButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _CenterVoiceButton({
    required this.label,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: const ValueKey('center_voice_button'),
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(28),
          child: Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 22),
            decoration: BoxDecoration(
              color: primary,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: primary.withValues(alpha: 0.28),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.mic_rounded, color: Colors.white, size: 22),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTabButton extends StatelessWidget {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavTabButton({
    super.key,
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final primary = Theme.of(context).colorScheme.primary;
    final tint = selected ? primary : colors.textSecondary;

    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            selected ? selectedIcon : icon,
            color: tint,
            size: 24,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: tint,
            ),
          ),
        ],
      ),
    );
  }
}
