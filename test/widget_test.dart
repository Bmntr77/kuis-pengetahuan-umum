import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kuis_pengetahuan_umum/main.dart';

void main() {
  /// Membuka aplikasi dengan isi penyimpanan tertentu.
  Future<void> bukaAplikasi(
    WidgetTester tester, {
    Map<String, Object> data = const {},
  }) async {
    SharedPreferences.setMockInitialValues(data);
    await tester.pumpWidget(const KuisApp());
    await tester.pumpAndSettle();
  }

  testWidgets('app baru menampilkan nama app dan soal contoh', (tester) async {
    await bukaAplikasi(tester);

    expect(find.text('Kuis Pengetahuan Umum'), findsOneWidget);
    expect(find.text('15 soal • 5 kategori'), findsOneWidget);
  });

  testWidgets('daftar kosong menampilkan pesan yang jelas', (tester) async {
    await bukaAplikasi(tester, data: {'daftar_soal': '[]'});

    expect(find.text('Belum ada data soal'), findsOneWidget);
  });

  testWidgets('form kosong tidak bisa disimpan', (tester) async {
    await bukaAplikasi(tester);
    // Layar dibuat tinggi supaya semua isi form terlihat sekaligus.
    tester.view.physicalSize = const Size(1200, 3600);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.tap(find.text('Tambah Soal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan Soal'));
    await tester.pumpAndSettle();

    expect(find.text('Pertanyaan wajib diisi'), findsOneWidget);
    expect(find.text('Pilihan A wajib diisi'), findsOneWidget);
    expect(find.text('Pilih jawaban yang benar'), findsOneWidget);
  });
}
