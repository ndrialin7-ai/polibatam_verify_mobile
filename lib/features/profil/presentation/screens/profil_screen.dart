import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_app_bar.dart';
import '../widgets/logout_button.dart';
import '../widgets/profil_header_card.dart';
import '../widgets/profil_menu_tile.dart';
import 'profil_akun_screen.dart';

/// R1 · Halaman Profil petugas dengan status 2FA, informasi sesi, dan tombol Logout.
class ProfilScreen extends StatelessWidget {
  const ProfilScreen({
    super.key,
    this.nama = 'Rina Lestari',
    this.subteks = 'Admin SILAU \u00b7 rina@polibatam.ac.id',
    this.akun = 'rina.lestari',
    this.peran = 'Admin SILAU',
    this.unit = 'Pusat Informasi',
    this.footerNote =
        'Data akun hanya dapat dilihat. Perubahan profil dikelola Super Admin; ubah kata sandi dilakukan melalui aplikasi web.',
    this.showBackButton = false,
    this.onBackPressed,
    this.onLoggedOut,
  });

  final String nama;
  final String subteks;
  final String akun;
  final String peran;
  final String unit;
  final String footerNote;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final VoidCallback? onLoggedOut;

  void _openDetailAkun(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProfilAkunScreen(
          nama: nama,
          akun: akun,
          peran: peran,
          unit: unit,
          footerNote: footerNote,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PvAppBar(
        title: 'Profil',
        showBackButton: showBackButton,
        onBackPressed: onBackPressed,
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ProfilHeaderCard(
                nama: nama,
                subteks: subteks,
                onTap: () => _openDetailAkun(context),
              ),
              const SizedBox(height: AppSpacing.space16),
              const Text('Akun', style: AppTextStyles.label),
              const SizedBox(height: AppSpacing.space8),
              const ProfilMenuTile(
                label: 'Autentikasi 2 langkah (2FA) \u00b7 Aktif',
              ),
              const SizedBox(height: AppSpacing.space8),
              const ProfilMenuTile(
                label: 'Sesi berlaku 12 jam sejak login',
              ),
              const SizedBox(height: AppSpacing.space20),
              LogoutButton(onLoggedOut: onLoggedOut),
            ],
          ),
        ),
      ),
    );
  }
}
