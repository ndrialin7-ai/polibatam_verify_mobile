import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_badge.dart';
import '../../../../core/widgets/pv_card.dart';
import '../../../verifikasi_berkas/domain/models/pendaftar.dart';

/// FV2, FV3, FV4 · Kartu pendaftar yang dapat digeser kanan (Valid) atau kiri (Tolak).
class PendaftarSwipeCard extends StatefulWidget {
  const PendaftarSwipeCard({
    super.key,
    required this.pendaftar,
    required this.activeDocIndex,
    required this.onSwipeRight,
    required this.onSwipeLeft,
    required this.onTapDokumen,
    this.enabled = true,
  });

  final Pendaftar pendaftar;
  final int activeDocIndex;
  final VoidCallback onSwipeRight;
  final VoidCallback onSwipeLeft;
  final ValueChanged<int> onTapDokumen;
  final bool enabled;

  @override
  State<PendaftarSwipeCard> createState() => _PendaftarSwipeCardState();
}

class _PendaftarSwipeCardState extends State<PendaftarSwipeCard> {
  static const double _swipeThreshold = 90;
  static const double _velocityThreshold = 600;

  double _dragOffset = 0;
  bool _isDragging = false;

  @override
  void didUpdateWidget(covariant PendaftarSwipeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pendaftar.noPendaftaran != widget.pendaftar.noPendaftaran ||
        oldWidget.activeDocIndex != widget.activeDocIndex) {
      _dragOffset = 0;
      _isDragging = false;
    }
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    if (!widget.enabled) return;
    setState(() {
      _isDragging = true;
      _dragOffset = (_dragOffset + details.delta.dx).clamp(-220.0, 220.0);
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    if (!widget.enabled) return;
    final velocity = details.primaryVelocity ?? 0;
    final triggeredRight =
        _dragOffset >= _swipeThreshold || velocity >= _velocityThreshold;
    final triggeredLeft =
        _dragOffset <= -_swipeThreshold || velocity <= -_velocityThreshold;

    setState(() {
      _isDragging = false;
      _dragOffset = 0;
    });

    if (triggeredRight) {
      widget.onSwipeRight();
    } else if (triggeredLeft) {
      widget.onSwipeLeft();
    }
  }

  void _handleDragCancel() {
    setState(() {
      _isDragging = false;
      _dragOffset = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
              border: Border.all(color: AppColors.accentBorder, width: 1),
            ),
          ),
        ),
        GestureDetector(
          onHorizontalDragUpdate: _handleDragUpdate,
          onHorizontalDragEnd: _handleDragEnd,
          onHorizontalDragCancel: _handleDragCancel,
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(end: _dragOffset),
            duration: _isDragging
                ? Duration.zero
                : const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            builder: (context, offset, child) {
              final angle = (offset / 1600).clamp(-0.14, 0.14);
              final rightOpacity = ((offset - 16) / 80).clamp(0.0, 1.0);
              final leftOpacity = ((-offset - 16) / 80).clamp(0.0, 1.0);

              return Transform.translate(
                offset: Offset(offset, 0),
                child: Transform.rotate(
                  angle: angle,
                  child: Stack(
                    children: [
                      child!,
                      if (rightOpacity > 0)
                        Positioned(
                          top: AppSpacing.space16,
                          left: AppSpacing.space16,
                          child: Opacity(
                            opacity: rightOpacity,
                            child: const _SwipeStampOverlay(
                              label: 'VALID',
                              icon: Icons.check_circle_outline_rounded,
                              backgroundColor: AppColors.successBg,
                              borderColor: AppColors.successBorder,
                              foregroundColor: AppColors.success,
                            ),
                          ),
                        ),
                      if (leftOpacity > 0)
                        Positioned(
                          top: AppSpacing.space16,
                          right: AppSpacing.space16,
                          child: Opacity(
                            opacity: leftOpacity,
                            child: const _SwipeStampOverlay(
                              label: 'TOLAK',
                              icon: Icons.cancel_outlined,
                              backgroundColor: AppColors.dangerBg,
                              borderColor: AppColors.dangerBorder,
                              foregroundColor: AppColors.danger,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
            child: _PendaftarCardContent(
              pendaftar: widget.pendaftar,
              activeDocIndex: widget.activeDocIndex,
              onTapDokumen: widget.onTapDokumen,
            ),
          ),
        ),
      ],
    );
  }
}

class _SwipeStampOverlay extends StatelessWidget {
  const _SwipeStampOverlay({
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.borderColor,
    required this.foregroundColor,
  });

  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color borderColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space12,
        vertical: AppSpacing.space8,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foregroundColor),
          const SizedBox(width: AppSpacing.space4),
          Text(
            label,
            style: AppTextStyles.labelCompact.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _PendaftarCardContent extends StatelessWidget {
  const _PendaftarCardContent({
    required this.pendaftar,
    required this.activeDocIndex,
    required this.onTapDokumen,
  });

  final Pendaftar pendaftar;
  final int activeDocIndex;
  final ValueChanged<int> onTapDokumen;

  @override
  Widget build(BuildContext context) {
    final berkasVariant = switch (pendaftar.statusBerkas) {
      StatusBerkas.masukKuota => PvBadgeVariant.approved,
      StatusBerkas.perluRevisi => PvBadgeVariant.rejected,
      StatusBerkas.diajukan => PvBadgeVariant.pending,
      StatusBerkas.lainnya => PvBadgeVariant.neutral,
    };
    final minimumTercapai = pendaftar.npdTerbit >= pendaftar.kuotaMinimum;

    return PvCard(
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(pendaftar.nama, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.space4),
          Text(
            'No. Pendaftaran ${pendaftar.noPendaftaran} \u00b7 ${pendaftar.peminatan}',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: AppSpacing.space12),
          Row(
            children: [
              Expanded(
                child: PvCard(
                  padding: const EdgeInsets.all(AppSpacing.space12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Berkas', style: AppTextStyles.caption),
                      const SizedBox(height: AppSpacing.space8),
                      PvBadge(
                        label: pendaftar.statusBerkas.label,
                        variant: berkasVariant,
                        compact: true,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.space12),
              Expanded(
                child: PvCard(
                  padding: const EdgeInsets.all(AppSpacing.space12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'NPD terbit / kuota min.',
                        style: AppTextStyles.caption,
                      ),
                      const SizedBox(height: AppSpacing.space8),
                      PvBadge(
                        label: '${pendaftar.npdTerbit} / ${pendaftar.kuotaMinimum}',
                        variant: minimumTercapai ? PvBadgeVariant.approved : PvBadgeVariant.pending,
                        compact: true,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space12),
          _InfoRow(label: 'Nama sesuai KTP', value: pendaftar.nama),
          const SizedBox(height: AppSpacing.space8),
          _InfoRow(label: 'NIK', value: pendaftar.nik),
          const SizedBox(height: AppSpacing.space8),
          _InfoRow(label: 'Peminatan', value: pendaftar.peminatan),
          const SizedBox(height: AppSpacing.space16),
          Text(
            'Dokumen ${activeDocIndex + 1} dari ${pendaftar.dokumen.length} \u00b7 ketuk untuk memperbesar',
            style: AppTextStyles.labelCompact,
          ),
          const SizedBox(height: AppSpacing.space8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < pendaftar.dokumen.length; i++) ...[
                Expanded(
                  child: _FastVerifyDocThumbnail(
                    dokumen: pendaftar.dokumen[i],
                    namaPendaftar: pendaftar.nama,
                    isActive: i == activeDocIndex,
                    onTap: () => onTapDokumen(i),
                  ),
                ),
                if (i < pendaftar.dokumen.length - 1)
                  const SizedBox(width: AppSpacing.space8),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 4,
          child: Text(label, style: AppTextStyles.caption),
        ),
        const SizedBox(width: AppSpacing.space12),
        Expanded(
          flex: 6,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _FastVerifyDocThumbnail extends StatelessWidget {
  const _FastVerifyDocThumbnail({
    required this.dokumen,
    required this.namaPendaftar,
    required this.isActive,
    required this.onTap,
  });

  final DokumenPendaftar dokumen;
  final String namaPendaftar;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor =
        isActive ? AppColors.documentPreview : AppColors.surfaceSubtle;
    final borderColor = isActive ? AppColors.primary : AppColors.border;

    final statusColor = switch (dokumen.status) {
      StatusDokumen.valid => AppColors.success,
      StatusDokumen.ditolak => AppColors.danger,
      StatusDokumen.belum => AppColors.textSecondary,
    };
    final statusSuffix = switch (dokumen.status) {
      StatusDokumen.valid => ' \u2713',
      StatusDokumen.ditolak => ' \u2715',
      StatusDokumen.belum => '',
    };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 64,
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.space8),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
              border: Border.all(
                color: borderColor,
                width: isActive ? 1.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dokumen.judulHeader,
                  style: AppTextStyles.micro.copyWith(
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.space4),
                Text(
                  namaPendaftar,
                  style: AppTextStyles.micro.copyWith(
                    fontSize: 9,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const Spacer(),
                Container(
                  height: 3,
                  width: 36,
                  decoration: BoxDecoration(
                    color: AppColors.borderStrong,
                    borderRadius: BorderRadius.circular(AppSpacing.space4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.space4),
          RichText(
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            text: TextSpan(
              style: AppTextStyles.micro.copyWith(
                color: isActive ? AppColors.textPrimary : AppColors.textSecondary,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
              ),
              children: [
                TextSpan(text: dokumen.kode),
                if (statusSuffix.isNotEmpty)
                  TextSpan(
                    text: statusSuffix,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
