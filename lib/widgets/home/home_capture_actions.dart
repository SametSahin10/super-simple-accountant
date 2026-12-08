import 'package:flutter/material.dart';
import 'package:super_simple_accountant/extensions.dart';

class HomeCaptureActions extends StatelessWidget {
  final VoidCallback onScanReceipt;
  final VoidCallback onManualEntry;

  const HomeCaptureActions({
    super.key,
    required this.onScanReceipt,
    required this.onManualEntry,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _CaptureActionButton(
            buttonKey: const ValueKey('home_scan_receipt_button'),
            icon: Icons.document_scanner_rounded,
            label: context.l10n.scanReceiptTitle,
            onTap: onScanReceipt,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _CaptureActionButton(
            buttonKey: const ValueKey('home_manual_entry_button'),
            icon: Icons.add_rounded,
            label: context.l10n.manualEntryAction,
            onTap: onManualEntry,
          ),
        ),
      ],
    );
  }
}

class _CaptureActionButton extends StatelessWidget {
  final Key buttonKey;
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _CaptureActionButton({
    required this.buttonKey,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Material(
      color: colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: buttonKey,
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: primaryColor, size: 20),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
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
