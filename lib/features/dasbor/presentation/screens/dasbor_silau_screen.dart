import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/pv_app_bar.dart';
import '../../../fast_verify_berkas/fast_verify_berkas.dart';
import '../../../notifikasi/presentation/screens/notifikasi_screen.dart';
import '../../../pendaftaran/presentation/screens/pendaftaran_screen.dart';
import '../widgets/aktivitas_pendaftaran_list.dart';
import '../widgets/antrean_alert_banner.dart';
import '../widgets/dasbor_header_card.dart';
import '../widgets/fast_verify_button.dart';
import '../widgets/kuota_peminatan_card.dart';
import '../widgets/stat_card.dart';

/// D1 · Halaman Dashboard Admin SILAU (verifikasi berkas & kuota peminatan).
class DasborSilauScreen extends StatelessWidget {
  const DasborSilauScreen({
    super.key,
    this.namaPetugas = 'Rina Lestari',
    this.subjudulPetugas = 'Admin SILAU',
    this.items = PendaftaranScreen.defaultItems,
    this.onNavigateToPendaftaran,
    this.onOpenFastVerify,
    this.showBackButton = false,
  });

  final String namaPetugas;
  final String subjudulPetugas;
  final List<PendaftaranItem> items;
  final ValueChanged<PendaftaranStatusFilter>? onNavigateToPendaftaran;
  final VoidCallback? onOpenFastVerify;
  final bool showBackButton;

  void _openNotifikasi(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const NotifikasiScreen()),
    );
  }

  void _openFastVerify(BuildContext context) {
    if (onOpenFastVerify != null) {
      onOpenFastVerify!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const FastVerifyScreen()),
    );
  }

  void _openPendaftaran(
    BuildContext context,
    PendaftaranStatusFilter status,
  ) {
    if (onNavigateToPendaftaran != null) {
      onNavigateToPendaftaran!(status);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PendaftaranScreen(
          items: items,
          initialStatus: status,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalPendaftar = items.totalPendaftar;
    final menungguVerifikasi = items.totalDiajukanBaru;
    final revisiMasuk = items.totalRevisiMasuk;
    final daftarTunggu = items.totalDaftarTunggu;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PvAppBar(
        title: 'Dashboard',
        showBackButton: showBackButton,
        actions: [
          IconButton(
            tooltip: 'Notifikasi',
            onPressed: () => _openNotifikasi(context),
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
                nama: namaPetugas,
                subtitle: subjudulPetugas,
              ),
              const SizedBox(height: AppSpacing.space12),
              AntreanAlertBanner(
                title: '$menungguVerifikasi pendaftar menunggu verifikasi',
                message: 'Ketuk untuk membuka daftar \u203a',
                onTap: () => _openPendaftaran(
                  context,
                  PendaftaranStatusFilter.diajukanBaru,
                ),
              ),
              const SizedBox(height: AppSpacing.space16),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      value: '$totalPendaftar',
                      label: 'Total Pendaftar',
                      icon: Icons.description_outlined,
                      actionLabel: 'Buka \u203a',
                      revealActionOnInteract: true,
                      onTap: () => _openPendaftaran(
                        context,
                        PendaftaranStatusFilter.semua,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space12),
                  Expanded(
                    child: StatCard(
                      value: '$menungguVerifikasi',
                      label: 'Menunggu Verifikasi',
                      icon: Icons.schedule_rounded,
                      iconColor: AppColors.primary,
                      actionLabel: 'Buka \u203a',
                      revealActionOnInteract: true,
                      onTap: () => _openPendaftaran(
                        context,
                        PendaftaranStatusFilter.diajukanBaru,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space12),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      value: '$revisiMasuk',
                      label: 'Revisi masuk',
                      icon: Icons.check_rounded,
                      iconColor: AppColors.success,
                      actionLabel: 'Buka \u203a',
                      revealActionOnInteract: true,
                      onTap: () => _openPendaftaran(
                        context,
                        PendaftaranStatusFilter.revisiMasuk,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space12),
                  Expanded(
                    child: StatCard(
                      value: '$daftarTunggu',
                      label: 'Daftar Tunggu',
                      icon: Icons.close_rounded,
                      iconColor: AppColors.danger,
                      actionLabel: 'Buka \u203a',
                      revealActionOnInteract: true,
                      onTap: () => _openPendaftaran(
                        context,
                        PendaftaranStatusFilter.daftarTunggu,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space16),
              FastVerifyButton(onPressed: () => _openFastVerify(context)),
              const SizedBox(height: AppSpacing.space16),
              const KuotaPeminatanCard(),
              const SizedBox(height: AppSpacing.space16),
              const AktivitasPendaftaranList(),
            ],
          ),
        ),
      ),
    );
  }
}
