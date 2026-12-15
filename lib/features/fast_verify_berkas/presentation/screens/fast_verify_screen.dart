import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/pv_app_bar.dart';
import '../../../../core/widgets/pv_toast.dart';
import '../../../../data/repository.dart';
import '../../../../data/repository_scope.dart';
import '../../../../system/widgets/tanpa_koneksi_screen.dart';
import '../../../penampil_berkas/penampil_berkas.dart';
import '../../../verifikasi_berkas/domain/models/pendaftar.dart';
import '../../../verifikasi_berkas/presentation/widgets/checklist_valid_sheet.dart';
import '../../../verifikasi_berkas/presentation/widgets/tolak_dokumen_sheet.dart';
import '../widgets/fast_verify_action_bar.dart';
import '../widgets/fast_verify_petunjuk_dialog.dart';
import '../widgets/fast_verify_progress_bar.dart';
import '../widgets/pendaftar_swipe_card.dart';
import '../widgets/ringkasan_pendaftar_dialog.dart';
import '../widgets/swipe_hint_bar.dart';
import 'fast_verify_selesai_screen.dart';

/// HM-16–HM-24 · Fast Verify Berkas: antrean dari API, satu kartu per dokumen.
/// Keputusan langsung dikirim ke API dan tercatat di audit, sehingga tidak ada "Urungkan" (AE-18).
class FastVerifyScreen extends StatefulWidget {
  const FastVerifyScreen({
    super.key,
    this.showGuideOnOpen = true,
    this.onKembaliDashboard,
    this.onLihatPendaftaran,
  });

  final bool showGuideOnOpen;
  final VoidCallback? onKembaliDashboard;
  final VoidCallback? onLihatPendaftaran;

  @override
  State<FastVerifyScreen> createState() => _FastVerifyScreenState();
}

class _FastVerifyScreenState extends State<FastVerifyScreen> {
  late PvRepository _repo;
  List<int>? _antrean;
  Pendaftar? _pendaftar;
  Object? _galat;
  bool _dimuat = false;

  int _posisi = 0;
  int _activeDocIndex = 0;
  int _validCount = 0;
  int _perluRevisiCount = 0;
  bool _isProcessing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _repo = RepositoryScope.of(context);
    if (!_dimuat) {
      _dimuat = true;
      _muatAntrean();
    }
  }

  Future<void> _muatAntrean() async {
    if (_galat != null) setState(() => _galat = null);
    try {
      final items = await _repo.antreanBerkas();
      if (!mounted) return;
      setState(() => _antrean = [for (final i in items) i.id]);
      if (items.isEmpty) return;
      await _muatPendaftar();
      if (mounted && widget.showGuideOnOpen) await FastVerifyPetunjukDialog.show(context);
    } catch (e) {
      if (mounted) setState(() => _galat = e);
    }
  }

  /// Muat detail pendaftar di posisi saat ini; dokumen yang sudah diputuskan dilewati.
  Future<void> _muatPendaftar() async {
    if (_galat != null) setState(() => _galat = null);
    try {
      final p = await _repo.detailBerkas(_antrean![_posisi]);
      if (!mounted) return;
      setState(() {
        _pendaftar = p;
        final belum = p.dokumen.indexWhere((d) => d.status == StatusDokumen.belum);
        _activeDocIndex = belum < 0 ? 0 : belum;
      });
      if (p.statusBerkas != StatusBerkas.diajukan) {
        await _lanjut(); // sudah diselesaikan pihak lain
      } else if (p.semuaDiputuskan) {
        await _ringkasan();
      }
    } catch (e) {
      if (mounted) setState(() => _galat = e);
    }
  }

  Future<void> _handleValidCurrentDoc() async {
    final doc = _pendaftar?.dokumen[_activeDocIndex];
    if (_isProcessing || doc == null) return;
    if (!await ChecklistValidSheet.show(context, doc) || !mounted) return;
    await _putuskan(valid: true);
  }

  Future<void> _handleTolakCurrentDoc() async {
    final doc = _pendaftar?.dokumen[_activeDocIndex];
    if (_isProcessing || doc == null) return;
    final result = await TolakDokumenSheet.show(context, jenisDokumen: doc.kode, kriteria: doc.kriteria);
    if (!mounted || result == null) return;
    await _putuskan(valid: false, hasil: result);
  }

  Future<void> _putuskan({required bool valid, TolakDokumenResult? hasil}) async {
    final p = _pendaftar!;
    setState(() => _isProcessing = true);
    try {
      final baru = await _repo.putuskanDokumen(p.id, p.dokumen[_activeDocIndex],
          valid: valid, kriteriaTerpenuhi: hasil?.kriteriaTerpenuhi ?? const [], catatan: hasil?.catatan);
      if (!mounted) return;
      final docs = List<DokumenPendaftar>.from(p.dokumen);
      docs[_activeDocIndex] = baru.copyWith(alasanPenolakan: hasil?.alasan, catatanPenolakan: hasil?.catatan);
      setState(() => _pendaftar = p.copyWith(dokumen: docs));
      final berikut = docs.indexWhere((d) => d.status == StatusDokumen.belum);
      if (berikut >= 0) {
        setState(() => _activeDocIndex = berikut);
      } else {
        await _ringkasan();
      }
    } catch (e) {
      if (mounted) await tanganiGalat(context, e, muatUlang: _muatPendaftar);
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _ringkasan() async {
    final p = _pendaftar!;
    final confirmed = await RingkasanPendaftarDialog.show(context, p);
    if (!mounted) return;
    if (!confirmed) {
      PvToast.show(context, '${p.nama} dilewati. Selesaikan dari daftar Pendaftaran.', type: PvToastType.info);
      await _lanjut();
      return;
    }
    try {
      final status = await _repo.selesaikanVerifikasi(p.id);
      if (!mounted) return;
      setState(() => status == StatusBerkas.perluRevisi ? _perluRevisiCount++ : _validCount++);
      await _lanjut();
    } catch (e) {
      if (mounted) await tanganiGalat(context, e, muatUlang: _muatPendaftar);
    }
  }

  Future<void> _lanjut() async {
    if (_posisi >= _antrean!.length - 1) {
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => FastVerifySelesaiScreen(
            validCount: _validCount,
            perluRevisiCount: _perluRevisiCount,
            onKembaliDashboard: widget.onKembaliDashboard,
            onLihatPendaftaran: widget.onLihatPendaftaran,
          ),
        ),
      );
      return;
    }
    setState(() {
      _posisi++;
      _pendaftar = null;
    });
    await _muatPendaftar();
  }

  Future<void> _openPenampilDokumen(int docIndex) async {
    final p = _pendaftar!;
    final result = await Navigator.of(context).push<PenampilBerkasResult>(
      MaterialPageRoute(
        builder: (_) => PenampilBerkasScreen(
          pendaftar: p,
          initialIndex: docIndex,
          showVerificationActions: p.dokumen[docIndex].status == StatusDokumen.belum,
        ),
      ),
    );
    if (!mounted || result == null) return;

    setState(() => _activeDocIndex = result.dokumenIndex);
    if (result.action == PenampilBerkasAction.valid) {
      await _handleValidCurrentDoc();
    } else {
      await _handleTolakCurrentDoc();
    }
  }

  @override
  Widget build(BuildContext context) {
    final antrean = _antrean;
    if (_galat != null) {
      return Scaffold(
        appBar: const PvAppBar(title: 'Fast Verify Berkas'),
        body: TanpaKoneksiScreen(onRetry: antrean == null ? _muatAntrean : _muatPendaftar),
      );
    }
    if (antrean != null && antrean.isEmpty) {
      return FastVerifySelesaiScreen(
        validCount: _validCount,
        perluRevisiCount: _perluRevisiCount,
        onKembaliDashboard: widget.onKembaliDashboard,
        onLihatPendaftaran: widget.onLihatPendaftaran,
      );
    }
    final p = _pendaftar;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const PvAppBar(title: 'Fast Verify Berkas'),
      body: SafeArea(
        top: false,
        child: antrean == null || p == null
            ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.space16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FastVerifyProgressBar(currentNumber: _posisi + 1, totalCount: antrean.length),
                    const SizedBox(height: AppSpacing.space16),
                    PendaftarSwipeCard(
                      pendaftar: p,
                      activeDocIndex: _activeDocIndex,
                      onSwipeRight: _handleValidCurrentDoc,
                      onSwipeLeft: _handleTolakCurrentDoc,
                      onTapDokumen: _openPenampilDokumen,
                      enabled: !_isProcessing,
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    const SwipeHintBar(),
                    const SizedBox(height: AppSpacing.space12),
                    FastVerifyActionBar(
                      onTolak: _handleTolakCurrentDoc,
                      onValid: _handleValidCurrentDoc,
                      isBusy: _isProcessing,
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
