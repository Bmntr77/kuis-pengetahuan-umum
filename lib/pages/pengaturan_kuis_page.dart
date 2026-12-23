import 'package:material_ui/material_ui.dart';

import '../models/soal.dart';
import '../utils/tema.dart';
import 'kuis_page.dart';

/// Lama waktu menjawab tiap soal jika timer dinyalakan.
const int detikPerSoal = 15;

/// Halaman sebelum kuis dimulai: pilih kategori, jumlah soal, dan timer.
class PengaturanKuisPage extends StatefulWidget {
  final List<Soal> semuaSoal;

  const PengaturanKuisPage({super.key, required this.semuaSoal});

  @override
  State<PengaturanKuisPage> createState() => _PengaturanKuisPageState();
}

class _PengaturanKuisPageState extends State<PengaturanKuisPage> {
  String _kategori = 'Semua';

  /// null berarti semua soal di kategori itu dimainkan.
  int? _jumlahSoal;

  bool _pakaiTimer = true;

  List<Soal> _soalKategori(String kategori) => kategori == 'Semua'
      ? widget.semuaSoal
      : widget.semuaSoal.where((s) => s.kategori == kategori).toList();

  int get _tersedia => _soalKategori(_kategori).length;

  /// Pilihan jumlah soal yang masuk akal untuk kategori terpilih.
  List<int> get _opsiJumlah => [5, 10].where((n) => n < _tersedia).toList();

  int get _jumlahDimainkan => _jumlahSoal ?? _tersedia;

  void _pilihKategori(String kategori) {
    setState(() {
      _kategori = kategori;
      // Jika jumlah yang dipilih sebelumnya tidak cocok lagi, kembali ke "Semua".
      if (_jumlahSoal != null && !_opsiJumlah.contains(_jumlahSoal)) {
        _jumlahSoal = null;
      }
    });
  }

  void _mulai() {
    final dipilih = [..._soalKategori(_kategori)]..shuffle();
    final soalKuis = dipilih.take(_jumlahDimainkan).toList();

    // pushReplacement: setelah kuis selesai/keluar, kembali ke daftar soal,
    // bukan ke halaman pengaturan ini.
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => KuisPage(
          daftarSoal: soalKuis,
          kategori: _kategori,
          detikPerSoal: _pakaiTimer ? detikPerSoal : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan Kuis')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Kategori', style: teks.titleMedium),
          const SizedBox(height: 8),
          // Kategori ditampilkan sebagai kotak berwarna, 3 per baris.
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 0.95,
            children: [
              for (final kategori in ['Semua', ...daftarKategori])
                _KotakKategori(
                  nama: kategori,
                  jumlah: _soalKategori(kategori).length,
                  terpilih: _kategori == kategori,
                  // Kategori tanpa soal tidak bisa dipilih.
                  onTap: _soalKategori(kategori).isEmpty
                      ? null
                      : () => _pilihKategori(kategori),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Jumlah soal', style: teks.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final n in _opsiJumlah)
                ChoiceChip(
                  label: Text('$n soal'),
                  selected: _jumlahSoal == n,
                  onSelected: (_) => setState(() => _jumlahSoal = n),
                ),
              ChoiceChip(
                label: Text('Semua ($_tersedia)'),
                selected: _jumlahSoal == null,
                onSelected: (_) => setState(() => _jumlahSoal = null),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: SwitchListTile(
              secondary: const Icon(Icons.timer),
              title: const Text('Pakai timer'),
              subtitle: const Text('$detikPerSoal detik untuk tiap soal'),
              value: _pakaiTimer,
              onChanged: (value) => setState(() => _pakaiTimer = value),
            ),
          ),
          const SizedBox(height: 24),
          Card(
            color: Theme.of(context).colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Kamu akan menjawab $_jumlahDimainkan soal '
                '${_kategori == 'Semua' ? 'dari semua kategori' : 'kategori $_kategori'}'
                '${_pakaiTimer ? ', masing-masing $detikPerSoal detik' : ' tanpa batas waktu'}.',
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton.icon(
            onPressed: _tersedia == 0 ? null : _mulai,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            icon: const Icon(Icons.play_arrow),
            label: const Text('Mulai'),
          ),
        ),
      ),
    );
  }
}

/// Kotak pilihan kategori: berwarna penuh saat dipilih.
class _KotakKategori extends StatelessWidget {
  final String nama;
  final int jumlah;
  final bool terpilih;
  final VoidCallback? onTap;

  const _KotakKategori({
    required this.nama,
    required this.jumlah,
    required this.terpilih,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final warna = warnaKategori(nama);
    final warnaIsi = terpilih ? Colors.white : warna;

    return Opacity(
      opacity: onTap == null ? 0.4 : 1,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: terpilih ? warna : warna.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: warna, width: 2),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(ikonKategori(nama), color: warnaIsi, size: 32),
                const SizedBox(height: 6),
                Text(
                  nama,
                  style: TextStyle(
                    color: warnaIsi,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '$jumlah soal',
                  style: TextStyle(color: warnaIsi, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
