import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/pv_app_bar.dart';
import '../../../../core/widgets/pv_badge.dart';
import '../../../../core/widgets/pv_card.dart';
import '../../../../core/widgets/pv_toast.dart';
import '../../../fast_verify_berkas/fast_verify_berkas.dart';
import '../../../verifikasi_pembayaran/verifikasi_pembayaran.dart';

/// HM-29 · Fast Verify Pembayaran: periksa antrean tagihan satu per satu.
class KartuTagihanScreen extends StatefulWidget {
  const KartuTagihanScreen({
    super.key,
    this.initialQueue,
    this.onKembaliDashboard,
    this.onLihatPendaftaran,
  });

  final List<TagihanPembayaran>? initialQueue;
  final VoidCallback? onKembaliDashboard;
  final VoidCallback? onLihatPendaftaran;

  @override
  State<KartuTagihanScreen> createState() => _KartuTagihanScreenState();
}

class _KartuTagihanScreenState extends State<KartuTagihanScreen> {
  late final List<TagihanPembayaran> _queue;
  int _index = 0;
  int _lunas = 0;
  int _ditolak = 0;
  int _dilewati = 0;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _queue = (widget.initialQueue ?? TagihanPembayaran.defaultList)
        .where((t) => t.statusPembayaran == StatusPembayaran.menungguVerifikasi)
        .toList();
  }

  TagihanPembayaran get _current => _queue[_index];
  bool get _selesai => _index >= _queue.length;

  void _next() => setState(() => _index += 1);

  void _handleLunas() {
    if (_busy || _selesai) return;
    final tagihan = _current;
    // BR-39 gerbang ganda: Lunas hanya boleh jika berkas sudah Valid.
    if (tagihan.statusBerkas != StatusBerkasPembayaran.valid) {
      _dilewati += 1;
      PvToast.show(
        context,
        '${tagihan.nama} dilewati · berkas belum Valid',
        type: PvToastType.error,
      );
      _next();
      return;
    }
    _lunas += 1;
    PvToast.show(context, '${tagihan.nama} · ${tagihan.keperluan} Lunas');
    _next();
  }

  Future<void> _handleTolak() async {
    if (_busy || _selesai) return;
    setState(() => _busy = true);
    final tagihan = _current;
    final result = await TolakPembayaranSheet.show(context);
    if (!mounted) return;
    setState(() => _busy = false);
    if (result == null) return;
    _ditolak += 1;
    PvToast.show(
      context,
      '${tagihan.nama} · pembayaran ditolak',
      type: PvToastType.error,
    );
    _next();
  }

  void _openBukti() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ZoomBuktiTransferScreen(tagihan: _current),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_selesai) {
      return FastVerifySelesaiScreen(
        validCount: _lunas,
        perluRevisiCount: _ditolak,
        ringkasan:
            'Sesi ini: $_lunas Lunas · $_ditolak Ditolak · $_dilewati Dilewati',
        onKembaliDashboard: widget.onKembaliDashboard,
        onLihatPendaftaran: widget.onLihatPendaftaran,
      );
    }

    final tagihan = _current;
    final berkasValid = tagihan.statusBerkas == StatusBerkasPembayaran.valid;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const PvAppBar(title: 'Fast Verify Pembayaran'),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FastVerifyProgressBar(
                currentNumber: _index + 1,
                totalCount: _queue.length,
                categoryLabel: 'Pembayaran',
              ),
              const SizedBox(height: AppSpacing.space16),
              Dismissible(
                key: ValueKey(_index),
                confirmDismiss: (direction) async {
                  if (direction == DismissDirection.startToEnd) {
                    _handleLunas();
                  } else {
                    await _handleTolak();
                  }
                  return false;
                },
                background: const _SwipeBackground(
                  color: AppColors.successBg,
                  icon: Icons.check_rounded,
                  iconColor: AppColors.success,
                  alignment: Alignment.centerLeft,
                ),
                secondaryBackground: const _SwipeBackground(
                  color: AppColors.dangerBg,
                  icon: Icons.close_rounded,
                  iconColor: AppColors.danger,
                  alignment: Alignment.centerRight,
                ),
                child: PvCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PendaftarHeaderCard(
                        nama: tagihan.nama,
                        subtitle: tagihan.headerSubtitle,
                      ),
                      const SizedBox(height: AppSpacing.space12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: PvBadge(
                          label: berkasValid
                              ? 'Berkas Valid'
                              : 'Berkas belum Valid',
                          variant: berkasValid
                              ? PvBadgeVariant.approved
                              : PvBadgeVariant.rejected,
                          compact: true,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space12),
                      DataTagihanSection(tagihan: tagihan),
                      const SizedBox(height: AppSpacing.space12),
                      BuktiTransferSection(
                        nominalLabel: tagihan.nominalThumbnail,
                        onTap: _openBukti,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.space16),
              const SwipeHintBar(leftLabel: 'Tolak', rightLabel: 'Lunas'),
              const SizedBox(height: AppSpacing.space12),
              FastVerifyActionBar(
                onTolak: _handleTolak,
                onValid: _handleLunas,
                isBusy: _busy,
                tolakLabel: 'Tolak',
                validLabel: berkasValid ? 'Tandai Lunas' : 'Lewati',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.color,
    required this.icon,
    required this.iconColor,
    required this.alignment,
  });

  final Color color;
  final IconData icon;
  final Color iconColor;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space24),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      ),
      child: Icon(icon, color: iconColor, size: 32),
    );
  }
}
