import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_button.dart';
import '../../domain/models/pendaftar.dart';

/// Hasil input penolakan dokumen dari [TolakDokumenSheet].
class TolakDokumenResult {
  const TolakDokumenResult({
    required this.alasan,
    required this.kriteriaTerpenuhi,
    this.catatan,
  });

  /// Teks kriteria yang TIDAK terpenuhi (alasan penolakan).
  final List<String> alasan;

  /// ID kriteria yang terpenuhi, dikirim ke API (`kriteria[]`, A-64).
  final List<int> kriteriaTerpenuhi;
  final String? catatan;
}

/// T1 & T2 · Bottom sheet penolakan dokumen: pilih kriteria checklist yang tidak terpenuhi
/// dan/atau isi catatan (A-64, BR-74).
class TolakDokumenSheet extends StatefulWidget {
  const TolakDokumenSheet({
    super.key,
    required this.jenisDokumen,
    required this.kriteria,
    this.initialAlasan = const [],
    this.initialCatatan,
  });

  final String jenisDokumen;
  final List<Kriteria> kriteria;
  final List<String> initialAlasan;
  final String? initialCatatan;

  static Future<TolakDokumenResult?> show(
    BuildContext context, {
    required String jenisDokumen,
    required List<Kriteria> kriteria,
    List<String> initialAlasan = const [],
    String? initialCatatan,
  }) {
    return showModalBottomSheet<TolakDokumenResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusBottomSheet),
        ),
      ),
      builder: (_) => TolakDokumenSheet(
        jenisDokumen: jenisDokumen,
        kriteria: kriteria,
        initialAlasan: initialAlasan,
        initialCatatan: initialCatatan,
      ),
    );
  }

  @override
  State<TolakDokumenSheet> createState() => _TolakDokumenSheetState();
}

class _TolakDokumenSheetState extends State<TolakDokumenSheet> {
  late final TextEditingController _catatanController;
  late final Set<String> _selectedAlasan;
  bool _showValidationError = false;

  List<String> get _kriteria => [for (final k in widget.kriteria) k.teks];

  @override
  void initState() {
    super.initState();
    _catatanController = TextEditingController(text: widget.initialCatatan);
    _selectedAlasan = Set<String>.from(widget.initialAlasan);
  }

  @override
  void dispose() {
    _catatanController.dispose();
    super.dispose();
  }

  void _toggleAlasan(String alasan) {
    setState(() {
      if (_selectedAlasan.contains(alasan)) {
        _selectedAlasan.remove(alasan);
      } else {
        _selectedAlasan.add(alasan);
      }
      if (_selectedAlasan.isNotEmpty) {
        _showValidationError = false;
      }
    });
  }

  void _submit() {
    final catatan = _catatanController.text.trim();
    if (_selectedAlasan.isEmpty && catatan.isEmpty) {
      setState(() => _showValidationError = true);
      return;
    }
    Navigator.of(context).pop(
      TolakDokumenResult(
        alasan: _selectedAlasan.toList(),
        kriteriaTerpenuhi: [
          for (final k in widget.kriteria)
            if (!_selectedAlasan.contains(k.teks)) k.id,
        ],
        catatan: catatan.isEmpty ? null : catatan,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.space20,
        AppSpacing.space12,
        AppSpacing.space20,
        AppSpacing.space20 + bottomInset,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderStrong,
                  borderRadius: BorderRadius.circular(AppSpacing.space4),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space16),
            Text(
              'Tolak Dokumen \u00b7 ${widget.jenisDokumen}',
              style: AppTextStyles.title,
            ),
            const SizedBox(height: AppSpacing.space16),
            Text(
              'Kriteria ${widget.jenisDokumen} yang tidak terpenuhi',
              style: AppTextStyles.label,
            ),
            const SizedBox(height: AppSpacing.space8),
            for (final alasan in _kriteria)
              _AlasanCheckboxTile(
                label: alasan,
                checked: _selectedAlasan.contains(alasan),
                hasError: _showValidationError,
                onTap: () => _toggleAlasan(alasan),
              ),
            if (_showValidationError) ...[
              const SizedBox(height: AppSpacing.space8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space12,
                  vertical: AppSpacing.space8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.dangerBg,
                  borderRadius:
                      BorderRadius.circular(AppSpacing.radiusControl),
                  border: Border.all(color: AppColors.dangerBorder, width: 1),
                ),
                child: Text(
                  'Pilih minimal satu kriteria yang tidak terpenuhi atau isi catatan',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.danger,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.space16),
            const Text('Catatan Tambahan', style: AppTextStyles.label),
            const SizedBox(height: AppSpacing.space8),
            TextField(
              controller: _catatanController,
              onChanged: (_) {
                if (_showValidationError) setState(() => _showValidationError = false);
              },
              maxLines: 3,
              minLines: 3,
              style: AppTextStyles.bodySmall,
              decoration: const InputDecoration(
                hintText: 'Jelaskan bagian yang harus diperbaiki...',
              ),
            ),
            const SizedBox(height: AppSpacing.space20),
            Row(
              children: [
                Expanded(
                  child: PvButton(
                    label: 'Batal',
                    variant: PvButtonVariant.secondary,
                    size: PvButtonSize.medium,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: AppSpacing.space12),
                Expanded(
                  child: PvButton(
                    label: 'Tolak Dokumen',
                    variant: PvButtonVariant.danger,
                    size: PvButtonSize.medium,
                    onPressed: _submit,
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

class _AlasanCheckboxTile extends StatelessWidget {
  const _AlasanCheckboxTile({
    required this.label,
    required this.checked,
    required this.hasError,
    required this.onTap,
  });

  final String label;
  final bool checked;
  final bool hasError;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = hasError
        ? AppColors.danger
        : (checked ? AppColors.primary : AppColors.borderNormal);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.space8),
        child: Row(
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: checked ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(AppSpacing.space4),
                border: Border.all(color: borderColor, width: 1.5),
              ),
              child: checked
                  ? const Icon(
                      Icons.check_rounded,
                      size: 14,
                      color: AppColors.surface,
                    )
                  : null,
            ),
            const SizedBox(width: AppSpacing.space12),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
