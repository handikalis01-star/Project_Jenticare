import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jentikcare_local/main.dart';
import 'package:jentikcare_local/services/local_storage_service.dart';
import 'package:jentikcare_local/services/theme_service.dart';

void main() {
  testWidgets('gelap terang berfungsi', (tester) async {
    await LocalStorageService.initForTest();
    await tester.pumpWidget(const JentikApp(gelapAwal: false));
    await tester.pumpAndSettle();
    ThemeMode? getMode() =>
        (tester.state(find.byType(MaterialApp)).widget as MaterialApp)
            .themeMode;

    expect(getMode(), ThemeMode.light);

    ThemeService.instance.setGelap(true);
    await tester.pumpAndSettle();
    expect(getMode(), ThemeMode.dark);

    ThemeService.instance.setGelap(false);
    await tester.pumpAndSettle();
    expect(getMode(), ThemeMode.light);
  });

  test('tema gelap bertahan setelah restart (persistensi)', () async {
    await LocalStorageService.initForTest();
    ThemeService.instance.setGelap(true);
    await LocalStorageService.simpanTemaGelap(true);

    ThemeService.instance.setGelap(false);
    final baca = await LocalStorageService.bacaPengaturan();
    expect(baca.temaGelap, isTrue);
  });

  test('simpan tema gelap saat belum ada baris pengaturan', () async {
    await LocalStorageService.initForTest();
    final awal = await LocalStorageService.bacaPengaturan();
    expect(awal.temaGelap, isFalse);

    await LocalStorageService.simpanTemaGelap(true);
    final baca = await LocalStorageService.bacaPengaturan();
    expect(baca.temaGelap, isTrue);
  });
}
