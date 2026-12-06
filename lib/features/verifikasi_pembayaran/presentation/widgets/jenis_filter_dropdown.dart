import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Filter jenis tagihan pada daftar pembayaran (PK1).
enum JenisTagihanFilter {
  semua('Semua (formulir & semester)', 'Semua (formulir & semester)'),
  formulir('Biaya formulir', 'Biaya formulir'),
  semester('Biaya semester', 'Biaya semester');

  const JenisTagihanFilter(this.menuLabel, this.triggerLabel);
  final String menuLabel;
  final String triggerLabel;
}

/// PK1 · Dropdown filter jenis tagihan dan peminatan yang konsisten.
class PembayaranFilterDropdown<T> extends StatelessWidget {
  const PembayaranFilterDropdown({
    super.key,
    required this.label,
    required this.selectedValue,
    required this.items,
    required this.itemLabel,
    required this.onSelected,
  });

  final String label;
  final T selectedValue;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return PopupMenuButton<T>(
          initialValue: selectedValue,
          onSelected: onSelected,
          offset: const Offset(0, 44),
          color: AppColors.surface,
          elevation: 4,
          constraints: BoxConstraints(
            minWidth: constraints.maxWidth,
            maxWidth: constraints.maxWidth,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
            side: const BorderSide(color: AppColors.divider, width: 1),
          ),
          itemBuilder: (context) => items.map((item) {
            final isSelected = item == selectedValue;
            return PopupMenuItem<T>(
              value: item,
              height: 40,
              padding: EdgeInsets.zero,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space12,
                  vertical: AppSpacing.space8,
                ),
                color: isSelected ? AppColors.activeNav : Colors.transparent,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        itemLabel(item),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight:
                              isSelected ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ),
                    if (isSelected)
                      const Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                  ],
                ),
              ),
            );
          }).toList(),
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
              border: Border.all(color: AppColors.divider, width: 1.2),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.space4),
                Flexible(
                  child: Text(
                    label,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// PK1 · Dropdown khusus filter jenis tagihan (formulir & semester).
class JenisFilterDropdown extends StatelessWidget {
  const JenisFilterDropdown({
    super.key,
    required this.selectedFilter,
    required this.onSelected,
  });

  final JenisTagihanFilter selectedFilter;
  final ValueChanged<JenisTagihanFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return PembayaranFilterDropdown<JenisTagihanFilter>(
      label: 'Jenis: ${selectedFilter.triggerLabel}',
      selectedValue: selectedFilter,
      items: JenisTagihanFilter.values,
      itemLabel: (item) => item.menuLabel,
      onSelected: onSelected,
    );
  }
}
