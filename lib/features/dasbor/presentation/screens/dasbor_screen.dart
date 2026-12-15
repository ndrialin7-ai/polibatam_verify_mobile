import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/pv_app_bar.dart';
import '../../../../core/widgets/pv_pemuat.dart';
import '../../../../data/repository.dart';
import '../../../../data/repository_scope.dart';
import '../../../notifikasi/presentation/screens/notifikasi_screen.dart';
import '../widgets/antrean_alert_banner.dart';
import '../widgets/dasbor_header_card.dart';
import '../widgets/fast_verify_button.dart';
import '../widgets/stat_card.dart';

/// HM-04 · Dasbor petugas: angka antrean dari `GET /dasbor/ringkasan` sesuai peran.
class DasborScreen extends StatefulWidget {
  const DasborScreen({
    super.key,
    required this.namaPetugas,
    required this.subjudulPetugas,
    required this.isKeuangan,
    this.onOpenDaftar,
    this.onOpenFastVerify,
  });

  final String namaPetugas;
  final String subjudulPetugas;
  final bool isKeuangan;
  final VoidCallback? onOpenDaftar;
  final VoidCallback? onOpenFastVerify;

  @override
  State<DasborScreen> createState() => DasborScreenState();
}

class DasborScreenState extends State<DasborScreen> {
  final _pemuat = GlobalKey<PvPemuatState<RingkasanDasbor>>();

  Future<void> muatUlang() async => _pemuat.currentState?.muatUlang();

  Future<void> _openNotifikasi() async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotifikasiScreen()));
    await muatUlang();
  }

  @override
  Widget build(BuildContext context) {
    final repo = RepositoryScope.of(context);
    return PvPemuat<RingkasanDasbor>(
      key: _pemuat,
      muat: repo.ringkasan,
      builder: (context, r, muatUlang) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: PvAppBar(
          title: 'Dashboard',
          showBackButton: false,
          actions: [
            IconButton(
              tooltip: r.notifikasiBelumDibaca > 0
                  ? 'Notifikasi, ${r.notifikasiBelumDibaca} belum dibaca'
                  : 'Notifikasi',
              onPressed: _openNotifikasi,
              icon: Badge(
                isLabelVisible: r.notifikasiBelumDibaca > 0,
                label: Text('${r.notifikasiBelumDibaca}'),
                backgroundColor: AppColors.danger,
                child: const Icon(Icons.notifications_none_rounded, color: AppColors.textPrimary),
              ),
            ),
            const SizedBox(width: AppSpacing.space8),
          ],
        ),
        body: SafeArea(
          top: false,
          child: RefreshIndicator(
            onRefresh: muatUlang,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.space16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DasborHeaderCard(nama: widget.namaPetugas, subtitle: widget.subjudulPetugas),
                  const SizedBox(height: AppSpacing.space12),
                  AntreanAlertBanner(
                    title: widget.isKeuangan
                        ? '${r.antreanPembayaran} pembayaran menunggu verifikasi'
                        : '${r.antreanBerkas} berkas menunggu verifikasi',
                    onTap: widget.onOpenDaftar,
                  ),
                  const SizedBox(height: AppSpacing.space16),
                  if (widget.isKeuangan) ...[
                    // HM-23: 4 kartu ringkasan. "Menunggu berkas" = menunggu verifikasi yang belum lolos gerbang ganda.
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            value: '${r.antreanPembayaran}',
                            label: 'Menunggu verifikasi',
                            icon: Icons.schedule_rounded,
                            iconColor: AppColors.primary,
                            highlighted: true,
                            actionLabel: 'Buka ›',
                            onTap: widget.onOpenDaftar,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space12),
                        Expanded(
                          child: StatCard(
                            value: '${r.siapDiputuskan}',
                            label: 'Siap diputuskan',
                            icon: Icons.description_outlined,
                            onTap: widget.onOpenDaftar,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space12),
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            value: '${r.antreanPembayaran - r.siapDiputuskan}',
                            label: 'Menunggu berkas',
                            icon: Icons.hourglass_empty_rounded,
                            iconColor: AppColors.warning,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space12),
                        Expanded(
                          child: StatCard(
                            value: Format.rupiah(r.lunasHariIni),
                            label: 'Lunas hari ini',
                            icon: Icons.check_rounded,
                            iconColor: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    // HM-08: 4 kartu ringkasan, sama dengan dasbor web SILAU.
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            value: '${r.totalDiajukan}',
                            label: 'Total diajukan',
                            icon: Icons.description_outlined,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space12),
                        Expanded(
                          child: StatCard(
                            value: '${r.antreanBerkas}',
                            label: 'Menunggu verifikasi',
                            icon: Icons.schedule_rounded,
                            iconColor: AppColors.primary,
                            highlighted: true,
                            actionLabel: 'Buka ›',
                            onTap: widget.onOpenDaftar,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space12),
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            value: '${r.revisiMasuk}',
                            label: 'Revisi masuk',
                            icon: Icons.replay_rounded,
                            iconColor: AppColors.warning,
                            onTap: widget.onOpenDaftar,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space12),
                        Expanded(
                          child: StatCard(
                            value: '${r.masukKuota}',
                            label: 'Masuk Kuota',
                            icon: Icons.check_rounded,
                            iconColor: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: AppSpacing.space16),
                  FastVerifyButton(onPressed: widget.onOpenFastVerify ?? () {}),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
