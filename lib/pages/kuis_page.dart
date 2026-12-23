import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/hasil_kuis.dart';
import '../models/soal.dart';
import '../services/storage_service.dart';
import '../utils/tema.dart';
import 'hasil_page.dart';

/// Nilai khusus di daftar jawaban: soal tidak dijawab karena waktu habis.
const int waktuHabis = -1;

/// Halaman main kuis: menampilkan soal satu per satu dan menghitung skor.
class KuisPage extends StatefulWidget {
  final List<Soal> daftarSoal;

  /// Kategori yang dimainkan (untuk dicatat di riwayat).
  final String kategori;

  /// Batas waktu tiap soal dalam detik. null = tanpa timer.
  final int? detikPerSoal;

  const KuisPage({
    super.key,
    required this.daftarSoal,
    this.kategori = 'Semua',
    this.detikPerSoal,
  });

  @override
  State<KuisPage> createState() => _KuisPageState();
}

class _KuisPageState extends State<KuisPage> {
  /// Soal yang dimainkan: urutan soal dan urutan pilihannya sudah diacak.
  late final List<Soal> _soal;

  /// Jawaban pengguna untuk tiap soal.
  /// null = belum dijawab, [waktuHabis] = tidak sempat menjawab.
  late final List<int?> _jawaban;

  /// Posisi soal yang sedang tampil (mulai dari 0).
  int _index = 0;

  /// Jumlah jawaban benar berturut-turut, dan rekor terbaiknya.
  int _beruntun = 0;
  int _beruntunTerbaik = 0;

  bool _menyimpan = false;

  Timer? _timer;
  int _sisaDetik = 0;

  @override
  void initState() {
    super.initState();
    // Salin dulu lalu acak, supaya urutan di halaman daftar tidak ikut berubah.
    _soal = ([...widget.daftarSoal]..shuffle()).map(_acakPilihan).toList();
    _jawaban = List<int?>.filled(_soal.length, null);
    _mulaiTimer();
  }

  @override
  void dispose() {
    // Timer wajib dihentikan saat halaman ditutup.
    _timer?.cancel();
    super.dispose();
  }

  /// Membuat salinan soal dengan urutan pilihan yang diacak.
  /// Index jawaban benar dihitung ulang supaya tetap menunjuk teks yang sama.
  Soal _acakPilihan(Soal soal) {
    final urutan = [0, 1, 2, 3]..shuffle();
    return Soal(
      id: soal.id,
      pertanyaan: soal.pertanyaan,
      pilihan: urutan.map((i) => soal.pilihan[i]).toList(),
      jawabanBenar: urutan.indexOf(soal.jawabanBenar),
      kategori: soal.kategori,
    );
  }

  void _mulaiTimer() {
    _timer?.cancel();
    final detik = widget.detikPerSoal;
    if (detik == null) return;

    _sisaDetik = detik;
    // Timer.periodic menjalankan fungsi ini setiap 1 detik.
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_sisaDetik <= 1) {
        timer.cancel();
        setState(() {
          _sisaDetik = 0;
          _jawaban[_index] = waktuHabis;
          _beruntun = 0;
        });
      } else {
        setState(() => _sisaDetik--);
      }
    });
  }

  Soal get _soalSekarang => _soal[_index];
  int? get _dipilih => _jawaban[_index];
  bool get _sudahMenjawab => _dipilih != null;
  bool get _soalTerakhir => _index == _soal.length - 1;

  /// Menghitung berapa jawaban yang benar.
  int get _jumlahBenar {
    var benar = 0;
    for (var i = 0; i < _soal.length; i++) {
      if (_jawaban[i] == _soal[i].jawabanBenar) benar++;
    }
    return benar;
  }

  void _pilihJawaban(int index) {
    // Jawaban tidak bisa diganti setelah dipilih.
    if (_sudahMenjawab) return;
    _timer?.cancel();
    setState(() {
      _jawaban[_index] = index;
      if (index == _soalSekarang.jawabanBenar) {
        _beruntun++;
        if (_beruntun > _beruntunTerbaik) _beruntunTerbaik = _beruntun;
      } else {
        _beruntun = 0;
      }
    });
  }

  Future<void> _lanjut() async {
    if (!_soalTerakhir) {
      setState(() => _index++);
      _mulaiTimer();
      return;
    }
    await _selesai();
  }

  /// Menyimpan hasil ke riwayat lalu pindah ke halaman hasil.
  Future<void> _selesai() async {
    setState(() => _menyimpan = true);
    final hasil = HasilKuis(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      jumlahBenar: _jumlahBenar,
      totalSoal: _soal.length,
      kategori: widget.kategori,
      tanggal: DateTime.now(),
    );
    await StorageService.tambahRiwayat(hasil);
    if (!mounted) return;

    // pushReplacement: halaman kuis diganti halaman hasil, jadi tombol back
    // di halaman hasil langsung kembali ke daftar soal.
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HasilPage(
          hasil: hasil,
          daftarSoal: _soal,
          jawaban: _jawaban,
          detikPerSoal: widget.detikPerSoal,
          beruntunTerbaik: _beruntunTerbaik,
        ),
      ),
    );
  }

  Future<bool> _konfirmasiKeluar() async {
    final keluar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari kuis?'),
        content: const Text('Progres kuis ini akan hilang dan tidak disimpan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Lanjut Main'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    return keluar ?? false;
  }

  /// Menentukan tampilan sebuah pilihan sebelum/sesudah menjawab.
  StatusPilihan _statusPilihan(int i) {
    if (!_sudahMenjawab) return StatusPilihan.normal;
    if (i == _soalSekarang.jawabanBenar) return StatusPilihan.benar;
    if (i == _dipilih) return StatusPilihan.salah;
    return StatusPilihan.redup;
  }

  StatusJawaban get _statusJawaban {
    if (_dipilih == waktuHabis) return StatusJawaban.waktuHabis;
    if (_dipilih == _soalSekarang.jawabanBenar) return StatusJawaban.benar;
    return StatusJawaban.salah;
  }

  @override
  Widget build(BuildContext context) {
    final soal = _soalSekarang;
    final progres = (_index + (_sudahMenjawab ? 1 : 0)) / _soal.length;

    // PopScope menahan tombol back supaya muncul konfirmasi dulu.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final keluar = await _konfirmasiKeluar();
        if (keluar && mounted) Navigator.pop(this.context);
      },
      // Ikon status bar (jam, baterai) dibuat putih karena latarnya gelap.
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          body: Container(
            decoration: const BoxDecoration(gradient: gradienUtama),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Column(
                  children: [
                    _BarAtas(
                      nomor: _index + 1,
                      total: _soal.length,
                      benar: _jumlahBenar,
                      beruntun: _beruntun,
                      // maybePop ikut lewat PopScope, jadi dialog tetap muncul.
                      onTutup: () => Navigator.maybePop(context),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progres,
                        minHeight: 6,
                        color: Colors.white,
                        backgroundColor: Colors.white24,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      // AnimatedSwitcher memberi animasi geser saat soal berganti.
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 350),
                        transitionBuilder: (child, animasi) => FadeTransition(
                          opacity: animasi,
                          child: SlideTransition(
                            position: Tween(
                              begin: const Offset(0.2, 0),
                              end: Offset.zero,
                            ).animate(animasi),
                            child: child,
                          ),
                        ),
                        child: _KontenSoal(
                          key: ValueKey(_index),
                          soal: soal,
                          sisaDetik: _sisaDetik,
                          totalDetik: widget.detikPerSoal,
                          statusPilihan: _statusPilihan,
                          onPilih: _pilihJawaban,
                        ),
                      ),
                    ),
                    // AnimatedSize membuat bar feedback muncul dengan halus.
                    AnimatedSize(
                      duration: const Duration(milliseconds: 250),
                      child: _sudahMenjawab
                          ? _BarFeedback(
                              status: _statusJawaban,
                              jawabanBenar:
                                  '${hurufPilihan[soal.jawabanBenar]}. ${soal.teksJawabanBenar}',
                              beruntun: _beruntun,
                              labelTombol: _soalTerakhir
                                  ? 'Lihat Hasil'
                                  : 'Lanjut',
                              onLanjut: _menyimpan ? null : _lanjut,
                            )
                          : const SizedBox(width: double.infinity),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum StatusPilihan { normal, benar, salah, redup }

enum StatusJawaban { benar, salah, waktuHabis }

/// Baris paling atas: tombol tutup, nomor soal, jumlah benar, dan streak.
class _BarAtas extends StatelessWidget {
  final int nomor;
  final int total;
  final int benar;
  final int beruntun;
  final VoidCallback onTutup;

  const _BarAtas({
    required this.nomor,
    required this.total,
    required this.benar,
    required this.beruntun,
    required this.onTutup,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          tooltip: 'Keluar',
          onPressed: onTutup,
          icon: const Icon(Icons.close, color: Colors.white),
        ),
        _Pil(teks: 'Soal $nomor/$total'),
        const Spacer(),
        if (beruntun >= 2) ...[
          _Pil(teks: '🔥 $beruntun beruntun'),
          const SizedBox(width: 8),
        ],
        _Pil(teks: '✓ $benar'),
      ],
    );
  }
}

/// Label kecil berbentuk pil di atas latar gelap.
class _Pil extends StatelessWidget {
  final String teks;

  const _Pil({required this.teks});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        teks,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// Isi satu soal: timer, kartu pertanyaan, dan 4 ubin jawaban.
class _KontenSoal extends StatelessWidget {
  final Soal soal;
  final int sisaDetik;
  final int? totalDetik;
  final StatusPilihan Function(int) statusPilihan;
  final void Function(int) onPilih;

  const _KontenSoal({
    super.key,
    required this.soal,
    required this.sisaDetik,
    required this.totalDetik,
    required this.statusPilihan,
    required this.onPilih,
  });

  Widget _ubin(int i) => _UbinPilihan(
    index: i,
    teks: soal.pilihan[i],
    status: statusPilihan(i),
    onTap: () => onPilih(i),
  );

  @override
  Widget build(BuildContext context) {
    final total = totalDetik;
    return Column(
      children: [
        if (total != null) ...[
          _CincinWaktu(sisa: sisaDetik, total: total),
          const SizedBox(height: 12),
        ],
        _KartuPertanyaan(soal: soal),
        const SizedBox(height: 16),
        // 4 ubin disusun 2 x 2 dan mengisi sisa layar.
        Expanded(
          child: Column(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Expanded(child: _ubin(0)),
                    const SizedBox(width: 12),
                    Expanded(child: _ubin(1)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Row(
                  children: [
                    Expanded(child: _ubin(2)),
                    const SizedBox(width: 12),
                    Expanded(child: _ubin(3)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Timer berbentuk cincin yang berkurang dengan halus setiap detik.
class _CincinWaktu extends StatelessWidget {
  final int sisa;
  final int total;

  const _CincinWaktu({required this.sisa, required this.total});

  @override
  Widget build(BuildContext context) {
    final hampirHabis = sisa <= 5;
    return SizedBox(
      width: 64,
      height: 64,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // TweenAnimationBuilder menganimasikan nilai lama ke nilai baru.
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 1, end: sisa / total),
            duration: const Duration(seconds: 1),
            builder: (context, nilai, _) => CircularProgressIndicator(
              value: nilai,
              strokeWidth: 6,
              color: hampirHabis ? const Color(0xFFFF6B6B) : Colors.white,
              backgroundColor: Colors.white24,
            ),
          ),
          Center(
            child: Text(
              '$sisa',
              style: TextStyle(
                color: hampirHabis ? const Color(0xFFFF6B6B) : Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu putih berisi kategori dan teks pertanyaan.
class _KartuPertanyaan extends StatelessWidget {
  final Soal soal;

  const _KartuPertanyaan({required this.soal});

  @override
  Widget build(BuildContext context) {
    final warna = warnaKategori(soal.kategori);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(ikonKategori(soal.kategori), size: 18, color: warna),
              const SizedBox(width: 6),
              Text(
                soal.kategori.toUpperCase(),
                style: TextStyle(
                  color: warna,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            soal.pertanyaan,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1F4B),
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

/// Satu ubin jawaban berwarna (A, B, C, atau D).
class _UbinPilihan extends StatelessWidget {
  final int index;
  final String teks;
  final StatusPilihan status;
  final VoidCallback onTap;

  const _UbinPilihan({
    required this.index,
    required this.teks,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final warna = warnaPilihan[index];
    final IconData? ikon = switch (status) {
      StatusPilihan.benar => Icons.check_circle,
      StatusPilihan.salah => Icons.cancel,
      _ => null,
    };

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 250),
      opacity: status == StatusPilihan.redup ? 0.35 : 1,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 250),
        scale: status == StatusPilihan.benar ? 1.04 : 1,
        child: Material(
          color: warna,
          elevation: status == StatusPilihan.normal ? 6 : 0,
          shadowColor: Colors.black54,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: status == StatusPilihan.benar
                ? const BorderSide(color: Colors.white, width: 4)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Stack(
                children: [
                  Align(
                    alignment: Alignment.topLeft,
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: Colors.white,
                      child: Text(
                        hurufPilihan[index],
                        style: TextStyle(
                          color: warna,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  if (ikon != null)
                    Align(
                      alignment: Alignment.topRight,
                      child: Icon(ikon, color: Colors.white, size: 30),
                    ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(
                        teks,
                        textAlign: TextAlign.center,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bar putih di bawah setelah menjawab: benar/salah/waktu habis + tombol lanjut.
class _BarFeedback extends StatelessWidget {
  final StatusJawaban status;
  final String jawabanBenar;
  final int beruntun;
  final String labelTombol;
  final VoidCallback? onLanjut;

  const _BarFeedback({
    required this.status,
    required this.jawabanBenar,
    required this.beruntun,
    required this.labelTombol,
    required this.onLanjut,
  });

  @override
  Widget build(BuildContext context) {
    final (Color warna, IconData ikon, String judul) = switch (status) {
      StatusJawaban.benar => (
        const Color(0xFF2F9E44),
        Icons.check_circle,
        'Benar!',
      ),
      StatusJawaban.salah => (
        const Color(0xFFE03131),
        Icons.cancel,
        'Kurang tepat',
      ),
      StatusJawaban.waktuHabis => (
        const Color(0xFFE8590C),
        Icons.timer_off,
        'Waktu habis!',
      ),
    };
    final keterangan = status == StatusJawaban.benar
        ? (beruntun >= 2 ? '🔥 $beruntun benar beruntun' : 'Mantap, lanjutkan!')
        : 'Jawaban: $jawabanBenar';

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(ikon, color: warna, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  judul,
                  style: TextStyle(
                    color: warna,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(keterangan, maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: onLanjut,
            style: FilledButton.styleFrom(
              backgroundColor: warnaUtama,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            ),
            child: Text(labelTombol),
          ),
        ],
      ),
    );
  }
}
