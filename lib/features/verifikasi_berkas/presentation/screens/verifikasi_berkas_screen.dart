import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_app_bar.dart';
import '../../../../core/widgets/pv_bottom_sheet.dart';
import '../../../../core/widgets/pv_button.dart';
import '../../../../core/widgets/pv_toast.dart';
import '../../domain/models/pendaftar.dart';
import '../widgets/berkas_perlu_revisi_banner.dart';
import '../widgets/konfirmasi_tolak_dialog.dart';
import '../widgets/tolak_dokumen_sheet.dart';
import '../widgets/verifikasi_data_formulir_card.dart';
import '../widgets/verifikasi_dokumen_section.dart';
import '../widgets/verifikasi_header_card.dart';
import '../widgets/verifikasi_konfirmasi_dialog.dart';
import '../widgets/verifikasi_kuota_banner.dart';
import '../widgets/verifikasi_riwayat_section.dart';
import '../widgets/verifikasi_status_kuota_row.dart';
import 'zoom_dokumen_screen.dart';

/// V1, V3, V4, V5, T1–T4 · Halaman Verifikasi Berkas pendaftar.
class VerifikasiBerkasScreen extends StatefulWidget {
  const VerifikasiBerkasScreen({
    super.key,
    required this.pendaftar,
    this.showSavedSnackbarOnOpen = false,
    this.onPendaftarChanged,
  });

  final Pendaftar pendaftar;
  final bool showSavedSnackbarOnOpen;
  final ValueChanged<Pendaftar>? onPendaftarChanged;

  @override
  State<VerifikasiBerkasScreen> createState() => _VerifikasiBerkasScreenState();
}

class _VerifikasiBerkasScreenState extends State<VerifikasiBerkasScreen> {
  late Pendaftar _pendaftar;

  @override
  void initState() {
    super.initState();
    _pendaftar = widget.pendaftar;
  }

  void _updatePendaftar(Pendaftar updated) {
    setState(() {
      _pendaftar = updated;
    });
    widget.onPendaftarChanged?.call(updated);
  }

  Future<void> _openZoomDokumen(int index) async {
    final result = await Navigator.of(context).push<ZoomDokumenResult>(
      MaterialPageRoute(
        builder: (_) => ZoomDokumenScreen(
          pendaftar: _pendaftar,
          initialIndex: index,
        ),
      ),
    );
    if (!mounted || result == null) return;
    if (result.action == ZoomDokumenAction.valid) {
      _markDokumenValid(result.dokumenIndex);
    } else if (result.action == ZoomDokumenAction.tolak) {
      await _openTolakDokumenSheet(result.dokumenIndex);
    }
  }

  Future<void> _openDokumenActionSheet(int index) async {
    final doc = _pendaftar.dokumen[index];
    final action = await PvBottomSheet.show<String>(
      context,
      title: 'Aksi Dokumen \u00b7 ${doc.kode}',
      subtitle: 'Pilih tindakan untuk dokumen ${doc.kode}',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PvButton(
            label: 'Lihat / Perbesar Dokumen',
            variant: PvButtonVariant.secondary,
            isFullWidth: true,
            onPressed: () => Navigator.of(context).pop('zoom'),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvButton(
            label: 'Tandai Valid',
            variant: PvButtonVariant.primary,
            isFullWidth: true,
            onPressed: () => Navigator.of(context).pop('valid'),
          ),
          const SizedBox(height: AppSpacing.space8),
          PvButton(
            label: 'Tolak Dokumen',
            variant: PvButtonVariant.danger,
            isFullWidth: true,
            onPressed: () => Navigator.of(context).pop('tolak'),
          ),
        ],
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'zoom') {
      await _openZoomDokumen(index);
    } else if (action == 'valid') {
      _markDokumenValid(index);
    } else if (action == 'tolak') {
      await _openTolakDokumenSheet(index);
    }
  }

  void _markDokumenValid(int index) {
    final updatedDocs = List<DokumenPendaftar>.from(_pendaftar.dokumen);
    updatedDocs[index] = updatedDocs[index].copyWith(
      status: StatusDokumen.valid,
      alasanPenolakan: const [],
      clearCatatanPenolakan: true,
    );
    _updatePendaftar(_pendaftar.copyWith(dokumen: updatedDocs));
    PvToast.show(context, '${_pendaftar.dokumen[index].kode} ditandai Valid');
  }

  Future<void> _openTolakDokumenSheet(int index) async {
    final doc = _pendaftar.dokumen[index];
    final result = await TolakDokumenSheet.show(
      context,
      jenisDokumen: doc.kode,
      initialAlasan: doc.alasanPenolakan,
      initialCatatan: doc.catatanPenolakan,
    );
    if (!mounted || result == null) return;

    final updatedDocs = List<DokumenPendaftar>.from(_pendaftar.dokumen);
    updatedDocs[index] = doc.copyWith(
      status: StatusDokumen.ditolak,
      alasanPenolakan: result.alasan,
      catatanPenolakan: result.catatan,
    );
    _updatePendaftar(_pendaftar.copyWith(dokumen: updatedDocs));
    PvToast.show(context, '${doc.kode} ditolak', type: PvToastType.error);
  }

  String _buildTolakRiwayatDeskripsi() {
    final ringkasan = _pendaftar.dokumen
        .where((doc) => doc.status == StatusDokumen.ditolak)
        .map((doc) {
      final alasan = doc.alasanPenolakan.isNotEmpty
          ? doc.alasanPenolakan.join(', ')
          : 'Tidak memenuhi kriteria';
      final catatan =
          (doc.catatanPenolakan != null && doc.catatanPenolakan!.isNotEmpty)
              ? ' (${doc.catatanPenolakan})'
              : '';
      return '${doc.kode} ditolak: $alasan$catatan';
    }).join('; ');
    return 'Berkas Perlu Revisi \u00b7 $ringkasan';
  }

  Future<void> _handleSelesaikan() async {
    if (!_pendaftar.semuaDokumenDiputuskan) return;

    if (_pendaftar.adaDokumenDitolak) {
      final confirmed = await KonfirmasiTolakDialog.show(context, _pendaftar);
      if (!confirmed || !mounted) return;

      _updatePendaftar(
        _pendaftar.copyWith(
          statusBerkas: StatusBerkas.perluRevisi,
          statusKuota: StatusKuota.belumDitempatkan,
          kuotaLabel: 'Belum ditempatkan',
          riwayatWaktu: 'Rina Lestari \u00b7 18 Nov 2026 10:42',
          riwayatDeskripsi: _buildTolakRiwayatDeskripsi(),
        ),
      );
      return;
    }

    final confirmed =
        await VerifikasiKonfirmasiDialog.show(context, _pendaftar);
    if (!confirmed || !mounted) return;

    final updatedDocs = _pendaftar.dokumen
        .map((doc) => doc.copyWith(status: StatusDokumen.valid))
        .toList();

    final isWaitingList = _pendaftar.statusKuota == StatusKuota.daftarTunggu;
    _updatePendaftar(
      _pendaftar.copyWith(
        statusBerkas: StatusBerkas.valid,
        statusKuota: isWaitingList ? StatusKuota.daftarTunggu : StatusKuota.masuk,
        kuotaLabel: isWaitingList ? 'Daftar Tunggu' : 'Masuk',
        dokumen: updatedDocs,
        riwayatWaktu: 'Rina Lestari \u00b7 18 Nov 2026 10:42',
        riwayatDeskripsi: isWaitingList
            ? 'Berkas Valid (${updatedDocs.length}/${updatedDocs.length} dokumen) \u00b7 Daftar Tunggu'
            : 'Berkas Valid (${updatedDocs.length}/${updatedDocs.length} dokumen) \u00b7 Masuk Kuota',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isValid = _pendaftar.statusBerkas == StatusBerkas.valid;
    final isPerluRevisi = _pendaftar.statusBerkas == StatusBerkas.perluRevisi;
    final isDiajukan = _pendaftar.statusBerkas == StatusBerkas.diajukan;
    final isDaftarTunggu = _pendaftar.statusKuota == StatusKuota.daftarTunggu;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const PvAppBar(title: 'Verifikasi Berkas'),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              VerifikasiHeaderCard(
                nama: _pendaftar.nama,
                noPendaftaran: _pendaftar.noPendaftaran,
                peminatan: _pendaftar.peminatan,
              ),
              const SizedBox(height: AppSpacing.space12),
              VerifikasiStatusKuotaRow(pendaftar: _pendaftar),
              if (isDaftarTunggu) ...[
                const SizedBox(height: AppSpacing.space12),
                VerifikasiKuotaBanner(pendaftar: _pendaftar),
              ],
              const SizedBox(height: AppSpacing.space16),
              VerifikasiDataFormulirCard(pendaftar: _pendaftar),
              const SizedBox(height: AppSpacing.space16),
              VerifikasiDokumenSection(
                pendaftar: _pendaftar,
                showStatusInline: isDiajukan && !isDaftarTunggu,
                onTapDokumen: _openZoomDokumen,
                onLongPressDokumen:
                    isDiajukan ? _openDokumenActionSheet : null,
              ),
              if (isPerluRevisi) ...[
                const SizedBox(height: AppSpacing.space12),
                const BerkasPerluRevisiBanner(),
              ],
              if (isValid && !isDaftarTunggu) ...[
                const SizedBox(height: AppSpacing.space12),
                VerifikasiKuotaBanner(pendaftar: _pendaftar),
              ],
              const SizedBox(height: AppSpacing.space16),
              VerifikasiRiwayatSection(pendaftar: _pendaftar),
              if (!isDiajukan) ...[
                const SizedBox(height: AppSpacing.space16),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: _KeputusanTersimpanBadge(),
                ),
              ],
              if (isDiajukan) ...[
                const SizedBox(height: AppSpacing.space20),
                PvButton(
                  label: 'Selesaikan verifikasi',
                  variant: PvButtonVariant.primary,
                  size: PvButtonSize.large,
                  isFullWidth: true,
                  onPressed: _pendaftar.semuaDokumenDiputuskan
                      ? _handleSelesaikan
                      : null,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _KeputusanTersimpanBadge extends StatelessWidget {
  const _KeputusanTersimpanBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space12,
        vertical: AppSpacing.space8,
      ),
      decoration: BoxDecoration(
        color: AppColors.successBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        border: Border.all(color: AppColors.successBorder, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_rounded,
            size: 16,
            color: AppColors.success,
          ),
          const SizedBox(width: AppSpacing.space8),
          Text(
            'Keputusan tersimpan',
            style: AppTextStyles.labelCompact.copyWith(
              color: AppColors.success,
            ),
          ),
        ],
      ),
    );
  }
}
