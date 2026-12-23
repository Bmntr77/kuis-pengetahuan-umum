import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kuis_pengetahuan_umum/models/hasil_kuis.dart';
import 'package:kuis_pengetahuan_umum/services/storage_service.dart';

void main() {
  // Setiap test dimulai dengan penyimpanan kosong, seperti app baru dipasang.
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('pertama kali dibuka langsung berisi 15 soal contoh', () async {
    expect(await StorageService.ambilSoal(), hasLength(15));
  });

  test('perubahan soal tetap ada saat dibaca lagi', () async {
    final daftar = await StorageService.ambilSoal();
    await StorageService.simpanSoal(daftar.take(2).toList());

    final hasil = await StorageService.ambilSoal();
    expect(hasil.map((s) => s.id), daftar.take(2).map((s) => s.id));
  });

  test('soal contoh tidak muncul lagi setelah semua soal dihapus', () async {
    await StorageService.simpanSoal([]);
    expect(await StorageService.ambilSoal(), isEmpty);
  });

  test('tambahRiwayat menambah tanpa menghapus riwayat lama', () async {
    HasilKuis buat(String id) => HasilKuis(
      id: id,
      jumlahBenar: 1,
      totalSoal: 2,
      tanggal: DateTime(2026, 12, 17),
    );
    await StorageService.tambahRiwayat(buat('a'));
    await StorageService.tambahRiwayat(buat('b'));

    final riwayat = await StorageService.ambilRiwayat();
    expect(riwayat.map((h) => h.id), ['a', 'b']);
  });
}
