import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/pv_app_bar.dart';
import '../../../../core/widgets/pv_badge.dart';
import '../../../../core/widgets/pv_card.dart';
import '../../../../core/widgets/pv_toast.dart';
import '../../../../data/repository.dart';
import '../../../../data/repository_scope.dart';
import '../../../../system/widgets/tanpa_koneksi_screen.dart';
import '../../../fast_verify_berkas/fast_verify_berkas.dart';
import '../../../verifikasi_pembayaran/verifikasi_pembayaran.dart';

/// HM-29 · Fast Verify Pembayaran: antrean tagihan yang lolos gerbang ganda (`siap=1`, BR-74),
/// satu kartu per tagihan; keputusan langsung dikirim ke API.
class KartuTagihanScreen extends StatefulWidget {
  const KartuTagihanScreen({
    super.key,
    this.onKembaliDashboard,
    this.onLihatPendaftaran,
  });

  final VoidCallback? onKembaliDashboard;
  final VoidCallback? onLihatPendaftaran;

  @override
  State<KartuTagihanScreen> createState() => _KartuTagihanScreenState();
}

class _KartuTagihanScreenState extends State<KartuTagihanScreen> {
  late PvRepository _repo;
  List<String>? _queue;
  TagihanPembayaran? _tagihan;
  Object? _galat;
  bool _dimuat = false;
  int _index = 0;
  int _lunas = 0;
  int _ditolak = 0;
  int _dilewati = 0;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _repo = RepositoryScope.of(context);
    if (!_dimuat) {
      _dimuat = true;
      _muatAntrean();
    }
  }

  bool get _selesai => _queue != null && _index >= _queue!.length;

  Future<void> _muatAntrean() async {
    if (_galat != null) setState(() => _galat = null);
    try {
      final items = await _repo.antreanPembayaran(siap: true);
      if (!mounted) return;
      setState(() => _queue = [for (final i in items) i.kodeReferensi]);
      if (items.isNotEmpty) await _muatTagihan();
    } catch (e) {
      if (mounted) setState(() => _galat = e);
    }
  }

  Future<void> _muatTagihan() async {
    if (_galat != null) setState(() => _galat = null);
    try {
      final t = await _repo.detailTagihan(_queue![_index]);
      if (!mounted) return;
      setState(() => _tagihan = t);
      if (t.statusPembayaran != StatusPembayaran.menungguVerifikasi) {
        _dilewati += 1; // sudah diputuskan pihak lain
        await _next();
      }
    } catch (e) {
      if (mounted) setState(() => _galat = e);
    }
  }

  Future<void> _next() async {
    setState(() {
      _index += 1;
      _tagihan = null;
    });
    if (!_selesai) await _muatTagihan();
  }

  Future<void> _putuskan(Future<void> Function() aksi, String pesan, {required bool lunas}) async {
    setState(() => _busy = true);
    try {
      await aksi();
      if (!mounted) return;
      lunas ? _lunas++ : _ditolak++;
      PvToast.show(context, pesan, type: lunas ? PvToastType.success : PvToastType.error);
      await _next();
    } catch (e) {
      if (mounted) await tanganiGalat(context, e, muatUlang: _muatTagihan);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _handleLunas() async {
    final tagihan = _tagihan;
    if (_busy || tagihan == null) return;
    // BR-39 gerbang ganda: Lunas hanya boleh jika berkas sudah Masuk Kuota.
    if (tagihan.statusBerkas != StatusBerkasPembayaran.valid) {
      _dilewati += 1;
      PvToast.show(context, '${tagihan.nama} dilewati · ${tagihan.pesanGerbang ?? 'gerbang ganda belum terpenuhi'}',
          type: PvToastType.error);
      await _next();
      return;
    }
    if (!await KonfirmasiLunasDialog.show(context, tagihan) || !mounted) return; // HM-30
    await _putuskan(() => _repo.tandaiLunas(tagihan), '${tagihan.nama} · ${tagihan.keperluan} Lunas', lunas: true);
  }

  Future<void> _handleTolak() async {
    final tagihan = _tagihan;
    if (_busy || tagihan == null) return;
    final result = await TolakPembayaranSheet.show(context, alasanBaku: tagihan.alasanBaku);
    if (!mounted || result == null) return;
    await _putuskan(
      () => _repo.tolakPembayaran(tagihan, alasan: result.alasan, catatan: result.catatan),
      '${tagihan.nama} · pembayaran ditolak',
      lunas: false,
    );
  }

  void _openBukti() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ZoomBuktiTransferScreen(tagihan: _tagihan!)),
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

    if (_galat != null) {
      return Scaffold(
        appBar: const PvAppBar(title: 'Fast Verify Pembayaran'),
        body: TanpaKoneksiScreen(onRetry: _queue == null ? _muatAntrean : _muatTagihan),
      );
    }
    final tagihan = _tagihan;
    if (_queue == null || tagihan == null) {
      return const Scaffold(
        appBar: PvAppBar(title: 'Fast Verify Pembayaran'),
        body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }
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
                totalCount: _queue!.length,
                categoryLabel: 'Pembayaran',
              ),
              const SizedBox(height: AppSpacing.space16),
              Dismissible(
                key: ValueKey(_index),
                confirmDismiss: (direction) async {
                  if (direction == DismissDirection.startToEnd) {
                    await _handleLunas();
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
                          label: berkasValid ? 'Masuk Kuota' : 'Belum lolos gerbang ganda',
                          variant: berkasValid
                              ? PvBadgeVariant.approved
                              : PvBadgeVariant.rejected,
                          compact: true,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space12),
                      DataTagihanSection(tagihan: tagihan),
                      const SizedBox(height: AppSpacing.space12),
                      if (tagihan.buktiId != null)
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
