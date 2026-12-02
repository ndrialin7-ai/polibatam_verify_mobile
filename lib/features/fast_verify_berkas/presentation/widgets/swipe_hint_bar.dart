import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Teks petunjuk arah geser di bawah kartu Fast Verify (FV2).
class SwipeHintBar extends StatelessWidget {
  const SwipeHintBar({
    super.key,
    this.leftLabel = 'Tolak dokumen',
    this.rightLabel = 'Valid',
  });

  final String leftLabel;
  final String rightLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            '‹ Geser kiri: $leftLabel',
            style: AppTextStyles.micro,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: AppSpacing.space8),
        Expanded(
          child: Text(
            'Geser kanan: $rightLabel ›',
            style: AppTextStyles.micro,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
