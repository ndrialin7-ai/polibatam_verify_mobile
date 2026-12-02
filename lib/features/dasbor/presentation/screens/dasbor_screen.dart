import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/pv_app_bar.dart';
import '../../../../core/widgets/pv_toast.dart';
import '../../../fast_verify_berkas/fast_verify_berkas.dart';
import '../../../fast_verify_pembayaran/presentation/screens/kartu_tagihan_screen.dart';
import '../../../notifikasi/presentation/screens/notifikasi_screen.dart';
import '../widgets/antrean_alert_banner.dart';
import '../widgets/dasbor_header_card.dart';
import '../widgets/fast_verify_button.dart';
import '../widgets/filter_laporan_chips.dart';
import '../widgets/pembayaran_terverifikasi_list.dart';
import '../widgets/stat_card.dart';

/// D2 · Halaman Dashboard Keuangan / Verifikator.
class DasborScreen extends StatefulWidget {
  const DasborScreen({
    super.key,
    this.namaPetugas = 'Budi Santoso',
    this.subjudulPetugas = 'Admin Keuangan \u00b7 18 Nov 2026',
    this.isKeuangan = true,
    this.onOpenDaftar,
    this.onOpenFastVerify,
    this.showBackButton = false,
  });

  final String namaPetugas;
  final String subjudulPetugas;
  final bool isKeuangan;
  final VoidCallback? onOpenDaftar;
  final VoidCallback? onOpenFastVerify;
  final bool showBackButton;

  @override
  State<DasborScreen> createState() => _DasborScreenState();
}

class _DasborScreenState extends State<DasborScreen> {
  String _selectedPeriode = FilterLaporanChips.periodeOptions.first;
  String _selectedJenis = FilterLaporanChips.jenisOptions.first;
  String _selectedPeminatan = FilterLaporanChips.peminatanOptions.first;

  void _openNotifikasi() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const NotifikasiScreen()),
    );
  }

  void _openFastVerify() {
    if (widget.onOpenFastVerify != null) {
      widget.onOpenFastVerify!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => widget.isKeuangan
            ? const KartuTagihanScreen()
            : const FastVerifyScreen(),
      ),
    );
  }

  void _toastFilter(String label, String value) =>
      PvToast.show(context, '$label: $value diterapkan', type: PvToastType.info);

  void _openDaftar() {
    widget.onOpenDaftar?.call();
  }

  @override
  Widget build(BuildContext context) {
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
                onTap: _openDaftar,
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
                  _toastFilter('Jenis', v);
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
                      value: '8',
                      label: 'Siap diputuskan',
                      icon: Icons.description_outlined,
                      onTap: _openDaftar,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space12),
                  Expanded(
                    child: StatCard(
                      value: '12',
                      label: 'Menunggu verifikasi',
                      icon: Icons.schedule_rounded,
                      iconColor: AppColors.primary,
                      highlighted: true,
                      actionLabel: 'Buka \u203a',
                      onTap: _openDaftar,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space12),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      value: '7',
                      label: 'Lunas hari ini',
                      icon: Icons.check_rounded,
                      iconColor: AppColors.success,
                      onTap: () => PvToast.show(
                        context,
                        '7 pembayaran sudah Lunas hari ini',
                        type: PvToastType.info,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space12),
                  Expanded(
                    child: StatCard(
                      value: '4',
                      label: 'Menunggu berkas',
                      icon: Icons.close_rounded,
                      iconColor: AppColors.danger,
                      actionLabel: 'Buka \u203a',
                      onTap: _openDaftar,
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
