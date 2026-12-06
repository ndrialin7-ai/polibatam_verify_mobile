import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_app_bar.dart';
import '../../../../core/widgets/pv_badge.dart';
import '../../../../core/widgets/pv_bottom_nav.dart';
import '../../../../core/widgets/pv_button.dart';
import '../../../../core/widgets/pv_list_item.dart';
import '../../../../core/widgets/pv_search_field.dart';
import '../../../../core/widgets/pv_toast.dart';
import '../../../fast_verify_berkas/presentation/screens/fast_verify_screen.dart';

enum PendaftaranStatusFilter {
  semua('Semua', 'Semua'),
  diajukanBaru('Diajukan baru', 'Diajukan'),
  valid('Valid', 'Valid'),
  perluRevisi('Perlu Revisi', 'Perlu Revisi'),
  revisiMasuk('Revisi masuk', 'Revisi Masuk'),
  daftarTunggu('Daftar Tunggu', 'Daftar Tunggu');

  const PendaftaranStatusFilter(this.menuLabel, this.chipLabel);

  final String menuLabel;
  final String chipLabel;
}

/// Variasi kontrol filter yang ditampilkan pada galeri preview Pendaftaran.
enum PendaftaranPreviewVariant { standard, peminatanFilter }

/// Model data ringkas pendaftar pada daftar pendaftaran.
class PendaftaranItem {
  const PendaftaranItem({
    required this.nama,
    required this.noPendaftaran,
    required this.peminatan,
    required this.peminatanDisplay,
    required this.status,
  });

  final String nama;
  final String noPendaftaran;
  final String peminatan;
  final String peminatanDisplay;
  final PendaftaranStatusFilter status;

  PvBadgeVariant get badgeVariant {
    switch (status) {
      case PendaftaranStatusFilter.diajukanBaru:
      case PendaftaranStatusFilter.revisiMasuk:
        return PvBadgeVariant.pending;
      case PendaftaranStatusFilter.valid:
        return PvBadgeVariant.approved;
      case PendaftaranStatusFilter.perluRevisi:
        return PvBadgeVariant.rejected;
      case PendaftaranStatusFilter.daftarTunggu:
      case PendaftaranStatusFilter.semua:
        return PvBadgeVariant.neutral;
    }
  }
}

/// Helper statistik untuk menghitung total pendaftar dan jumlah per status.
extension PendaftaranItemStats on List<PendaftaranItem> {
  int get totalPendaftar => length;

  int countByStatus(PendaftaranStatusFilter status) {
    if (status == PendaftaranStatusFilter.semua) {
      return length;
    }
    return where((item) => item.status == status).length;
  }

  int get totalDiajukanBaru =>
      countByStatus(PendaftaranStatusFilter.diajukanBaru);

  int get totalValid => countByStatus(PendaftaranStatusFilter.valid);

  int get totalPerluRevisi =>
      countByStatus(PendaftaranStatusFilter.perluRevisi);

  int get totalRevisiMasuk =>
      countByStatus(PendaftaranStatusFilter.revisiMasuk);

  int get totalDaftarTunggu =>
      countByStatus(PendaftaranStatusFilter.daftarTunggu);
}

/// P1, P3–P5 · Halaman Daftar Pendaftaran dengan filter dan Empty State.
class PendaftaranScreen extends StatefulWidget {
  const PendaftaranScreen({
    super.key,
    this.items = defaultItems,
    this.initialQuery = '',
    this.initialStatus = PendaftaranStatusFilter.semua,
    this.initialPeminatan = 'Semua Peminatan',
    this.previewVariant = PendaftaranPreviewVariant.standard,
    this.showBottomNav = true,
    this.onFastVerify,
    this.onSelectItem,
    this.onBottomNavTap,
  });

  final List<PendaftaranItem> items;
  final String initialQuery;
  final PendaftaranStatusFilter initialStatus;
  final String initialPeminatan;
  final PendaftaranPreviewVariant previewVariant;
  final bool showBottomNav;
  final VoidCallback? onFastVerify;
  final ValueChanged<PendaftaranItem>? onSelectItem;
  final ValueChanged<int>? onBottomNavTap;

  static const List<String> peminatanOptions = [
    'Semua Peminatan',
    'Rekayasa Perangkat Lunak',
    'Rekayasa Multimedia',
    'Akuntansi',
    'Administrasi Bisnis',
    'Teknik Mesin',
  ];

  static const List<PendaftaranItem> defaultItems = [
    PendaftaranItem(
      nama: 'Andi Pratama',
      noPendaftaran: 'PV-2026-000101',
      peminatan: 'Rekayasa Perangkat Lunak',
      peminatanDisplay: 'Rekayasa Perangkat Lunak',
      status: PendaftaranStatusFilter.diajukanBaru,
    ),
    PendaftaranItem(
      nama: 'Bella Safitri',
      noPendaftaran: 'PV-2026-000114',
      peminatan: 'Rekayasa Multimedia',
      peminatanDisplay: 'Rekayasa Multimedia',
      status: PendaftaranStatusFilter.diajukanBaru,
    ),
    PendaftaranItem(
      nama: 'Chandra Wijaya',
      noPendaftaran: 'PV-2026-000123',
      peminatan: 'Akuntansi',
      peminatanDisplay: 'Akuntansi',
      status: PendaftaranStatusFilter.valid,
    ),
    PendaftaranItem(
      nama: 'Dewi Anggraini',
      noPendaftaran: 'PV-2026-000131',
      peminatan: 'Rekayasa Perangkat Lunak',
      peminatanDisplay: 'Rekayasa Perangkat Lunak',
      status: PendaftaranStatusFilter.perluRevisi,
    ),
    PendaftaranItem(
      nama: 'Eko Saputra',
      noPendaftaran: 'PV-2026-000142',
      peminatan: 'Administrasi Bisnis',
      peminatanDisplay: 'Adm. Bisnis',
      status: PendaftaranStatusFilter.daftarTunggu,
    ),
    PendaftaranItem(
      nama: 'Fadli Nugraha',
      noPendaftaran: 'PV-2026-000153',
      peminatan: 'Teknik Mesin',
      peminatanDisplay: 'Teknik Mesin',
      status: PendaftaranStatusFilter.diajukanBaru,
    ),
    PendaftaranItem(
      nama: 'Gita Permata',
      noPendaftaran: 'PV-2026-000164',
      peminatan: 'Akuntansi',
      peminatanDisplay: 'Akuntansi',
      status: PendaftaranStatusFilter.revisiMasuk,
    ),
  ];

  @override
  State<PendaftaranScreen> createState() => _PendaftaranScreenState();
}

class _PendaftaranScreenState extends State<PendaftaranScreen> {
  late final TextEditingController _searchController;
  late PendaftaranStatusFilter _selectedStatus;
  late String _selectedPeminatan;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);
    _selectedStatus = widget.initialStatus;
    _selectedPeminatan = widget.initialPeminatan;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<PendaftaranItem> get _filteredItems {
    final query = _searchController.text.trim().toLowerCase();
    return widget.items.where((item) {
      final matchesQuery =
          query.isEmpty ||
          item.nama.toLowerCase().contains(query) ||
          item.noPendaftaran.toLowerCase().contains(query);
      final matchesStatus =
          _selectedStatus == PendaftaranStatusFilter.semua ||
          item.status == _selectedStatus;
      final matchesPeminatan =
          _selectedPeminatan == 'Semua Peminatan' ||
          item.peminatan == _selectedPeminatan;
      return matchesQuery && matchesStatus && matchesPeminatan;
    }).toList();
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _selectedStatus = PendaftaranStatusFilter.semua;
      _selectedPeminatan = 'Semua Peminatan';
    });
    PvToast.show(context, 'Filter direset', type: PvToastType.info);
  }

  void _applyFilter(VoidCallback change) {
    setState(change);
    PvToast.show(
      context,
      'Menampilkan ${_filteredItems.length} pendaftar',
      type: PvToastType.info,
    );
  }

  String get _peminatanTriggerLabel => _selectedPeminatan == 'Semua Peminatan'
      ? 'Peminatan: Semua'
      : 'Peminatan: $_selectedPeminatan';

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredItems;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const PvAppBar(title: 'Pendaftaran', showBackButton: false),
      bottomNavigationBar: widget.showBottomNav
          ? PvBottomNav(
              currentIndex: 1,
              items: const [
                PvBottomNavItem(
                  label: 'Dashboard',
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                ),
                PvBottomNavItem(
                  label: 'Pendaftaran',
                  icon: Icons.assignment_outlined,
                  activeIcon: Icons.assignment_rounded,
                ),
                PvBottomNavItem(
                  label: 'Profil',
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                ),
              ],
              onTap: (index) {
                if (widget.onBottomNavTap != null) {
                  widget.onBottomNavTap!(index);
                  return;
                }
                if (index != 1) {
                  Navigator.of(context).maybePop();
                }
              },
            )
          : null,
      body: Column(
        children: [
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.space16,
              AppSpacing.space12,
              AppSpacing.space16,
              AppSpacing.space12,
            ),
            child: Column(
              children: [
                PvSearchField(
                  controller: _searchController,
                  hintText: 'Cari nama atau no. pendaftaran',
                  onChanged: (_) => setState(() {}),
                  onClear: () => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.space12),
                Row(
                  children: [
                    Expanded(
                      child: _FilterDropdownButton<PendaftaranStatusFilter>(
                        label: 'Status: ${_selectedStatus.chipLabel}',
                        selectedValue: _selectedStatus,
                        items: PendaftaranStatusFilter.values,
                        itemLabel: (item) => item.menuLabel,
                        onSelected: (value) =>
                            _applyFilter(() => _selectedStatus = value),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    PvButton(
                      label: 'Fast Verify',
                      icon: Icons.bolt_rounded,
                      variant: PvButtonVariant.primary,
                      size: PvButtonSize.medium,
                      onPressed:
                          widget.onFastVerify ??
                          () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const FastVerifyScreen(),
                            ),
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space8),
                _FilterDropdownButton<String>(
                  label: _peminatanTriggerLabel,
                  selectedValue: _selectedPeminatan,
                  items: PendaftaranScreen.peminatanOptions,
                  itemLabel: (item) => item,
                  onSelected: (value) =>
                      _applyFilter(() => _selectedPeminatan = value),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),
          Expanded(
            child: filtered.isEmpty
                ? _PendaftaranEmptyState(onReset: _resetFilters)
                : ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.space16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.space8),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return PvListItem(
                        title: item.nama,
                        subtitle:
                            '${item.noPendaftaran} · ${item.peminatanDisplay}',
                        badge: PvBadge(
                          label: item.status.chipLabel,
                          variant: item.badgeVariant,
                          compact: true,
                        ),
                        onTap: () => widget.onSelectItem?.call(item),
                      );
                    },
                  ),
          ),
        ],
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
    return LayoutBuilder(
      builder: (context, constraints) {
        return PopupMenuButton<T>(
          initialValue: selectedValue,
          onSelected: onSelected,
          offset: const Offset(0, 44),
          color: AppColors.surface,
          elevation: 4,
          constraints: BoxConstraints(
            minWidth: constraints.maxWidth,
            maxWidth: constraints.maxWidth,
          ),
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
      },
    );
  }
}

class _PendaftaranEmptyState extends StatelessWidget {
  const _PendaftaranEmptyState({required this.onReset});

  final VoidCallback onReset;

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
            const Text(
              'Tidak ada pendaftar ditemukan',
              style: AppTextStyles.title,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.space4),
            const Text(
              'Coba kata kunci atau filter lain',
              style: AppTextStyles.bodyMuted,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.space16),
            PvButton(
              label: 'Hapus Pencarian & Filter',
              variant: PvButtonVariant.secondary,
              size: PvButtonSize.medium,
              isFullWidth: true,
              onPressed: onReset,
            ),
          ],
        ),
      ),
    );
  }
}