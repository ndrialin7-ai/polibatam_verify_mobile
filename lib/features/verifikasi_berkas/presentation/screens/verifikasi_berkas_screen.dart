import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/pv_app_bar.dart';
import '../../../../core/widgets/pv_bottom_sheet.dart';
import '../../../../core/widgets/pv_button.dart';
import '../../../../core/widgets/pv_toast.dart';
import '../../../../data/repository.dart';
import '../../../../data/repository_scope.dart';
import '../../../../system/widgets/tanpa_koneksi_screen.dart';
import '../../domain/models/pendaftar.dart';
import '../widgets/berkas_perlu_revisi_banner.dart';
import '../widgets/checklist_valid_sheet.dart';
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

/// HM-08–HM-15 · Verifikasi Berkas satu pendaftar (`/verifikasi-berkas/{id}`).
/// Setiap keputusan langsung dikirim ke API dengan `versi`; 409 → layar konflik lalu muat ulang.
class VerifikasiBerkasScreen extends StatefulWidget {
  const VerifikasiBerkasScreen({super.key, required this.pendaftaranId});

  final int pendaftaranId;

  @override
  State<VerifikasiBerkasScreen> createState() => _VerifikasiBerkasScreenState();
}

class _VerifikasiBerkasScreenState extends State<VerifikasiBerkasScreen> {
  late PvRepository _repo;
  Pendaftar? _pendaftar;
  Object? _galat;
  bool _sibuk = false;
  bool _dimuat = false;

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
      final p = await _repo.detailBerkas(widget.pendaftaranId);
      if (mounted) setState(() => _pendaftar = p);
    } catch (e) {
      if (mounted) setState(() => _galat = e);
    }
  }

  bool _bisaDiputuskan(DokumenPendaftar d) =>
      _pendaftar!.statusBerkas == StatusBerkas.diajukan && d.status == StatusDokumen.belum;

  Future<void> _openZoomDokumen(int index) async {
    final p = _pendaftar!;
    final result = await Navigator.of(context).push<ZoomDokumenResult>(
      MaterialPageRoute(
        builder: (_) => ZoomDokumenScreen(
          pendaftar: p,
          initialIndex: index,
          showVerificationActions: _bisaDiputuskan(p.dokumen[index]),
        ),
      ),
    );
    if (!mounted || result == null) return;
    if (result.action == ZoomDokumenAction.valid) {
      await _tandaiValid(result.dokumenIndex);
    } else {
      await _tolak(result.dokumenIndex);
    }
  }

  Future<void> _openDokumenActionSheet(int index) async {
    final doc = _pendaftar!.dokumen[index];
    final bisa = _bisaDiputuskan(doc);
    final action = await PvBottomSheet.show<String>(
      context,
      title: 'Aksi Dokumen · ${doc.kode}',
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
          if (bisa) ...[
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
        ],
      ),
    );
    if (!mounted || action == null) return;
    switch (action) {
      case 'zoom':
        await _openZoomDokumen(index);
      case 'valid':
        await _tandaiValid(index);
      case 'tolak':
        await _tolak(index);
    }
  }

  Future<void> _tandaiValid(int index) async {
    final doc = _pendaftar!.dokumen[index];
    if (!await ChecklistValidSheet.show(context, doc) || !mounted) return;
    await _putuskan(index, valid: true);
  }

  Future<void> _tolak(int index) async {
    final doc = _pendaftar!.dokumen[index];
    final result = await TolakDokumenSheet.show(context, jenisDokumen: doc.kode, kriteria: doc.kriteria);
    if (!mounted || result == null) return;
    await _putuskan(
      index,
      valid: false,
      kriteriaTerpenuhi: result.kriteriaTerpenuhi,
      catatan: result.catatan,
      alasan: result.alasan,
    );
  }

  Future<void> _putuskan(
    int index, {
    required bool valid,
    List<int> kriteriaTerpenuhi = const [],
    String? catatan,
    List<String> alasan = const [],
  }) async {
    final p = _pendaftar!;
    setState(() => _sibuk = true);
    try {
      final baru = await _repo.putuskanDokumen(p.id, p.dokumen[index],
          valid: valid, kriteriaTerpenuhi: kriteriaTerpenuhi, catatan: catatan);
      if (!mounted) return;
      final docs = List<DokumenPendaftar>.from(_pendaftar!.dokumen);
      docs[index] = baru.copyWith(alasanPenolakan: alasan, catatanPenolakan: catatan);
      setState(() => _pendaftar = _pendaftar!.copyWith(dokumen: docs));
      PvToast.show(
        context,
        valid ? '${baru.kode} ditandai Valid' : '${baru.kode} ditolak',
        type: valid ? PvToastType.success : PvToastType.error,
      );
    } catch (e) {
      if (mounted) await tanganiGalat(context, e, muatUlang: _muat);
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  Future<void> _handleSelesaikan() async {
    final p = _pendaftar!;
    if (!p.semuaDiputuskan) {
      PvToast.show(context, 'Putuskan semua dokumen terlebih dahulu.', type: PvToastType.error);
      return;
    }
    final confirmed = p.adaDokumenDitolak
        ? await KonfirmasiTolakDialog.show(context, p)
        : await VerifikasiKonfirmasiDialog.show(context, p);
    if (!confirmed || !mounted) return;

    setState(() => _sibuk = true);
    try {
      final status = await _repo.selesaikanVerifikasi(p.id);
      if (!mounted) return;
      PvToast.show(context, 'Keputusan tersimpan · ${status.label}');
      await _muat();
    } catch (e) {
      if (mounted) await tanganiGalat(context, e, muatUlang: _muat);
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = _pendaftar;
    final Widget isi;
    if (_galat != null) {
      isi = TanpaKoneksiScreen(onRetry: _muat);
    } else if (p == null) {
      isi = const Center(child: CircularProgressIndicator(color: AppColors.primary));
    } else {
      isi = _isi(p);
    }
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const PvAppBar(title: 'Verifikasi Berkas'),
      body: SafeArea(top: false, child: isi),
    );
  }

  Widget _isi(Pendaftar p) {
    final isDiajukan = p.statusBerkas == StatusBerkas.diajukan;
    return RefreshIndicator(
      onRefresh: _muat,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VerifikasiHeaderCard(nama: p.nama, noPendaftaran: p.noPendaftaran, peminatan: p.peminatan),
            const SizedBox(height: AppSpacing.space12),
            VerifikasiStatusKuotaRow(pendaftar: p),
            const SizedBox(height: AppSpacing.space16),
            VerifikasiDataFormulirCard(pendaftar: p),
            const SizedBox(height: AppSpacing.space16),
            VerifikasiDokumenSection(
              pendaftar: p,
              showStatusInline: true,
              onTapDokumen: _openZoomDokumen,
              onLongPressDokumen: isDiajukan ? _openDokumenActionSheet : null,
            ),
            if (p.statusBerkas == StatusBerkas.perluRevisi) ...[
              const SizedBox(height: AppSpacing.space12),
              const BerkasPerluRevisiBanner(),
            ],
            if (p.statusBerkas == StatusBerkas.masukKuota) ...[
              const SizedBox(height: AppSpacing.space12),
              VerifikasiKuotaBanner(pendaftar: p),
            ],
            const SizedBox(height: AppSpacing.space16),
            VerifikasiRiwayatSection(pendaftar: p),
            if (isDiajukan) ...[
              const SizedBox(height: AppSpacing.space20),
              PvButton(
                label: 'Selesaikan verifikasi',
                variant: PvButtonVariant.primary,
                size: PvButtonSize.large,
                isFullWidth: true,
                isLoading: _sibuk,
                onPressed: _handleSelesaikan,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
