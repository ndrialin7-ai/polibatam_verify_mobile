import 'package:flutter/material.dart';

import '../../system/widgets/tanpa_koneksi_screen.dart';
import '../api/api_client.dart';
import '../theme/app_colors.dart';

/// Memuat data lalu membangun isi. Galat koneksi → layar Tanpa Koneksi (HM-35) dengan "Coba lagi".
/// Panggil `PvPemuatState.muatUlang` lewat GlobalKey untuk menyegarkan setelah keputusan.
class PvPemuat<T> extends StatefulWidget {
  const PvPemuat({super.key, required this.muat, required this.builder});

  final Future<T> Function() muat;
  final Widget Function(BuildContext context, T data, Future<void> Function() muatUlang) builder;

  @override
  State<PvPemuat<T>> createState() => PvPemuatState<T>();
}

class PvPemuatState<T> extends State<PvPemuat<T>> {
  late Future<T> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.muat();
  }

  Future<void> muatUlang() async {
    final f = widget.muat();
    setState(() {
      _future = f;
    });
    try {
      await f;
    } catch (_) {
      // Galat ditampilkan oleh FutureBuilder.
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        }
        if (snap.hasError) {
          final galat = snap.error;
          return TanpaKoneksiScreen(
            key: ValueKey(galat is ApiException ? galat.message : '$galat'),
            onRetry: muatUlang,
            onBackToDashboard: Navigator.of(context).canPop() ? () => Navigator.of(context).maybePop() : null,
          );
        }
        return builder(context, snap.data as T, muatUlang);
      },
    );
  }

  Widget Function(BuildContext, T, Future<void> Function()) get builder => widget.builder;
}
