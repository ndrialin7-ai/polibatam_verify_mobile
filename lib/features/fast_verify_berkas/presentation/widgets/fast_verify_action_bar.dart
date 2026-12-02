import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/pv_button.dart';

/// Baris tombol aksi cepat di bagian bawah layar Fast Verify (FV2).
class FastVerifyActionBar extends StatelessWidget {
  const FastVerifyActionBar({
    super.key,
    required this.onTolak,
    required this.onValid,
    this.isBusy = false,
    this.tolakLabel = 'Tolak dokumen',
    this.validLabel = 'Valid',
  });

  final VoidCallback onTolak;
  final VoidCallback onValid;
  final bool isBusy;
  final String tolakLabel;
  final String validLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: PvButton(
            label: tolakLabel,
            variant: PvButtonVariant.danger,
            size: PvButtonSize.medium,
            onPressed: isBusy ? null : onTolak,
          ),
        ),
        const SizedBox(width: AppSpacing.space12),
        Expanded(
          child: PvButton(
            label: validLabel,
            variant: PvButtonVariant.primary,
            size: PvButtonSize.medium,
            onPressed: isBusy ? null : onValid,
          ),
        ),
      ],
    );
  }
}
