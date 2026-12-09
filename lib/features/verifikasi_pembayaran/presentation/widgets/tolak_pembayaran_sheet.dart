import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_button.dart';

/// Hasil pilihan alasan dan catatan penolakan pembayaran.
class TolakPembayaranResult {
  const TolakPembayaranResult({
    required this.alasan,
    required this.labelAlasan,
    this.catatan,
  });

  /// Kunci alasan baku untuk API (`alasan[]`, BR-38).
  final List<String> alasan;

  /// Label alasan untuk ditampilkan di konfirmasi.
  final List<String> labelAlasan;
  final String? catatan;
}

/// Bottom sheet Tolak Pembayaran beserta validasi alasan wajib.
class TolakPembayaranSheet extends StatefulWidget {
  const TolakPembayaranSheet({super.key, required this.alasanBaku});

  /// Alasan baku dari server: kunci → label.
  final Map<String, String> alasanBaku;

  static Future<TolakPembayaranResult?> show(BuildContext context, {required Map<String, String> alasanBaku}) {
    return showModalBottomSheet<TolakPembayaranResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSpacing.radiusBottomSheet),
        ),
      ),
      builder: (_) => TolakPembayaranSheet(alasanBaku: alasanBaku),
    );
  }

  @override
  State<TolakPembayaranSheet> createState() => _TolakPembayaranSheetState();
}

class _TolakPembayaranSheetState extends State<TolakPembayaranSheet> {
  final TextEditingController _catatanController = TextEditingController();
  final Set<String> _selectedAlasan = {};
  bool _showValidationError = false;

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
      TolakPembayaranResult(
        alasan: _selectedAlasan.toList(),
        labelAlasan: [for (final k in _selectedAlasan) widget.alasanBaku[k] ?? k],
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
                height: AppSpacing.space4,
                decoration: BoxDecoration(
                  color: AppColors.borderStrong,
                  borderRadius: BorderRadius.circular(AppSpacing.space4),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space16),
            const Text('Tolak Pembayaran', style: AppTextStyles.title),
            const SizedBox(height: AppSpacing.space16),
            const Text('Alasan Penolakan *', style: AppTextStyles.label),
            const SizedBox(height: AppSpacing.space8),
            for (final alasan in widget.alasanBaku.keys)
              _PembayaranAlasanTile(
                label: widget.alasanBaku[alasan]!,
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
                  'Pilih alasan penolakan terlebih dahulu',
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
                    label: 'Tolak Pembayaran',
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

class _PembayaranAlasanTile extends StatelessWidget {
  const _PembayaranAlasanTile({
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
