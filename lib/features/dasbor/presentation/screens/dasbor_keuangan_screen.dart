import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/pv_app_bar.dart';
import '../../../../core/widgets/pv_toast.dart';
import '../../../fast_verify_pembayaran/presentation/screens/kartu_tagihan_screen.dart';
import '../../../notifikasi/presentation/screens/notifikasi_screen.dart';
import '../../../verifikasi_pembayaran/domain/models/tagihan_pembayaran.dart';
import '../../../verifikasi_pembayaran/presentation/screens/antrean_pembayaran_screen.dart';
import '../../../verifikasi_pembayaran/state/pembayaran_store.dart';
import '../widgets/antrean_alert_banner.dart';
import '../widgets/dasbor_header_card.dart';
import '../widgets/fast_verify_button.dart';
import '../widgets/filter_laporan_chips.dart';
import '../widgets/pembayaran_terverifikasi_list.dart';
import '../widgets/stat_card.dart';

/// D2 · Halaman Dashboard Admin Keuangan.
class DasborKeuanganScreen extends StatefulWidget {
  const DasborKeuanganScreen({
    super.key,
    this.namaPetugas = 'Budi Santoso',
    this.subjudulPetugas = 'Admin Keuangan',
    this.pembayaranItems = TagihanPembayaran.defaultList,
    this.onTagihanChanged,
    this.onOpenDaftar,
    this.onNavigateToPembayaran,
    this.onOpenFastVerify,
    this.showBackButton = false,
  });

  final String namaPetugas;
  final String subjudulPetugas;
  final List<TagihanPembayaran> pembayaranItems;
  final ValueChanged<TagihanPembayaran>? onTagihanChanged;
  final VoidCallback? onOpenDaftar;
  final ValueChanged<String>? onNavigateToPembayaran;
  final VoidCallback? onOpenFastVerify;
  final bool showBackButton;

  @override
  State<DasborKeuanganScreen> createState() => _DasborKeuanganScreenState();
}

class _DasborKeuanganScreenState extends State<DasborKeuanganScreen> {
  String _selectedPeriode = FilterLaporanChips.periodeOptions.first;
  String _selectedJenis = FilterLaporanChips.jenisOptions.first;
  String _selectedPeminatan = FilterLaporanChips.peminatanOptions.first;

  List<TagihanPembayaran> get _filteredItems {
    return widget.pembayaranItems.where((item) {
      final matchesJenis = switch (_selectedJenis) {
        'Biaya formulir' => item.jenisTagihan == JenisTagihan.formulir,
        'Semester 1' =>
          item.jenisTagihan == JenisTagihan.semester && !item.isSemester2,
        'Semester 2' =>
          item.jenisTagihan == JenisTagihan.semester && item.isSemester2,
        _ => true,
      };
      final matchesPeminatan =
          _selectedPeminatan == FilterLaporanChips.peminatanOptions.first ||
              item.peminatan == _selectedPeminatan;
      return matchesJenis && matchesPeminatan;
    }).toList();
  }

  void _openNotifikasi() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NotifikasiScreen(
          items: NotifikasiScreen.buildKeuanganItems(widget.pembayaranItems),
        ),
      ),
    );
  }

  void _openFastVerify() {
    if (widget.onOpenFastVerify != null) {
      widget.onOpenFastVerify!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => KartuTagihanScreen(
          initialQueue: widget.pembayaranItems,
          onTagihanChanged: widget.onTagihanChanged,
        ),
      ),
    );
  }

  void _openPembayaran(String status) {
    if (widget.onNavigateToPembayaran != null) {
      widget.onNavigateToPembayaran!(status);
      return;
    }
    if (widget.onOpenDaftar != null) {
      widget.onOpenDaftar!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AntreanPembayaranScreen(
          items: widget.pembayaranItems,
          initialStatus: status,
          onTagihanChanged: widget.onTagihanChanged,
        ),
      ),
    );
  }

  void _toastFilter(String label, String value) =>
      PvToast.show(context, '$label: $value diterapkan', type: PvToastType.info);

  @override
  Widget build(BuildContext context) {
    final totalMenungguAntrean = widget.pembayaranItems.totalMenungguVerifikasi;
    final filteredItems = _filteredItems;
    final siapDiputuskan = filteredItems.totalSiapDiputuskan;
    final menungguVerifikasi = filteredItems.totalMenungguVerifikasi;
    final lunas = filteredItems.totalLunas;
    final menungguBerkas = filteredItems.totalMenungguBerkas;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PvAppBar(
        title: 'Dashboard',
        showBackButton: widget.showBackButton,
        actions: [
          IconButton(
            tooltip: 'Notifikasi',
            onPressed: _openNotifikasi,
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.notifications_none_rounded,
                  color: AppColors.textPrimary,
                ),
                Positioned(
                  right: 1,
                  top: 1,
                  child: Container(
                    width: AppSpacing.space8,
                    height: AppSpacing.space8,
                    decoration: const BoxDecoration(
                      color: AppColors.danger,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.space8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DasborHeaderCard(
                nama: widget.namaPetugas,
                subtitle: widget.subjudulPetugas,
              ),
              const SizedBox(height: AppSpacing.space12),
              AntreanAlertBanner(
                title: '$totalMenungguAntrean pembayaran menunggu verifikasi',
                message: 'Ketuk untuk membuka daftar \u203a',
                onTap: () => _openPembayaran('Menunggu verifikasi'),
              ),
              const SizedBox(height: AppSpacing.space16),
              FilterLaporanChips(
                selectedPeriode: _selectedPeriode,
                selectedJenis: _selectedJenis,
                selectedPeminatan: _selectedPeminatan,
                onPeriodeChanged: (v) {
                  setState(() => _selectedPeriode = v);
                  _toastFilter('Periode', v);
                },
                onJenisChanged: (v) {
                  setState(() => _selectedJenis = v);
                  _toastFilter('Jenis tagihan', v);
                },
                onPeminatanChanged: (v) {
                  setState(() => _selectedPeminatan = v);
                  _toastFilter('Peminatan', v);
                },
              ),
              const SizedBox(height: AppSpacing.space16),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      value: '$siapDiputuskan',
                      label: 'Siap diputuskan',
                      icon: Icons.description_outlined,
                      actionLabel: 'Buka \u203a',
                      revealActionOnInteract: true,
                      onTap: () => _openPembayaran('Siap diputuskan'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space12),
                  Expanded(
                    child: StatCard(
                      value: '$menungguVerifikasi',
                      label: 'Menunggu verifikasi',
                      icon: Icons.schedule_rounded,
                      iconColor: AppColors.primary,
                      actionLabel: 'Buka \u203a',
                      revealActionOnInteract: true,
                      onTap: () => _openPembayaran('Menunggu verifikasi'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space12),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      value: '$lunas',
                      label: 'Lunas',
                      icon: Icons.check_rounded,
                      iconColor: AppColors.success,
                      actionLabel: 'Buka \u203a',
                      revealActionOnInteract: true,
                      onTap: () => _openPembayaran('Lunas'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space12),
                  Expanded(
                    child: StatCard(
                      value: '$menungguBerkas',
                      label: 'Menunggu berkas',
                      icon: Icons.close_rounded,
                      iconColor: AppColors.danger,
                      actionLabel: 'Buka \u203a',
                      revealActionOnInteract: true,
                      onTap: () => _openPembayaran('Menunggu berkas'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space16),
              FastVerifyButton(onPressed: _openFastVerify),
              const SizedBox(height: AppSpacing.space16),
              const PembayaranTerverifikasiList(),
            ],
          ),
        ),
      ),
    );
  }
}
