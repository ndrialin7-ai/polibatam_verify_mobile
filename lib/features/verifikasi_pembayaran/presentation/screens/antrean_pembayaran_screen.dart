import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_app_bar.dart';
import '../../../../core/widgets/pv_bottom_nav.dart';
import '../../../../core/widgets/pv_button.dart';
import '../../../../core/widgets/pv_search_field.dart';
import '../../../../core/widgets/pv_toast.dart';
import '../../../fast_verify_pembayaran/presentation/screens/kartu_tagihan_screen.dart';
import '../../domain/models/tagihan_pembayaran.dart';
import '../widgets/jenis_filter_dropdown.dart';
import '../widgets/pembayaran_card.dart';
import 'detail_pembayaran_screen.dart';

/// PK1 · Halaman Daftar Pembayaran (Admin Keuangan) dengan pencarian, filter
/// peminatan, filter jenis pembayaran, dan tombol Fast Verify.
class AntreanPembayaranScreen extends StatefulWidget {
  const AntreanPembayaranScreen({
    super.key,
    this.items = TagihanPembayaran.defaultList,
    this.initialQuery = '',
    this.initialPeminatan = 'Semua Peminatan',
    this.initialJenis = JenisTagihanFilter.semua,
    this.initialStatus,
    this.showBottomNav = true,
    this.onFastVerify,
    this.onSelectItem,
    this.onTagihanChanged,
    this.onBottomNavTap,
  });

  static const List<String> peminatanOptions = [
    'Semua Peminatan',
    'Rekayasa Perangkat Lunak',
    'Rekayasa Multimedia',
    'Akuntansi',
    'Administrasi Bisnis',
    'Teknik Mesin',
  ];

  final List<TagihanPembayaran> items;
  final String initialQuery;
  final String initialPeminatan;
  final JenisTagihanFilter initialJenis;

  /// Filter status persis sesuai teks kartu statistik Dasbor Keuangan
  /// ("Siap diputuskan", "Menunggu verifikasi", "Lunas", "Menunggu berkas").
  final String? initialStatus;
  final bool showBottomNav;
  final VoidCallback? onFastVerify;
  final ValueChanged<TagihanPembayaran>? onSelectItem;
  final ValueChanged<TagihanPembayaran>? onTagihanChanged;
  final ValueChanged<int>? onBottomNavTap;

  @override
  State<AntreanPembayaranScreen> createState() =>
      _AntreanPembayaranScreenState();
}

class _AntreanPembayaranScreenState extends State<AntreanPembayaranScreen> {
  late final TextEditingController _searchController;
  late List<TagihanPembayaran> _items;
  late String _selectedPeminatan;
  late JenisTagihanFilter _selectedJenis;
  String? _selectedStatus;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialQuery);
    _items = List<TagihanPembayaran>.from(widget.items);
    _selectedPeminatan = widget.initialPeminatan;
    _selectedJenis = widget.initialJenis;
    _selectedStatus = widget.initialStatus;
  }

  @override
  void didUpdateWidget(covariant AntreanPembayaranScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items != widget.items) {
      _items = List<TagihanPembayaran>.from(widget.items);
    }
    if (oldWidget.initialStatus != widget.initialStatus) {
      _selectedStatus = widget.initialStatus;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<TagihanPembayaran> get _filteredItems {
    final query = _searchController.text.trim().toLowerCase();
    return _items.where((item) {
      final matchesQuery = query.isEmpty ||
          item.nama.toLowerCase().contains(query) ||
          item.noPendaftaran.toLowerCase().contains(query);
      final matchesPeminatan = _selectedPeminatan == 'Semua Peminatan' ||
          item.peminatan == _selectedPeminatan;
      final matchesJenis = switch (_selectedJenis) {
        JenisTagihanFilter.semua => true,
        JenisTagihanFilter.formulir =>
          item.jenisTagihan == JenisTagihan.formulir,
        JenisTagihanFilter.semester =>
          item.jenisTagihan == JenisTagihan.semester,
      };
      final statusFilter = _selectedStatus?.trim();
      final matchesStatus = statusFilter == null || statusFilter.isEmpty
          ? true
          : switch (statusFilter) {
              'Siap diputuskan' =>
                item.statusPembayaran == StatusPembayaran.menungguVerifikasi &&
                    item.statusBerkas == StatusBerkasPembayaran.valid,
              'Menunggu verifikasi' =>
                item.statusPembayaran == StatusPembayaran.menungguVerifikasi,
              'Lunas' => item.statusPembayaran == StatusPembayaran.lunas,
              'Menunggu berkas' =>
                item.statusPembayaran == StatusPembayaran.menungguVerifikasi &&
                    item.statusBerkas ==
                        StatusBerkasPembayaran.menungguVerifikasi,
              _ => item.statusDaftarLabel == statusFilter,
            };
      return matchesQuery && matchesPeminatan && matchesJenis && matchesStatus;
    }).toList();
  }

  String get _peminatanTriggerLabel => _selectedPeminatan == 'Semua Peminatan'
      ? 'Peminatan: Semua'
      : 'Peminatan: $_selectedPeminatan';

  void _applyFilter(VoidCallback change) {
    setState(change);
    PvToast.show(
      context,
      'Menampilkan ${_filteredItems.length} pembayaran',
      type: PvToastType.info,
    );
  }

  void _resetFilters() {
    setState(() {
      _searchController.clear();
      _selectedPeminatan = 'Semua Peminatan';
      _selectedJenis = JenisTagihanFilter.semua;
      _selectedStatus = null;
    });
    PvToast.show(context, 'Filter direset', type: PvToastType.info);
  }

  void _openFastVerify() {
    if (widget.onFastVerify != null) {
      widget.onFastVerify!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => KartuTagihanScreen(
          initialQueue: _items,
          onTagihanChanged: _updateTagihan,
        ),
      ),
    );
  }

  void _updateTagihan(TagihanPembayaran updated) {
    final index = _items.indexWhere(
      (item) => item.noPendaftaran == updated.noPendaftaran,
    );
    if (index != -1) {
      setState(() {
        _items[index] = updated;
      });
    }
    widget.onTagihanChanged?.call(updated);
  }

  void _openDetail(TagihanPembayaran tagihan) {
    if (widget.onSelectItem != null) {
      widget.onSelectItem!(tagihan);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetailPembayaranScreen(
          tagihan: tagihan,
          onTagihanChanged: _updateTagihan,
        ),
      ),
    );
  }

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
                if (index == 1) {
                  if (_selectedStatus != null ||
                      _selectedPeminatan != 'Semua Peminatan' ||
                      _selectedJenis != JenisTagihanFilter.semua ||
                      _searchController.text.isNotEmpty) {
                    setState(() {
                      _searchController.clear();
                      _selectedPeminatan = 'Semua Peminatan';
                      _selectedJenis = JenisTagihanFilter.semua;
                      _selectedStatus = null;
                    });
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  }
                  return;
                }
                Navigator.of(context).maybePop();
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                      child: PembayaranFilterDropdown<String>(
                        label: _peminatanTriggerLabel,
                        selectedValue: _selectedPeminatan,
                        items: AntreanPembayaranScreen.peminatanOptions,
                        itemLabel: (item) => item,
                        onSelected: (value) =>
                            _applyFilter(() => _selectedPeminatan = value),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space8),
                    PvButton(
                      label: 'Fast Verify',
                      icon: Icons.bolt_rounded,
                      variant: PvButtonVariant.primary,
                      size: PvButtonSize.medium,
                      onPressed: _openFastVerify,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space8),
                JenisFilterDropdown(
                  selectedFilter: _selectedJenis,
                  onSelected: (value) =>
                      _applyFilter(() => _selectedJenis = value),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.divider),
          Expanded(
            child: filtered.isEmpty
                ? _PembayaranEmptyState(onReset: _resetFilters)
                : ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.space16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.space12),
                    itemBuilder: (context, index) {
                      final tagihan = filtered[index];
                      return PembayaranCard(
                        tagihan: tagihan,
                        onTap: () => _openDetail(tagihan),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _PembayaranEmptyState extends StatelessWidget {
  const _PembayaranEmptyState({required this.onReset});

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
              'Tidak ada pembayaran ditemukan',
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
