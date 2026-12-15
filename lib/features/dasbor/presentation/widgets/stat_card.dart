import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

/// D2 · Kartu statistik grid 2x2 pada Dashboard dengan efek interaksi sentuh/hover.
class StatCard extends StatefulWidget {
  const StatCard({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    this.iconColor = AppColors.textSecondary,
    this.highlighted = false,
    this.actionLabel,
    this.revealActionOnInteract = false,
    this.onTap,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color iconColor;
  final bool highlighted;
  final String? actionLabel;
  final bool revealActionOnInteract;
  final VoidCallback? onTap;

  @override
  State<StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<StatCard> {
  bool _isHovered = false;
  bool _isPressed = false;

  bool get _isInteracting => _isHovered || _isPressed;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSpacing.radiusCard);
    final isInteractive = widget.onTap != null;
    final showAction = widget.actionLabel != null &&
        (!widget.revealActionOnInteract || _isInteracting);

    final bgColor = (widget.highlighted || (isInteractive && _isInteracting))
        ? AppColors.primaryTint
        : AppColors.surface;
    final borderColor = (isInteractive && _isInteracting)
        ? AppColors.primary.withValues(alpha: 0.45)
        : (widget.highlighted ? AppColors.borderStrong : AppColors.border);

    final cardContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(widget.icon, size: 18, color: widget.iconColor),
        const SizedBox(height: AppSpacing.space12),
        // Nominal Rupiah tetap satu baris di kartu setengah lebar.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(widget.value, style: AppTextStyles.statNumber, maxLines: 1),
        ),
        const SizedBox(height: AppSpacing.space4),
        Text(
          widget.label,
          style: AppTextStyles.bodyMuted,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (widget.actionLabel != null) ...[
          const SizedBox(height: AppSpacing.space4),
          AnimatedOpacity(
            opacity: showAction ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 160),
            child: Text(
              widget.actionLabel!,
              style: AppTextStyles.labelCompact.copyWith(
                color: (widget.highlighted || _isInteracting)
                    ? AppColors.primary
                    : AppColors.textPrimary,
              ),
            ),
          ),
        ] else
          const SizedBox(height: AppSpacing.space16),
      ],
    );

    if (!isInteractive) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.space16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: radius,
          border: Border.all(color: borderColor, width: 1),
        ),
        child: cardContent,
      );
    }

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        onTap: widget.onTap,
        onHover: (hovered) {
          if (_isHovered != hovered) {
            setState(() => _isHovered = hovered);
          }
        },
        onHighlightChanged: (pressed) {
          if (_isPressed != pressed) {
            setState(() => _isPressed = pressed);
          }
        },
        borderRadius: radius,
        splashColor: AppColors.primary.withValues(alpha: 0.12),
        highlightColor: AppColors.primary.withValues(alpha: 0.06),
        child: Ink(
          padding: const EdgeInsets.all(AppSpacing.space16),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: radius,
            border: Border.all(color: borderColor, width: 1),
          ),
          child: cardContent,
        ),
      ),
    );
  }
}
