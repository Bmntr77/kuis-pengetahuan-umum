import 'package:flutter_test/flutter_test.dart';

import 'package:kuis_pengetahuan_umum/models/hasil_kuis.dart';
import 'package:kuis_pengetahuan_umum/models/soal.dart';

void main() {
  group('Soal', () {
    final soal = Soal(
      id: '1',
      pertanyaan: 'Planet terbesar di tata surya?',
      pilihan: ['Mars', 'Jupiter', 'Venus', 'Bumi'],
      jawabanBenar: 1,
      kategori: 'Sains',
    );

    test('toJson lalu fromJson menghasilkan data yang sama', () {
      final hasil = Soal.fromJson(soal.toJson());

      expect(hasil.id, soal.id);
      expect(hasil.pertanyaan, soal.pertanyaan);
      expect(hasil.pilihan, soal.pilihan);
      expect(hasil.jawabanBenar, soal.jawabanBenar);
      expect(hasil.kategori, soal.kategori);
    });

    test('teksJawabanBenar mengambil pilihan yang benar', () {
      expect(soal.teksJawabanBenar, 'Jupiter');
    });

    test('data lama tanpa kategori dianggap Umum', () {
      final json = soal.toJson()..remove('kategori');
      expect(Soal.fromJson(json).kategori, 'Umum');
    });
  });

  group('HasilKuis', () {
    HasilKuis buat(int benar, int total) => HasilKuis(
      id: '1',
      jumlahBenar: benar,
      totalSoal: total,
      tanggal: DateTime(2026, 12, 17, 9, 5),
      kategori: 'Sains',
    );

    test('skor dihitung dalam skala 0 sampai 100 dan dibulatkan', () {
      expect(buat(3, 3).skor, 100);
      expect(buat(2, 3).skor, 67);
      expect(buat(0, 5).skor, 0);
    });

    test('skor 0 jika tidak ada soal (tidak membagi dengan nol)', () {
      expect(buat(0, 0).skor, 0);
    });

    test('toJson lalu fromJson menghasilkan data yang sama', () {
      final asli = buat(2, 3);
      final hasil = HasilKuis.fromJson(asli.toJson());

      expect(hasil.jumlahBenar, asli.jumlahBenar);
      expect(hasil.totalSoal, asli.totalSoal);
      expect(hasil.tanggal, asli.tanggal);
      expect(hasil.kategori, asli.kategori);
    });
  });
}
