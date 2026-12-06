import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/models/tagihan_pembayaran.dart';

/// VK2 · Zoom Bukti Transfer (bagian dari HM-25).
///
/// Menampilkan pratinjau bukti transfer secara interaktif (cubit / ketuk dua kali
/// untuk memperbesar) tanpa tombol unduh/simpan permanen ke perangkat (K-30, Arsitektur §7).
class ZoomBuktiTransferScreen extends StatefulWidget {
  const ZoomBuktiTransferScreen({
    super.key,
    required this.tagihan,
  });

  final TagihanPembayaran tagihan;

  @override
  State<ZoomBuktiTransferScreen> createState() =>
      _ZoomBuktiTransferScreenState();
}

class _ZoomBuktiTransferScreenState extends State<ZoomBuktiTransferScreen> {
  static const double _minScale = 1.0;
  static const double _maxScale = 3.0;
  static const double _defaultScale = 1.5;

  late final TransformationController _transformController;
  double _currentScale = _defaultScale;

  @override
  void initState() {
    super.initState();
    _transformController = TransformationController(
      Matrix4.identity()
        ..scaleByDouble(_defaultScale, _defaultScale, _defaultScale, 1.0),
    );
    _transformController.addListener(_syncScaleFromMatrix);
  }

  @override
  void dispose() {
    _transformController.removeListener(_syncScaleFromMatrix);
    _transformController.dispose();
    super.dispose();
  }

  void _syncScaleFromMatrix() {
    final scale = _transformController.value.getMaxScaleOnAxis();
    if ((scale - _currentScale).abs() > 0.01 && mounted) {
      setState(() => _currentScale = scale.clamp(_minScale, _maxScale));
    }
  }

  void _setScale(double newScale) {
    final clamped = newScale.clamp(_minScale, _maxScale);
    _transformController.value = Matrix4.identity()
      ..scaleByDouble(clamped, clamped, clamped, 1.0);
    setState(() => _currentScale = clamped);
  }

  void _handleDoubleTap() {
    if (_currentScale > 1.2) {
      _setScale(_minScale);
    } else {
      _setScale(_defaultScale);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tagihan = widget.tagihan;
    final zoomPercent = '${(_currentScale * 100).round()}%';

    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: AppColors.surface),
          tooltip: 'Tutup',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          'Bukti Transfer',
          style: AppTextStyles.title.copyWith(color: AppColors.surface),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: GestureDetector(
                onDoubleTap: _handleDoubleTap,
                child: InteractiveViewer(
                  transformationController: _transformController,
                  minScale: _minScale,
                  maxScale: _maxScale,
                  boundaryMargin: const EdgeInsets.all(AppSpacing.space32),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.space24),
                      child: Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(
                          maxWidth: AppSpacing.contentWidth,
                        ),
                        padding: const EdgeInsets.all(AppSpacing.space20),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusCard),
                          border: Border.all(
                            color: AppColors.accentBorder,
                            width: 1,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'BUKTI TRANSFER',
                              style: AppTextStyles.label.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.space4),
                            Text(
                              'CONTOH DOKUMEN',
                              style: AppTextStyles.micro.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.space16),
                            const Text(
                              'Transfer berhasil',
                              style: AppTextStyles.headingMedium,
                            ),
                            const SizedBox(height: AppSpacing.space8),
                            Text(
                              tagihan.nominalThumbnail,
                              style: AppTextStyles.headingLarge,
                            ),
                            const SizedBox(height: AppSpacing.space16),
                            Text(
                              tagihan.tanggalTransfer,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.space4),
                            Text(
                              tagihan.rekeningTujuan,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.space4),
                            Text(
                              'Pengirim: ${tagihan.nama}',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space20,
                vertical: AppSpacing.space16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Cubit / ketuk dua kali untuk memperbesar',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.borderStrong,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.space12),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ZoomControlButton(
                        icon: Icons.remove_rounded,
                        tooltip: 'Perkecil',
                        onPressed: _currentScale > _minScale + 0.01
                            ? () => _setScale(_currentScale - 0.25)
                            : null,
                      ),
                      const SizedBox(width: AppSpacing.space8),
                      Container(
                        height: 44,
                        constraints: const BoxConstraints(minWidth: 76),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.space12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusControl,
                          ),
                        ),
                        child: Text(
                          zoomPercent,
                          style: AppTextStyles.button.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.space8),
                      _ZoomControlButton(
                        icon: Icons.add_rounded,
                        tooltip: 'Perbesar',
                        onPressed: _currentScale < _maxScale - 0.01
                            ? () => _setScale(_currentScale + 0.25)
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ZoomControlButton extends StatelessWidget {
  const _ZoomControlButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              icon,
              size: 20,
              color: enabled ? AppColors.textPrimary : AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
