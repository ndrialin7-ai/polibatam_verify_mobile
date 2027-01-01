import 'package:flutter/material.dart';

/// 01 · Color System — Polibatam Verify Mobile.
/// Disusun mengikuti hierarki: Primitive -> Semantic -> Component.
abstract final class AppColors {
  // 01 / Brand & interaksi (disinkronkan dengan Web app.css & WCAG AA)
  /// Aksi utama (tombol utama, header dasbor, tab aktif).
  static const Color primary = Color(0xFF1E376C);
  static const Color primaryDark = Color(0xFF162A54);

  /// Aksen brand dekoratif (JANGAN dipakai untuk teks kecil/fokus di atas putih).
  static const Color accentCyan = Color(0xFF54C8E8);

  /// Kartu interaktif / sorotan kartu statistik.
  static const Color interactiveCard = Color(0xFFEFF6FF);
  static const Color primaryTint = interactiveCard;

  /// Latar item navigasi bawah yang sedang aktif.
  static const Color activeNav = Color(0xFFEDF3FC);

  // 02 / Netral & permukaan
  /// Teks utama.
  static const Color textPrimary = Color(0xFF172B4D);

  /// Teks sekunder / keterangan pendukung.
  static const Color textSecondary = Color(0xFF64748B);

  /// Latar utama halaman aplikasi.
  static const Color background = Color(0xFFF7F9FC);

  /// Permukaan kartu, sheet, dan input.
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF1F5F9);

  /// Latar kolom input nonaktif / read-only yang kontras dengan latar halaman.
  static const Color disabledFill = Color(0xFFE6ECF4);

  /// Garis pemisah & batas default kartu/kontainer.
  static const Color divider = Color(0xFFE2E8F0);
  static const Color border = divider;

  /// Batas normal (ikon non-aktif, border sekunder).
  static const Color borderNormal = Color(0xFF94A3B8);
  static const Color textMuted = textSecondary;

  /// Batas lebih tegas (drag handle sheet, kartu tersorot).
  static const Color borderStrong = Color(0xFFB8C9DD);

  /// Latar pratinjau dokumen (KTP, Ijazah, Bukti Transfer).
  static const Color documentPreview = Color(0xFFE4F3FA);
  static const Color accentCyanLight = documentPreview;

  // 03 / Status & feedback (disesuaikan untuk rasio kontras WCAG AA >= 4.5:1)
  /// Status Diterima / Lunas — teks & ikon (4.67:1 di atas successBg).
  static const Color success = Color(0xFF15803D);

  /// Status Diterima / Lunas — latar.
  static const Color successBg = Color(0xFFEAFBEF);
  static const Color successBorder = Color(0xFFBAE7C8);

  /// Status Menunggu / Tunda — teks & ikon (6.56:1 di atas warningBg).
  static const Color warning = Color(0xFF92400E);

  /// Status Menunggu / Tunda — latar.
  static const Color warningBg = Color(0xFFFFF5E5);
  static const Color warningBorder = Color(0xFFF2DFCB);

  /// Status Ditolak / Error — teks & ikon (5.85:1 di atas dangerBg).
  static const Color danger = Color(0xFFB91C1C);
  static const Color dangerDark = Color(0xFF991B1B);

  /// Status Ditolak / Error — latar.
  static const Color dangerBg = Color(0xFFFEF2F2);

  /// Error isian / batas status ditolak.
  static const Color errorFill = Color(0xFFFECACA);
  static const Color dangerBorder = errorFill;

  /// Batas aksen lembut untuk elemen informasional.
  static const Color accentBorder = Color(0xFFD4E2F5);
}
