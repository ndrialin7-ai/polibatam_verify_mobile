import 'package:flutter/material.dart';

import 'dasbor_keuangan_screen.dart';
import 'dasbor_silau_screen.dart';

/// Wrapper kompatibilitas yang memilih Dashboard Keuangan atau Admin SILAU.
class DasborScreen extends StatelessWidget {
  const DasborScreen({
    super.key,
    this.namaPetugas = 'Budi Santoso',
    this.subjudulPetugas,
    this.isKeuangan = true,
    this.onOpenDaftar,
    this.onOpenFastVerify,
    this.showBackButton = false,
  });

  final String namaPetugas;
  final String? subjudulPetugas;
  final bool isKeuangan;
  final VoidCallback? onOpenDaftar;
  final VoidCallback? onOpenFastVerify;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    if (isKeuangan) {
      return DasborKeuanganScreen(
        namaPetugas: namaPetugas,
        subjudulPetugas: subjudulPetugas ?? 'Admin Keuangan',
        onOpenDaftar: onOpenDaftar,
        onOpenFastVerify: onOpenFastVerify,
        showBackButton: showBackButton,
      );
    }

    return DasborSilauScreen(
      namaPetugas: namaPetugas,
      subjudulPetugas: subjudulPetugas ?? 'Admin SILAU',
      onOpenDaftar: onOpenDaftar,
      onOpenFastVerify: onOpenFastVerify,
      showBackButton: showBackButton,
    );
  }
}
