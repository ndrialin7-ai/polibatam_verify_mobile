import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_badge.dart';

/// D2 · Baris chip filter laporan Dashboard (periode, jenis tagihan, peminatan).
class FilterLaporanChips extends StatelessWidget {
  const FilterLaporanChips({
    super.key,
    required this.selectedPeriode,
    required this.selectedJenis,
    required this.selectedPeminatan,
    required this.onPeriodeChanged,
    required this.onJenisChanged,
    required this.onPeminatanChanged,
  });

  static const List<String> periodeOptions = [
    '1\u201330 Nov 2026',
    'Hari ini',
    '7 hari terakhir',
  ];

  static const List<String> jenisOptions = [
    'Semua jenis tagihan',
    'Biaya formulir',
    'Semester 1',
    'Semester 2',
  ];

  static const List<String> peminatanOptions = [
    'Semua peminatan',
    'Rekayasa Perangkat Lunak',
    'Rekayasa Multimedia',
    'Akuntansi',
    'Administrasi Bisnis',
    'Teknik Mesin',
  ];

  final String selectedPeriode;
  final String selectedJenis;
  final String selectedPeminatan;
  final ValueChanged<String> onPeriodeChanged;
  final ValueChanged<String> onJenisChanged;
  final ValueChanged<String> onPeminatanChanged;

  Future<void> _showPicker(
    BuildContext context, {
    required String title,
    required List<String> options,
    required String currentValue,
    required ValueChanged<String> onSelected,
  }) async {
    final chosen = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusBottomSheet),
        ),
      ),
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: AppTextStyles.title),
              const SizedBox(height: AppSpacing.space12),
              for (final option in options)
                ListTile(
                  title: Text(option, style: AppTextStyles.bodySmall),
                  trailing: option == currentValue
                      ? const Icon(Icons.check_rounded, color: AppColors.primary)
                      : null,
                  onTap: () => Navigator.of(ctx).pop(option),
                ),
            ],
          ),
        ),
      ),
    );
    if (chosen != null) {
      onSelected(chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Filter laporan', style: AppTextStyles.caption),
        const SizedBox(height: AppSpacing.space8),
        Wrap(
          spacing: AppSpacing.space8,
          runSpacing: AppSpacing.space8,
          children: [
            PvFilterChip(
              label: selectedPeriode,
              selected: selectedPeriode != periodeOptions.first,
              onTap: () => _showPicker(
                context,
                title: 'Pilih Periode',
                options: periodeOptions,
                currentValue: selectedPeriode,
                onSelected: onPeriodeChanged,
              ),
            ),
            PvFilterChip(
              label: selectedJenis,
              selected: selectedJenis != jenisOptions.first,
              onTap: () => _showPicker(
                context,
                title: 'Pilih Jenis Tagihan',
                options: jenisOptions,
                currentValue: selectedJenis,
                onSelected: onJenisChanged,
              ),
            ),
            PvFilterChip(
              label: selectedPeminatan,
              selected: selectedPeminatan != peminatanOptions.first,
              onTap: () => _showPicker(
                context,
                title: 'Pilih Peminatan',
                options: peminatanOptions,
                currentValue: selectedPeminatan,
                onSelected: onPeminatanChanged,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
