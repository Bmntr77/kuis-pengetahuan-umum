import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/hasil_kuis.dart';
import '../models/soal.dart';
import '../utils/helper.dart';
import '../utils/tema.dart';
import 'kuis_page.dart';

/// Halaman hasil: menampilkan skor akhir dan review setiap jawaban.
class HasilPage extends StatelessWidget {
  final HasilKuis hasil;

  /// Soal yang dimainkan, sesuai urutan saat kuis.
  final List<Soal> daftarSoal;

  /// Jawaban pengguna untuk tiap soal, urutannya sama dengan [daftarSoal].
  final List<int?> jawaban;

  /// Disimpan supaya "Main Lagi" memakai pengaturan timer yang sama.
  final int? detikPerSoal;

  /// Jawaban benar berturut-turut terbanyak selama kuis.
  final int beruntunTerbaik;

  const HasilPage({
    super.key,
    required this.hasil,
    required this.daftarSoal,
    required this.jawaban,
    this.detikPerSoal,
    this.beruntunTerbaik = 0,
  });

  void _mainLagi(BuildContext context) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => KuisPage(
          daftarSoal: daftarSoal,
          kategori: hasil.kategori,
          detikPerSoal: detikPerSoal,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Ikon status bar (jam, baterai) dibuat putih karena latarnya gelap.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(gradient: gradienUtama),
          child: SafeArea(
            // Item ke-0 adalah ringkasan skor, item berikutnya review tiap soal.
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: daftarSoal.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _RingkasanSkor(
                    hasil: hasil,
                    beruntunTerbaik: beruntunTerbaik,
                    onMainLagi: () => _mainLagi(context),
                    onBeranda: () => Navigator.pop(context),
                  );
                }
                final i = index - 1;
                return _ReviewSoal(
                  nomor: i + 1,
                  soal: daftarSoal[i],
                  jawabanPengguna: jawaban[i],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _RingkasanSkor extends StatelessWidget {
  final HasilKuis hasil;
  final int beruntunTerbaik;
  final VoidCallback onMainLagi;
  final VoidCallback onBeranda;

  const _RingkasanSkor({
    required this.hasil,
    required this.beruntunTerbaik,
    required this.onMainLagi,
    required this.onBeranda,
  });

  /// 3 bintang untuk skor 80 ke atas, 2 untuk 50 ke atas, 1 jika ada yang benar.
  int get _jumlahBintang {
    if (hasil.skor >= 80) return 3;
    if (hasil.skor >= 50) return 2;
    if (hasil.skor > 0) return 1;
    return 0;
  }

  /// Warna piala: emas, perak, atau perunggu.
  Color get _warnaPiala {
    if (hasil.skor >= 80) return const Color(0xFFFCC419);
    if (hasil.skor >= 50) return const Color(0xFFCED4DA);
    return const Color(0xFFD9480F);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 16),
        // Piala muncul dengan efek membesar.
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.elasticOut,
          builder: (context, nilai, child) =>
              Transform.scale(scale: nilai, child: child),
          child: Icon(Icons.emoji_events, size: 110, color: _warnaPiala),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < 3; i++)
              Icon(
                i < _jumlahBintang ? Icons.star_rounded : Icons.star_outline,
                size: 40,
                color: const Color(0xFFFCC419),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          pesanSkor(hasil.skor),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        // Angka skor naik dari 0 sampai nilai akhir.
        TweenAnimationBuilder<int>(
          tween: IntTween(begin: 0, end: hasil.skor),
          duration: const Duration(milliseconds: 1200),
          builder: (context, nilai, _) => Text(
            '$nilai',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 72,
              fontWeight: FontWeight.w900,
              height: 1.1,
            ),
          ),
        ),
        const Text('SKOR', style: TextStyle(color: Colors.white70)),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _KotakInfo(
              label: 'Benar',
              nilai: '${hasil.jumlahBenar}/${hasil.totalSoal}',
            ),
            const SizedBox(width: 12),
            _KotakInfo(label: 'Beruntun terbaik', nilai: '🔥 $beruntunTerbaik'),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onBeranda,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white54),
                  minimumSize: const Size.fromHeight(52),
                ),
                icon: const Icon(Icons.home),
                label: const Text('Beranda'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: onMainLagi,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: warnaUtama,
                  minimumSize: const Size.fromHeight(52),
                ),
                icon: const Icon(Icons.replay),
                label: const Text('Main Lagi'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 28),
        const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Review Jawaban',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// Kotak kecil transparan berisi satu angka ringkasan.
class _KotakInfo extends StatelessWidget {
  final String label;
  final String nilai;

  const _KotakInfo({required this.label, required this.nilai});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            nilai,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(label, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}

class _ReviewSoal extends StatelessWidget {
  final int nomor;
  final Soal soal;
  final int? jawabanPengguna;

  const _ReviewSoal({
    required this.nomor,
    required this.soal,
    required this.jawabanPengguna,
  });

  @override
  Widget build(BuildContext context) {
    final benar = jawabanPengguna == soal.jawabanBenar;
    final warna = benar ? Colors.green : Colors.red;
    final jawaban = jawabanPengguna;

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(benar ? Icons.check_circle : Icons.cancel, color: warna),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$nomor. ${soal.pertanyaan}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Jawabanmu: ${jawaban == null || jawaban == waktuHabis ? 'tidak dijawab (waktu habis)' : '${hurufPilihan[jawaban]}. ${soal.pilihan[jawaban]}'}',
                    style: TextStyle(color: warna.shade800),
                  ),
                  if (!benar)
                    Text(
                      'Jawaban benar: ${hurufPilihan[soal.jawabanBenar]}. ${soal.teksJawabanBenar}',
                      style: TextStyle(color: Colors.green.shade800),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
