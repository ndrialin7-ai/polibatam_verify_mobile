import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:polibatam_verify_mobile/core/theme/app_theme.dart';
import 'package:polibatam_verify_mobile/data/repository.dart';
import 'package:polibatam_verify_mobile/data/repository_scope.dart';

/// Pasang [home] di layar ponsel 390×844 dengan [repo] sebagai sumber data.
Future<void> pasang(WidgetTester tester, Widget home, PvRepository repo) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(RepositoryScope(
    repository: repo,
    child: MaterialApp(theme: AppTheme.light, home: home),
  ));
  await tester.pumpAndSettle();
}

/// Ketuk teks (gulir dulu bila perlu).
Future<void> ketuk(WidgetTester tester, Finder f) async {
  await tampilkan(tester, f);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

/// Gulir sampai [f] terbangun & terlihat (ListView membangun item secara malas).
Future<void> tampilkan(WidgetTester tester, Finder f) async {
  if (f.evaluate().isEmpty) {
    await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);
  }
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
}
