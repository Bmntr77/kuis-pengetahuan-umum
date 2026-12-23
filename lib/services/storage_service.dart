import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../data/soal_contoh.dart';
import '../models/hasil_kuis.dart';
import '../models/soal.dart';

/// Mengurus semua penyimpanan data ke shared_preferences.
///
/// Setiap daftar disimpan sebagai satu teks JSON:
/// `List<Soal>` -> `List<Map>` (toJson) -> String (jsonEncode) -> disimpan.
/// Saat dibaca, urutannya dibalik: String -> jsonDecode -> fromJson.
class StorageService {
  static const String _kunciSoal = 'daftar_soal';
  static const String _kunciHasil = 'riwayat_hasil';

  // ---------- Soal ----------

  static Future<List<Soal>> ambilSoal() async {
    final prefs = await SharedPreferences.getInstance();
    final teks = prefs.getString(_kunciSoal);
    if (teks == null) {
      // Kunci belum pernah ada = aplikasi baru pertama kali dibuka.
      // Isi dengan soal contoh supaya kuis bisa langsung dimainkan.
      // (Kalau pengguna menghapus semua soal, kuncinya tetap ada berisi "[]",
      // jadi soal contoh tidak muncul lagi tanpa diminta.)
      final contoh = soalContoh();
      await simpanSoal(contoh);
      return contoh;
    }
    final List data = jsonDecode(teks) as List;
    return data
        .map((item) => Soal.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<void> simpanSoal(List<Soal> daftar) async {
    final prefs = await SharedPreferences.getInstance();
    final teks = jsonEncode(daftar.map((s) => s.toJson()).toList());
    await prefs.setString(_kunciSoal, teks);
  }

  // ---------- Riwayat hasil kuis ----------

  static Future<List<HasilKuis>> ambilRiwayat() async {
    final prefs = await SharedPreferences.getInstance();
    final teks = prefs.getString(_kunciHasil);
    if (teks == null) return [];
    final List data = jsonDecode(teks) as List;
    return data
        .map((item) => HasilKuis.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<void> simpanRiwayat(List<HasilKuis> daftar) async {
    final prefs = await SharedPreferences.getInstance();
    final teks = jsonEncode(daftar.map((h) => h.toJson()).toList());
    await prefs.setString(_kunciHasil, teks);
  }

  /// Menambahkan satu hasil kuis ke riwayat yang sudah ada.
  static Future<void> tambahRiwayat(HasilKuis hasil) async {
    final daftar = await ambilRiwayat();
    daftar.add(hasil);
    await simpanRiwayat(daftar);
  }
}
