import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_app_bar.dart';
import '../../../../core/widgets/pv_button.dart';
import '../../../../core/widgets/pv_toast.dart';
import '../../../../data/repository.dart';
import '../../../../data/repository_scope.dart';
import '../../../../system/widgets/tanpa_koneksi_screen.dart';
import '../../domain/models/tagihan_pembayaran.dart';
import '../widgets/bukti_transfer_section.dart';
import '../widgets/data_tagihan_section.dart';
import '../widgets/konfirmasi_lunas_dialog.dart';
import '../widgets/konfirmasi_tolak_pembayaran_dialog.dart';
import '../widgets/pembayaran_status_banner.dart';
import '../widgets/pendaftar_header_card.dart';
import '../widgets/riwayat_keputusan_section.dart';
import '../widgets/status_berkas_pembayaran_row.dart';
import '../widgets/tolak_pembayaran_sheet.dart';
import 'lunas_tersimpan_widget.dart';
import 'zoom_bukti_transfer_screen.dart';

/// HM-25–HM-28 · Detail Verifikasi Pembayaran (`/verifikasi-pembayaran/{kode_referensi}`).
/// Tandai Lunas hanya bila lolos gerbang ganda (BR-39); konflik versi → 409 → muat ulang.
class DetailPembayaranScreen extends StatefulWidget {
  const DetailPembayaranScreen({super.key, required this.kodeReferensi});

  final String kodeReferensi;

  @override
  State<DetailPembayaranScreen> createState() => _DetailPembayaranScreenState();
}

class _DetailPembayaranScreenState extends State<DetailPembayaranScreen> {
  late PvRepository _repo;
  TagihanPembayaran? _tagihan;
  Object? _galat;
  bool _sibuk = false;
  bool _dimuat = false;
  String? _pesanTersimpan;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _repo = RepositoryScope.of(context);
    if (!_dimuat) {
      _dimuat = true;
      _muat();
    }
  }

  Future<void> _muat() async {
    if (_galat != null) setState(() => _galat = null);
    try {
      final t = await _repo.detailTagihan(widget.kodeReferensi);
      if (mounted) setState(() => _tagihan = t);
    } catch (e) {
      if (mounted) setState(() => _galat = e);
    }
  }

  Future<void> _jalankan(Future<void> Function() aksi, String pesan, {bool lunas = false}) async {
    setState(() => _sibuk = true);
    try {
      await aksi();
      if (!mounted) return;
      if (lunas) {
        setState(() => _pesanTersimpan = pesan);
        LunasTersimpanWidget.showSnackbar(context, message: pesan);
      } else {
        PvToast.show(context, pesan, type: PvToastType.error);
      }
      await _muat();
    } catch (e) {
      if (mounted) await tanganiGalat(context, e, muatUlang: _muat);
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  Future<void> _handleTandaiLunas() async {
    final t = _tagihan!;
    if (!await KonfirmasiLunasDialog.show(context, t) || !mounted) return;
    await _jalankan(
      () => _repo.tandaiLunas(t),
      t.isSemester ? '${t.keperluan} ${t.nama} Lunas' : 'Lunas · NPD terbit · tagihan Semester 1 terbit',
      lunas: true,
    );
  }

  Future<void> _handleTolak() async {
    final t = _tagihan!;
    final result = await TolakPembayaranSheet.show(context, alasanBaku: t.alasanBaku);
    if (!mounted || result == null) return;
    final ringkasan = [...result.labelAlasan, ?result.catatan];
    final confirmed = await KonfirmasiTolakPembayaranDialog.show(context, tagihan: t, alasan: ringkasan);
    if (!mounted || !confirmed) return;
    await _jalankan(
      () => _repo.tolakPembayaran(t, alasan: result.alasan, catatan: result.catatan),
      'Pembayaran ditolak · tersimpan',
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = _tagihan;
    final Widget isi;
    if (_galat != null) {
      isi = TanpaKoneksiScreen(onRetry: _muat);
    } else if (t == null) {
      isi = const Center(child: CircularProgressIndicator(color: AppColors.primary));
    } else {
      isi = _isi(t);
    }
    return Scaffold(appBar: const PvAppBar(title: 'Verifikasi Pembayaran'), body: isi);
  }

  Widget _isi(TagihanPembayaran t) {
    final isMenunggu = t.statusPembayaran == StatusPembayaran.menungguVerifikasi;
    final isLunas = t.statusPembayaran == StatusPembayaran.lunas;
    final isDitolak = t.statusPembayaran == StatusPembayaran.ditolak;
    final lolosGerbang = t.statusBerkas == StatusBerkasPembayaran.valid;

    return RefreshIndicator(
      onRefresh: _muat,
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.space20),
        children: [
          PendaftarHeaderCard(nama: t.nama, subtitle: t.headerSubtitle),
          const SizedBox(height: AppSpacing.space12),
          StatusBerkasPembayaranRow(tagihan: t),
          const SizedBox(height: AppSpacing.space16),
          DataTagihanSection(tagihan: t),
          if (t.buktiId != null) ...[
            const SizedBox(height: AppSpacing.space16),
            BuktiTransferSection(
              nominalLabel: t.nominalThumbnail,
              onTap: () => Navigator.of(context).push<void>(
                MaterialPageRoute(builder: (_) => ZoomBuktiTransferScreen(tagihan: t)),
              ),
            ),
          ],
          if ((isLunas || isDitolak) && (t.bannerText ?? '').isNotEmpty) ...[
            const SizedBox(height: AppSpacing.space16),
            PembayaranStatusBanner(message: t.bannerText!, isRejected: isDitolak),
          ],
          const SizedBox(height: AppSpacing.space16),
          RiwayatKeputusanSection(entries: t.riwayat),
          if (isMenunggu) ...[
            const SizedBox(height: AppSpacing.space16),
            if (!lolosGerbang) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(Icons.info_outline_rounded, size: 16, color: AppColors.textSecondary),
                  ),
                  const SizedBox(width: AppSpacing.space8),
                  Expanded(
                    child: Text(
                      t.pesanGerbang ?? 'Tandai Lunas nonaktif — berkas belum Masuk Kuota (gerbang ganda).',
                      style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space12),
            ],
            Row(
              children: [
                Expanded(
                  child: PvButton(
                    label: 'Tolak',
                    variant: PvButtonVariant.danger,
                    size: PvButtonSize.large,
                    onPressed: _sibuk ? null : _handleTolak,
                  ),
                ),
                const SizedBox(width: AppSpacing.space12),
                Expanded(
                  child: PvButton(
                    label: 'Tandai Lunas',
                    variant: PvButtonVariant.primary,
                    size: PvButtonSize.large,
                    isLoading: _sibuk,
                    onPressed: lolosGerbang ? _handleTandaiLunas : null,
                  ),
                ),
              ],
            ),
          ],
          if (isLunas && _pesanTersimpan != null) ...[
            const SizedBox(height: AppSpacing.space16),
            Align(alignment: Alignment.centerLeft, child: LunasTersimpanWidget(message: _pesanTersimpan!)),
          ],
          const SizedBox(height: AppSpacing.space12),
        ],
      ),
    );
  }
}
