import 'package:flutter/material.dart';
import 'package:super_simple_accountant/extensions.dart';

class QuickCaptureDock extends StatelessWidget {
  final VoidCallback onVoiceTap;
  final VoidCallback onScanTap;
  final VoidCallback onManualAddTap;

  const QuickCaptureDock({
    super.key,
    required this.onVoiceTap,
    required this.onScanTap,
    required this.onManualAddTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        color: colors.card,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: FilledButton.icon(
              key: const ValueKey('voice_capture_button'),
              onPressed: onVoiceTap,
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.mic_rounded, size: 20),
              label: Text(
                context.l10n.voiceAction,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 4,
            child: _SecondaryDockButton(
              key: const ValueKey('scan_receipt_dock_button'),
              icon: Icons.document_scanner_outlined,
              label: context.l10n.scanAction,
              onTap: onScanTap,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 4,
            child: _SecondaryDockButton(
              key: const ValueKey('manual_add_dock_button'),
              icon: Icons.add_rounded,
              label: context.l10n.addAction,
              onTap: onManualAddTap,
            ),
          ),
        ],
      ),
    );
  }
}

class _SecondaryDockButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SecondaryDockButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.textPrimary,
        backgroundColor: colors.subtleSurface,
        side: BorderSide(color: colors.border),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      icon: Icon(icon, size: 19),
      label: Text(
        label,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    );
  }
}
