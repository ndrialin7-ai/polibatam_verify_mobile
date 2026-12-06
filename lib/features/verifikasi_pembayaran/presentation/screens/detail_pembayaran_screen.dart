import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_app_bar.dart';
import '../../../../core/widgets/pv_badge.dart';
import '../../../../core/widgets/pv_button.dart';
import '../../../../core/widgets/pv_toast.dart';
import '../../../../system/widgets/konflik_409_screen.dart';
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

/// HM-25 (VK1, VK3, VK4, VK5, VK6) · Detail Verifikasi Pembayaran Admin Keuangan.
///
/// Menangani seluruh state verifikasi pembayaran:
/// - VK1: Siap diputuskan (Berkas Valid, Pembayaran Menunggu Verifikasi)
/// - VK2: Ketuk bukti transfer → [ZoomBuktiTransferScreen]
/// - VK3: Konfirmasi Tandai Lunas → [KonfirmasiLunasDialog]
/// - VK4: Lunas tersimpan · NPD terbit (Biaya Formulir)
/// - VK5: Gerbang ganda (Berkas belum Valid → Tandai Lunas nonaktif, BR-39)
/// - VK6: Pembayaran Semester 2 (Lunas · Aktif Semester 2)
class DetailPembayaranScreen extends StatefulWidget {
  const DetailPembayaranScreen({
    super.key,
    required this.tagihan,
    this.showSavedToastOnOpen = false,
    this.openKonfirmasiLunasOnOpen = false,
    this.simulateConflict409 = false,
  });

  final TagihanPembayaran tagihan;
  final bool showSavedToastOnOpen;
  final bool openKonfirmasiLunasOnOpen;
  final bool simulateConflict409;

  @override
  State<DetailPembayaranScreen> createState() => _DetailPembayaranScreenState();
}

class _DetailPembayaranScreenState extends State<DetailPembayaranScreen> {
  late TagihanPembayaran _tagihan;
  String? _savedToastMessage;

  bool get _berkasSudahValid =>
      _tagihan.statusBerkas == StatusBerkasPembayaran.valid;

  @override
  void initState() {
    super.initState();
    _tagihan = widget.tagihan;
    if (widget.showSavedToastOnOpen &&
        _tagihan.statusPembayaran == StatusPembayaran.lunas) {
      _savedToastMessage = _buildLunasToastMessage(_tagihan);
    }
    if (widget.openKonfirmasiLunasOnOpen &&
        _tagihan.statusPembayaran == StatusPembayaran.menungguVerifikasi &&
        _berkasSudahValid) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _handleTandaiLunas();
      });
    }
  }

  String _buildLunasToastMessage(TagihanPembayaran tagihan) {
    if (tagihan.isSemester2) {
      return 'Semester 2 ${tagihan.nama} Lunas';
    }
    if (tagihan.jenisTagihan == JenisTagihan.semester) {
      final npd = tagihan.npd ?? tagihan.npdKandidat;
      return 'Lunas \u00b7 NPD $npd terbit \u00b7 Semester 1 aktif';
    }
    return 'Lunas \u00b7 NPD terbit \u00b7 tagihan Semester 1 terbit';
  }

  Future<void> _openZoomBuktiTransfer() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => ZoomBuktiTransferScreen(tagihan: _tagihan),
      ),
    );
  }

  Future<void> _handleConflict409() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => const Konflik409Screen()),
    );
  }

  Future<void> _handleTandaiLunas() async {
    if (!_berkasSudahValid) return;

    final confirmed = await KonfirmasiLunasDialog.show(context, _tagihan);
    if (!mounted || !confirmed) return;

    if (widget.simulateConflict409) {
      await _handleConflict409();
      return;
    }

    final npdTerbit = _tagihan.npd ?? _tagihan.npdKandidat;
    final banner = _tagihan.isSemester2
        ? 'Status semester diperbarui \u00b7 Semester 2 aktif'
        : 'Lunas \u00b7 NPD $npdTerbit terbit';
    final deskripsiRiwayat = _tagihan.isSemester2
        ? 'Pembayaran Semester 2 diterima \u00b7 Semester 2 aktif'
        : _tagihan.jenisTagihan == JenisTagihan.semester
            ? 'Pembayaran Semester 1 diterima \u00b7 NPD terbit'
            : 'Tagihan formulir Lunas \u00b7 NPD $npdTerbit terbit';

    final updatedTagihan = _tagihan.copyWith(
      statusPembayaran: StatusPembayaran.lunas,
      statusDaftarLabel: 'Lunas',
      statusDaftarBadgeVariant: PvBadgeVariant.approved,
      npd: npdTerbit,
      bannerText: banner,
      riwayat: [
        ..._tagihan.riwayat,
        RiwayatPembayaranEntry(
          waktu: 'Budi Santoso \u00b7 19 Nov 2026 09:15',
          deskripsi: deskripsiRiwayat,
        ),
      ],
    );

    final toastMessage = _buildLunasToastMessage(updatedTagihan);

    setState(() {
      _tagihan = updatedTagihan;
      _savedToastMessage = toastMessage;
    });

    LunasTersimpanWidget.showSnackbar(context, message: toastMessage);
  }

  Future<void> _handleTolak() async {
    final result = await TolakPembayaranSheet.show(context);
    if (!mounted || result == null) return;

    final ringkasanAlasan = [
      ...result.alasan,
      if (result.catatan != null && result.catatan!.isNotEmpty) result.catatan!,
    ];

    final confirmed = await KonfirmasiTolakPembayaranDialog.show(
      context,
      tagihan: _tagihan,
      alasan: ringkasanAlasan,
    );
    if (!mounted || !confirmed) return;

    if (widget.simulateConflict409) {
      await _handleConflict409();
      return;
    }

    final alasanGabungan = ringkasanAlasan.join(', ');
    setState(() {
      _tagihan = _tagihan.copyWith(
        statusPembayaran: StatusPembayaran.ditolak,
        statusDaftarLabel: 'Ditolak',
        statusDaftarBadgeVariant: PvBadgeVariant.rejected,
        bannerText: 'Pembayaran Ditolak \u00b7 $alasanGabungan',
        alasanPenolakan: result.alasan,
        catatanPenolakan: result.catatan,
        riwayat: [
          ..._tagihan.riwayat,
          RiwayatPembayaranEntry(
            waktu: 'Yuliana Siregar \u00b7 19 Nov 2026 09:15 WIB',
            deskripsi: 'Pembayaran Ditolak \u00b7 $alasanGabungan',
          ),
        ],
      );
      _savedToastMessage = null;
    });
    PvToast.show(context, 'Pembayaran ditolak · tersimpan',
        type: PvToastType.error);
  }

  @override
  Widget build(BuildContext context) {
    final isMenunggu =
        _tagihan.statusPembayaran == StatusPembayaran.menungguVerifikasi;
    final isLunas = _tagihan.statusPembayaran == StatusPembayaran.lunas;
    final isDitolak = _tagihan.statusPembayaran == StatusPembayaran.ditolak;

    return Scaffold(
      appBar: const PvAppBar(title: 'Verifikasi Pembayaran'),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.space20),
        children: [
          PendaftarHeaderCard(
            nama: _tagihan.nama,
            subtitle: _tagihan.headerSubtitle,
          ),
          const SizedBox(height: AppSpacing.space12),
          StatusBerkasPembayaranRow(tagihan: _tagihan),
          const SizedBox(height: AppSpacing.space16),
          DataTagihanSection(tagihan: _tagihan),
          const SizedBox(height: AppSpacing.space16),
          BuktiTransferSection(
            nominalLabel: _tagihan.nominalThumbnail,
            onTap: _openZoomBuktiTransfer,
          ),
          if ((isLunas || isDitolak) &&
              _tagihan.bannerText != null &&
              _tagihan.bannerText!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.space16),
            PembayaranStatusBanner(
              message: _tagihan.bannerText!,
              isRejected: isDitolak,
            ),
          ],
          const SizedBox(height: AppSpacing.space16),
          RiwayatKeputusanSection(
            entries: _tagihan.riwayat,
            emptyText: !_berkasSudahValid && isMenunggu
                ? 'Tandai Lunas nonaktif \u2014 berkas belum Valid (gerbang ganda)'
                : 'Belum ada keputusan pembayaran',
          ),
          if (isMenunggu) ...[
            const SizedBox(height: AppSpacing.space16),
            if (!_berkasSudahValid && _tagihan.riwayat.isNotEmpty) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.schedule_rounded,
                      size: 16,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space8),
                  Expanded(
                    child: Text(
                      'Tandai Lunas nonaktif \u2014 berkas belum Valid (gerbang ganda)',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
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
                    onPressed: _handleTolak,
                  ),
                ),
                const SizedBox(width: AppSpacing.space12),
                Expanded(
                  child: PvButton(
                    label: 'Tandai Lunas',
                    variant: PvButtonVariant.primary,
                    size: PvButtonSize.large,
                    onPressed: _berkasSudahValid ? _handleTandaiLunas : null,
                  ),
                ),
              ],
            ),
          ],
          if (isLunas && _savedToastMessage != null) ...[
            const SizedBox(height: AppSpacing.space16),
            Align(
              alignment: Alignment.centerLeft,
              child: LunasTersimpanWidget(message: _savedToastMessage!),
            ),
          ],
          const SizedBox(height: AppSpacing.space12),
        ],
      ),
    );
  }
}
