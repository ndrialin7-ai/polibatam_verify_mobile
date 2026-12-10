import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_button.dart';
import '../../domain/models/pendaftar.dart';

/// Checklist kriteria sebelum menandai dokumen Valid: tombol aktif hanya bila
/// semua kriteria dicentang (A-64, BR-66).
class ChecklistValidSheet extends StatefulWidget {
  const ChecklistValidSheet({super.key, required this.dokumen});

  final DokumenPendaftar dokumen;

  /// `true` bila petugas mengonfirmasi Valid.
  static Future<bool> show(BuildContext context, DokumenPendaftar dokumen) async {
    final hasil = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusBottomSheet)),
      ),
      builder: (_) => ChecklistValidSheet(dokumen: dokumen),
    );
    return hasil ?? false;
  }

  @override
  State<ChecklistValidSheet> createState() => _ChecklistValidSheetState();
}

class _ChecklistValidSheetState extends State<ChecklistValidSheet> {
  final Set<int> _dicentang = {};

  @override
  Widget build(BuildContext context) {
    final kriteria = widget.dokumen.kriteria;
    final lengkap = _dicentang.length == kriteria.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.space20, AppSpacing.space20, AppSpacing.space20, AppSpacing.space20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Tandai Valid · ${widget.dokumen.kode}', style: AppTextStyles.title),
            const SizedBox(height: AppSpacing.space8),
            Text(
              kriteria.isEmpty
                  ? 'Tidak ada kriteria checklist aktif untuk dokumen ini.'
                  : 'Centang semua kriteria yang terpenuhi.',
              style: AppTextStyles.bodyMuted,
            ),
            const SizedBox(height: AppSpacing.space8),
            for (final k in kriteria)
              CheckboxListTile(
                value: _dicentang.contains(k.id),
                onChanged: (v) => setState(() => v == true ? _dicentang.add(k.id) : _dicentang.remove(k.id)),
                title: Text(k.teks, style: AppTextStyles.bodySmall),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                activeColor: AppColors.primary,
              ),
            const SizedBox(height: AppSpacing.space16),
            Row(
              children: [
                Expanded(
                  child: PvButton(
                    label: 'Batal',
                    variant: PvButtonVariant.secondary,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: AppSpacing.space12),
                Expanded(
                  child: PvButton(
                    label: 'Tandai Valid',
                    variant: PvButtonVariant.primary,
                    onPressed: lengkap ? () => Navigator.of(context).pop(true) : null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
