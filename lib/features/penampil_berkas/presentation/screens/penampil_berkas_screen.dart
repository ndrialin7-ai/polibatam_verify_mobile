import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdfx/pdfx.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_button.dart';
import '../../../../data/repository_scope.dart';
import '../../../verifikasi_berkas/domain/models/pendaftar.dart';

/// Aksi verifikasi dokumen dari layar penampil berkas.
enum PenampilBerkasAction { valid, tolak }

/// Hasil aksi verifikasi dokumen yang dikembalikan oleh [PenampilBerkasScreen].
class PenampilBerkasResult {
  const PenampilBerkasResult({
    required this.dokumenIndex,
    required this.action,
  });

  final int dokumenIndex;
  final PenampilBerkasAction action;
}

/// Penampil & Zoom Dokumen (HM-12 & HM-25) dengan InteractiveViewer dan kontrol zoom.
class PenampilBerkasScreen extends StatefulWidget {
  const PenampilBerkasScreen({
    super.key,
    required this.pendaftar,
    this.initialIndex = 0,
    this.showVerificationActions,
  });

  final Pendaftar pendaftar;
  final int initialIndex;
  final bool? showVerificationActions;

  @override
  State<PenampilBerkasScreen> createState() => _PenampilBerkasScreenState();
}

class _PenampilBerkasScreenState extends State<PenampilBerkasScreen> {
  static const double _minScale = 1.0;
  static const double _maxScale = 3.0;
  static const double _defaultScale = 1.5;

  late int _currentIndex;
  late final TransformationController _transformController;
  final Set<int> _activePointers = <int>{};
  Timer? _doubleTapTimer;
  Offset? _lastTapPosition;
  Offset? _tapDownPosition;
  int? _tapPointer;
  bool _tapMoved = false;
  bool _multiplePointers = false;
  double _currentScale = _defaultScale;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(
      0,
      widget.pendaftar.dokumen.length - 1,
    );
    _transformController = TransformationController(
      Matrix4.identity()
        ..scaleByDouble(_defaultScale, _defaultScale, _defaultScale, 1.0),
    );
    _transformController.addListener(_syncScaleFromMatrix);
  }

  @override
  void dispose() {
    _doubleTapTimer?.cancel();
    _transformController.removeListener(_syncScaleFromMatrix);
    _transformController.dispose();
    super.dispose();
  }

  void _syncScaleFromMatrix() {
    final scale = _transformController.value.getMaxScaleOnAxis();
    if ((scale - _currentScale).abs() > 0.01 && mounted) {
      setState(() => _currentScale = scale.clamp(_minScale, _maxScale));
    }
  }

  void _setScale(double newScale) {
    final clamped = newScale.clamp(_minScale, _maxScale);
    _transformController.value = Matrix4.identity()
      ..scaleByDouble(clamped, clamped, clamped, 1.0);
    setState(() => _currentScale = clamped);
  }

  void _handleDoubleTap() {
    if (_currentScale > 1.2) {
      _setScale(1.0);
    } else {
      _setScale(_defaultScale);
    }
  }

  void _handlePointerDown(PointerDownEvent event) {
    _activePointers.add(event.pointer);
    if (_activePointers.length == 1) {
      _tapPointer = event.pointer;
      _tapDownPosition = event.position;
      _tapMoved = false;
      _multiplePointers = false;
      return;
    }

    _multiplePointers = true;
    _doubleTapTimer?.cancel();
    _lastTapPosition = null;
  }

  void _handlePointerMove(PointerMoveEvent event) {
    final downPosition = _tapDownPosition;
    if (_tapPointer == event.pointer &&
        downPosition != null &&
        (event.position - downPosition).distance > kTouchSlop) {
      _tapMoved = true;
      _doubleTapTimer?.cancel();
      _lastTapPosition = null;
    }
  }

  void _handlePointerUp(PointerUpEvent event) {
    final isTap =
        _activePointers.length == 1 &&
        _tapPointer == event.pointer &&
        !_tapMoved &&
        !_multiplePointers;
    _activePointers.remove(event.pointer);
    if (_activePointers.isNotEmpty) {
      _multiplePointers = true;
      return;
    }

    if (isTap) _registerTap(event.position);
    _resetTapCandidate();
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    _activePointers.remove(event.pointer);
    _doubleTapTimer?.cancel();
    _lastTapPosition = null;
    if (_activePointers.isEmpty) _resetTapCandidate();
  }

  void _registerTap(Offset position) {
    final isSecondTap =
        _doubleTapTimer?.isActive == true &&
        _lastTapPosition != null &&
        (_lastTapPosition! - position).distance <= kDoubleTapSlop;
    if (isSecondTap) {
      _doubleTapTimer?.cancel();
      _lastTapPosition = null;
      _handleDoubleTap();
      return;
    }

    _doubleTapTimer?.cancel();
    _lastTapPosition = position;
    _doubleTapTimer = Timer(kDoubleTapTimeout, () {
      _lastTapPosition = null;
      _doubleTapTimer = null;
    });
  }

  void _resetTapCandidate() {
    _tapPointer = null;
    _tapDownPosition = null;
    _tapMoved = false;
    _multiplePointers = false;
  }

  void _selectDocument(int index) {
    setState(() => _currentIndex = index);
    _setScale(_defaultScale);
  }

  String _documentLabel(DokumenPendaftar dokumen) {
    return dokumen.kode == 'SKHU' ? 'Transkrip' : dokumen.kode;
  }

  @override
  Widget build(BuildContext context) {
    final dokumen = widget.pendaftar.dokumen[_currentIndex];
    final documentLabel = _documentLabel(dokumen);
    final zoomPercent = '${(_currentScale * 100).round()}%';
    final showActions =
        widget.showVerificationActions ??
        (widget.pendaftar.statusBerkas == StatusBerkas.diajukan);

    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.surface,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: AppColors.primaryDark,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: AppColors.surface),
          tooltip: 'Tutup',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          documentLabel,
          style: AppTextStyles.title.copyWith(color: AppColors.surface),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Listener(
                onPointerDown: _handlePointerDown,
                onPointerMove: _handlePointerMove,
                onPointerUp: _handlePointerUp,
                onPointerCancel: _handlePointerCancel,
                child: InteractiveViewer(
                  transformationController: _transformController,
                  minScale: _minScale,
                  maxScale: _maxScale,
                  boundaryMargin: const EdgeInsets.all(AppSpacing.space32),
                  child: IsiBerkasMemori(key: ValueKey(dokumen.berkasId), berkasId: dokumen.berkasId, pdf: dokumen.isPdf, label: dokumen.kode),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space20,
                vertical: AppSpacing.space12,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Cubit / ketuk dua kali untuk memperbesar',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.borderStrong,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.space12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space8,
                      vertical: AppSpacing.space4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusControl,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_rounded, size: 18),
                          color: AppColors.textPrimary,
                          onPressed: () => _setScale(_currentScale - 0.25),
                          tooltip: 'Perkecil',
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.space8,
                          ),
                          child: Text(
                            zoomPercent,
                            style: AppTextStyles.labelCompact,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_rounded, size: 18),
                          color: AppColors.textPrimary,
                          onPressed: () => _setScale(_currentScale + 0.25),
                          tooltip: 'Perbesar',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space16),
                  Row(
                    children: [
                      for (
                        var i = 0;
                        i < widget.pendaftar.dokumen.length;
                        i++
                      ) ...[
                        Expanded(
                          child: _DocumentTabButton(
                            label: _documentLabel(widget.pendaftar.dokumen[i]),
                            isSelected: i == _currentIndex,
                            onTap: () => _selectDocument(i),
                          ),
                        ),
                        if (i < widget.pendaftar.dokumen.length - 1)
                          const SizedBox(width: AppSpacing.space8),
                      ],
                    ],
                  ),
                  if (showActions) ...[
                    const SizedBox(height: AppSpacing.space12),
                    Row(
                      children: [
                        Expanded(
                          child: PvButton(
                            label: 'Tolak',
                            variant: PvButtonVariant.danger,
                            size: PvButtonSize.medium,
                            onPressed: () => Navigator.of(context).pop(
                              PenampilBerkasResult(
                                dokumenIndex: _currentIndex,
                                action: PenampilBerkasAction.tolak,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.space12),
                        Expanded(
                          child: PvButton(
                            label: 'Valid',
                            variant: PvButtonVariant.primary,
                            size: PvButtonSize.medium,
                            onPressed: () => Navigator.of(context).pop(
                              PenampilBerkasResult(
                                dokumenIndex: _currentIndex,
                                action: PenampilBerkasAction.valid,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DocumentTabButton extends StatelessWidget {
  const _DocumentTabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
      child: Container(
        height: AppSpacing.space40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.divider,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelCompact.copyWith(
            color: isSelected ? AppColors.surface : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

/// Memuat berkas lewat tautan bertanda tangan dan menampilkannya dari memori saja (tidak disimpan ke disk).
class IsiBerkasMemori extends StatefulWidget {
  const IsiBerkasMemori({super.key, required this.berkasId, required this.pdf, required this.label});

  final int? berkasId;
  final bool pdf;
  final String label;

  @override
  State<IsiBerkasMemori> createState() => _IsiBerkasState();
}

class _IsiBerkasState extends State<IsiBerkasMemori> {
  Future<List<Uint8List>>? _halaman;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _halaman ??= _muat();
  }

  Future<List<Uint8List>> _muat() async {
    final id = widget.berkasId;
    if (id == null) return const [];
    final bytes = await RepositoryScope.of(context).unduhBerkas(id);
    if (bytes.isEmpty || !widget.pdf) return [bytes];
    final doc = await PdfDocument.openData(bytes);
    try {
      return [
        for (var i = 1; i <= doc.pagesCount; i++) await _render(doc, i),
      ];
    } finally {
      await doc.close();
    }
  }

  Future<Uint8List> _render(PdfDocument doc, int nomor) async {
    final page = await doc.getPage(nomor);
    try {
      final img = await page.render(width: page.width * 2, height: page.height * 2, format: PdfPageImageFormat.png);
      return img!.bytes;
    } finally {
      await page.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Uint8List>>(
      future: _halaman,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(color: AppColors.surface));
        }
        final halaman = snap.data ?? const [];
        if (snap.hasError || halaman.isEmpty || halaman.first.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.space24),
              child: Text(
                snap.hasError ? 'Berkas ${widget.label} gagal dimuat. Tutup lalu buka kembali.' : 'Pratinjau ${widget.label} tidak tersedia.',
                style: AppTextStyles.body.copyWith(color: AppColors.surface),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.space16),
          child: Column(
            children: [
              for (final h in halaman)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.space12),
                  child: Image.memory(h, fit: BoxFit.contain, gaplessPlayback: true),
                ),
            ],
          ),
        );
      },
    );
  }
}
