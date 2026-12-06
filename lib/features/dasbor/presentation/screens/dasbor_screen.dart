import 'package:flutter/material.dart';

import '../../../pendaftaran/presentation/screens/pendaftaran_screen.dart';
import 'dasbor_keuangan_screen.dart';
import 'dasbor_silau_screen.dart';

/// Wrapper kompatibilitas yang memilih Dashboard Keuangan atau Admin SILAU.
class DasborScreen extends StatelessWidget {
  const DasborScreen({
    super.key,
    this.namaPetugas = 'Budi Santoso',
    this.subjudulPetugas,
    this.isKeuangan = true,
    this.items = PendaftaranScreen.defaultItems,
    this.onOpenDaftar,
    this.onNavigateToPendaftaran,
    this.onOpenFastVerify,
    this.showBackButton = false,
  });

  final String namaPetugas;
  final String? subjudulPetugas;
  final bool isKeuangan;
  final List<PendaftaranItem> items;
  final VoidCallback? onOpenDaftar;
  final ValueChanged<PendaftaranStatusFilter>? onNavigateToPendaftaran;
  final VoidCallback? onOpenFastVerify;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    if (isKeuangan) {
      return DasborKeuanganScreen(
        namaPetugas: namaPetugas,
        subjudulPetugas: subjudulPetugas ?? 'Admin Keuangan',
        onOpenDaftar:
            onOpenDaftar ??
            (onNavigateToPendaftaran != null
                ? () => onNavigateToPendaftaran!(PendaftaranStatusFilter.semua)
                : null),
        onOpenFastVerify: onOpenFastVerify,
        showBackButton: showBackButton,
      );
    }

    return DasborSilauScreen(
      namaPetugas: namaPetugas,
      subjudulPetugas: subjudulPetugas ?? 'Admin SILAU',
      items: items,
      onNavigateToPendaftaran:
          onNavigateToPendaftaran ??
          (onOpenDaftar != null ? (_) => onOpenDaftar!() : null),
      onOpenFastVerify: onOpenFastVerify,
      showBackButton: showBackButton,
    );
  }
}
