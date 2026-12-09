import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_app_bar.dart';
import '../../../../core/widgets/pv_badge.dart';
import '../../../../core/widgets/pv_bottom_nav.dart';
import '../../../../core/widgets/pv_button.dart';
import '../../../../core/widgets/pv_list_item.dart';
import '../../../../core/widgets/pv_pemuat.dart';
import '../../../../core/widgets/pv_search_field.dart';
import '../../../../core/widgets/pv_toast.dart';
import '../../../../data/repository_scope.dart';

/// Filter antrean per peran: Admin SILAU (baru / revisi masuk, HW-25) dan Admin Keuangan (jenis tagihan, HW-28).
enum PendaftaranStatusFilter {
  semua('Semua'),
  diajukanBaru('Baru'),
  revisiMasuk('Revisi masuk'),
  formulir('Formulir'),
  semester('Semester');

  const PendaftaranStatusFilter(this.chipLabel);

  final String chipLabel;
  String get menuLabel => chipLabel;

  static List<PendaftaranStatusFilter> untuk(bool isKeuangan) => isKeuangan
      ? const [semua, formulir, semester]
      : const [semua, diajukanBaru, revisiMasuk];
}

/// Baris antrean: pendaftar (SILAU) atau tagihan (Keuangan).
class PendaftaranItem {
  const PendaftaranItem({
    required this.kunci,
    required this.nama,
    required this.noPendaftaran,
    required this.peminatan,
    required this.status,
    required this.label,
    required this.badgeVariant,
    this.keterangan,
  });

  /// ID pendaftaran (SILAU) atau kode referensi tagihan (Keuangan).
  final String kunci;
  final String nama;
  final String noPendaftaran;
  final String peminatan;
  final PendaftaranStatusFilter status;
  final String label;
  final PvBadgeVariant badgeVariant;
  final String? keterangan;
}

/// HM-09/HM-24 · Antrean verifikasi (urut pengajuan terlama, tanpa Draf) dengan pencarian & filter.
class PendaftaranScreen extends StatefulWidget {
  const PendaftaranScreen({
    super.key,
    this.isKeuangan = false,
    this.showBottomNav = true,
    this.onFastVerify,
    this.onSelectItem,
    this.onBottomNavTap,
  });

  final bool isKeuangan;
  final bool showBottomNav;
  final VoidCallback? onFastVerify;
  final ValueChanged<PendaftaranItem>? onSelectItem;
  final ValueChanged<int>? onBottomNavTap;

  @override
  State<PendaftaranScreen> createState() => PendaftaranScreenState();
}

class PendaftaranScreenState extends State<PendaftaranScreen> {
  static const _semuaPeminatan = 'Semua Peminatan';
  final _pemuat = GlobalKey<PvPemuatState<List<PendaftaranItem>>>();
  final _searchController = TextEditingController();
  PendaftaranStatusFilter _selectedStatus = PendaftaranStatusFilter.semua;
  String _selectedPeminatan = _semuaPeminatan;

  Future<void> muatUlang() async => _pemuat.currentState?.muatUlang();

  Future<List<PendaftaranItem>> _muat() async {
    final repo = RepositoryScope.of(context);
    if (widget.isKeuangan) {
      return [
        for (final t in await repo.antreanPembayaran())
          PendaftaranItem(
            kunci: t.kodeReferensi,
            nama: t.nama,
            noPendaftaran: t.noPendaftaran,
            peminatan: t.peminatan,
            status: t.keperluan.startsWith('Semester') ? PendaftaranStatusFilter.semester : PendaftaranStatusFilter.formulir,
            label: t.lolosGerbang ? 'Siap diputuskan' : 'Menunggu berkas',
            badgeVariant: t.lolosGerbang ? PvBadgeVariant.pending : PvBadgeVariant.neutral,
            keterangan: '${t.keperluan} · ${Format.rupiah(t.nominalTotal)}',
          ),
      ];
    }
    return [
      for (final p in await repo.antreanBerkas())
        PendaftaranItem(
          kunci: '${p.id}',
          nama: p.nama,
          noPendaftaran: p.noPendaftaran,
          peminatan: p.peminatan,
          status: p.revisi ? PendaftaranStatusFilter.revisiMasuk : PendaftaranStatusFilter.diajukanBaru,
          label: p.revisi ? 'Revisi masuk' : 'Diajukan',
          badgeVariant: PvBadgeVariant.pending,
        ),
    ];
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PendaftaranItem> _saring(List<PendaftaranItem> items) {
    final query = _searchController.text.trim().toLowerCase();
    return items.where((item) {
      final cocokCari = query.isEmpty ||
          item.nama.toLowerCase().contains(query) ||
          item.noPendaftaran.toLowerCase().contains(query) ||
          item.kunci.toLowerCase().contains(query);
      final cocokStatus = _selectedStatus == PendaftaranStatusFilter.semua || item.status == _selectedStatus;
      final cocokPeminatan = _selectedPeminatan == _semuaPeminatan || item.peminatan == _selectedPeminatan;
      return cocokCari && cocokStatus && cocokPeminatan;
    }).toList();
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _selectedStatus = PendaftaranStatusFilter.semua;
      _selectedPeminatan = _semuaPeminatan;
    });
    PvToast.show(context, 'Filter direset', type: PvToastType.info);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PvAppBar(title: widget.isKeuangan ? 'Antrean Pembayaran' : 'Antrean Berkas', showBackButton: false),
      bottomNavigationBar: widget.showBottomNav
          ? PvBottomNav(
              currentIndex: 1,
              items: const [
                PvBottomNavItem(label: 'Dashboard', icon: Icons.home_outlined, activeIcon: Icons.home_rounded),
                PvBottomNavItem(label: 'Antrean', icon: Icons.assignment_outlined, activeIcon: Icons.assignment_rounded),
                PvBottomNavItem(label: 'Profil', icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded),
              ],
              onTap: (index) => widget.onBottomNavTap?.call(index),
            )
          : null,
      body: PvPemuat<List<PendaftaranItem>>(
        key: _pemuat,
        muat: _muat,
        builder: (context, items, muatUlang) {
          final filtered = _saring(items);
          final peminatan = [_semuaPeminatan, ...{for (final i in items) i.peminatan}];
          return Column(
            children: [
              Container(
                color: AppColors.surface,
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.space16, AppSpacing.space12, AppSpacing.space16, AppSpacing.space12),
                child: Column(
                  children: [
                    PvSearchField(
                      controller: _searchController,
                      hintText: widget.isKeuangan ? 'Cari nama, no. pendaftaran, kode' : 'Cari nama atau no. pendaftaran',
                      onChanged: (_) => setState(() {}),
                      onClear: () => setState(() {}),
                    ),
                    const SizedBox(height: AppSpacing.space12),
                    Row(
                      children: [
                        Expanded(
                          child: _FilterDropdownButton<PendaftaranStatusFilter>(
                            label: 'Filter: ${_selectedStatus.chipLabel}',
                            selectedValue: _selectedStatus,
                            items: PendaftaranStatusFilter.untuk(widget.isKeuangan),
                            itemLabel: (item) => item.menuLabel,
                            onSelected: (value) => setState(() => _selectedStatus = value),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space8),
                        PvButton(
                          label: 'Fast Verify',
                          icon: Icons.bolt_rounded,
                          variant: PvButtonVariant.primary,
                          size: PvButtonSize.medium,
                          onPressed: widget.onFastVerify,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space8),
                    _FilterDropdownButton<String>(
                      label: _selectedPeminatan == _semuaPeminatan ? 'Peminatan: Semua' : 'Peminatan: $_selectedPeminatan',
                      selectedValue: _selectedPeminatan,
                      items: peminatan,
                      itemLabel: (item) => item,
                      onSelected: (value) => setState(() => _selectedPeminatan = value),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.divider),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: muatUlang,
                  child: filtered.isEmpty
                      ? ListView(children: [_PendaftaranEmptyState(onReset: _resetFilters, kosong: items.isEmpty)])
                      : ListView.separated(
                          padding: const EdgeInsets.all(AppSpacing.space16),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.space8),
                          itemBuilder: (context, index) {
                            final item = filtered[index];
                            return PvListItem(
                              title: item.nama,
                              subtitle: '${item.noPendaftaran} · ${item.keterangan ?? item.peminatan}',
                              badge: PvBadge(label: item.label, variant: item.badgeVariant, compact: true),
                              onTap: () => widget.onSelectItem?.call(item),
                            );
                          },
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FilterDropdownButton<T> extends StatelessWidget {
  const _FilterDropdownButton({
    required this.label,
    required this.selectedValue,
    required this.items,
    required this.itemLabel,
    required this.onSelected,
  });

  final String label;
  final T selectedValue;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      initialValue: selectedValue,
      onSelected: onSelected,
      offset: const Offset(0, 44),
      color: AppColors.surface,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        side: const BorderSide(color: AppColors.divider, width: 1),
      ),
      itemBuilder: (context) => items.map((item) {
        final isSelected = item == selectedValue;
        return PopupMenuItem<T>(
          value: item,
          height: 40,
          padding: EdgeInsets.zero,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space12,
              vertical: AppSpacing.space8,
            ),
            color: isSelected ? AppColors.activeNav : Colors.transparent,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    itemLabel(item),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                ),
                if (isSelected)
                  const Icon(
                    Icons.check_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
              ],
            ),
          ),
        );
      }).toList(),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
          border: Border.all(color: AppColors.divider, width: 1.2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PendaftaranEmptyState extends StatelessWidget {
  const _PendaftaranEmptyState({required this.onReset, this.kosong = false});

  final VoidCallback onReset;

  /// HM-37: antrean memang kosong (bukan karena filter).
  final bool kosong;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space24,
          vertical: AppSpacing.space32,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.search_rounded,
                size: 26,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.space16),
            Text(
              kosong ? 'Antrean kosong' : 'Tidak ada data ditemukan',
              style: AppTextStyles.title,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.space4),
            Text(
              kosong ? 'Semua sudah diputuskan. Tarik ke bawah untuk memuat ulang.' : 'Coba kata kunci atau filter lain',
              style: AppTextStyles.bodyMuted,
              textAlign: TextAlign.center,
            ),
            if (!kosong) ...[
              const SizedBox(height: AppSpacing.space16),
              PvButton(
                label: 'Hapus Pencarian & Filter',
                variant: PvButtonVariant.secondary,
                size: PvButtonSize.medium,
                isFullWidth: true,
                onPressed: onReset,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
