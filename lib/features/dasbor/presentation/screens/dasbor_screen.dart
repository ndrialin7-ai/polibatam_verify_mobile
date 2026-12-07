import 'package:flutter/material.dart';

import '../../../pendaftaran/presentation/screens/pendaftaran_screen.dart';
import '../../../verifikasi_pembayaran/domain/models/tagihan_pembayaran.dart';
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
    this.pembayaranItems = TagihanPembayaran.defaultList,
    this.onTagihanChanged,
    this.onOpenDaftar,
    this.onNavigateToPendaftaran,
    this.onNavigateToPembayaran,
    this.onOpenFastVerify,
    this.showBackButton = false,
  });

  final String namaPetugas;
  final String? subjudulPetugas;
  final bool isKeuangan;
  final List<PendaftaranItem> items;
  final List<TagihanPembayaran> pembayaranItems;
  final ValueChanged<TagihanPembayaran>? onTagihanChanged;
  final VoidCallback? onOpenDaftar;
  final ValueChanged<PendaftaranStatusFilter>? onNavigateToPendaftaran;
  final ValueChanged<String>? onNavigateToPembayaran;
  final VoidCallback? onOpenFastVerify;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    if (isKeuangan) {
      return DasborKeuanganScreen(
        namaPetugas: namaPetugas,
        subjudulPetugas: subjudulPetugas ?? 'Admin Keuangan',
        pembayaranItems: pembayaranItems,
        onTagihanChanged: onTagihanChanged,
        onOpenDaftar:
            onOpenDaftar ??
            (onNavigateToPendaftaran != null
                ? () => onNavigateToPendaftaran!(PendaftaranStatusFilter.semua)
                : null),
        onNavigateToPembayaran: onNavigateToPembayaran,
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
