import 'package:material_ui/material_ui.dart';

import '../models/hasil_kuis.dart';
import '../services/storage_service.dart';
import '../utils/helper.dart';
import '../utils/tema.dart';

/// Halaman riwayat: semua skor yang pernah didapat, terbaru di atas.
class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  List<HasilKuis> _riwayat = [];
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    final data = await StorageService.ambilRiwayat();
    // Urutkan dari tanggal terbaru.
    data.sort((a, b) => b.tanggal.compareTo(a.tanggal));
    setState(() {
      _riwayat = data;
      _memuat = false;
    });
  }

  int get _skorTertinggi =>
      _riwayat.map((h) => h.skor).reduce((a, b) => a > b ? a : b);

  double get _rataRata =>
      _riwayat.map((h) => h.skor).reduce((a, b) => a + b) / _riwayat.length;

  Future<void> _hapusSemua() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus semua riwayat?'),
        content: const Text(
          'Seluruh riwayat skor akan dihapus dan tidak bisa dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true) return;
    await StorageService.simpanRiwayat([]);
    setState(() => _riwayat = []);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Skor'),
        actions: [
          if (_riwayat.isNotEmpty)
            IconButton(
              tooltip: 'Hapus semua riwayat',
              icon: const Icon(Icons.delete_sweep),
              onPressed: _hapusSemua,
            ),
        ],
      ),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : _riwayat.isEmpty
          ? const _PesanKosong()
          : Column(
              children: [
                _KartuStatistik(
                  jumlahMain: _riwayat.length,
                  skorTertinggi: _skorTertinggi,
                  rataRata: _rataRata,
                ),
                // _riwayat urut terbaru dulu; grafik butuh urutan lama -> baru.
                _GrafikSkor(
                  riwayat: _riwayat.take(10).toList().reversed.toList(),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    itemCount: _riwayat.length,
                    itemBuilder: (context, index) {
                      final hasil = _riwayat[index];
                      final warna = warnaSkor(hasil.skor);
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: warna.withValues(alpha: 0.15),
                            foregroundColor: warna,
                            child: Text(
                              '${hasil.skor}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            'Benar ${hasil.jumlahBenar} dari ${hasil.totalSoal} soal',
                          ),
                          subtitle: Text(
                            '${hasil.kategori} • ${formatTanggal(hasil.tanggal)}',
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class _KartuStatistik extends StatelessWidget {
  final int jumlahMain;
  final int skorTertinggi;
  final double rataRata;

  const _KartuStatistik({
    required this.jumlahMain,
    required this.skorTertinggi,
    required this.rataRata,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: gradienUtama,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Row(
          children: [
            _Statistik(label: 'Kali main', nilai: '$jumlahMain'),
            _Statistik(label: 'Skor tertinggi', nilai: '$skorTertinggi'),
            _Statistik(label: 'Rata-rata', nilai: rataRata.toStringAsFixed(1)),
          ],
        ),
      ),
    );
  }
}

/// Grafik batang sederhana untuk skor 10 permainan terakhir.
/// Dibuat dari Container biasa, tanpa package tambahan.
class _GrafikSkor extends StatelessWidget {
  /// Urutan dari permainan paling lama ke paling baru.
  final List<HasilKuis> riwayat;

  const _GrafikSkor({required this.riwayat});

  static const double _tinggiMaks = 100;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Skor ${riwayat.length} permainan terakhir',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: _tinggiMaks + 20,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final hasil in riwayat)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              '${hasil.skor}',
                              style: const TextStyle(fontSize: 11),
                            ),
                            const SizedBox(height: 2),
                            Container(
                              // Tinggi batang sebanding dengan skor (0-100).
                              // Minimal 4 supaya skor 0 tetap terlihat.
                              height: (hasil.skor / 100 * _tinggiMaks).clamp(
                                4,
                                _tinggiMaks,
                              ),
                              decoration: BoxDecoration(
                                color: warnaSkor(hasil.skor),
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(4),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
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

class _Statistik extends StatelessWidget {
  final String label;
  final String nilai;

  const _Statistik({required this.label, required this.nilai});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            nilai,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          Text(label, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}

class _PesanKosong extends StatelessWidget {
  const _PesanKosong();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.history,
            size: 72,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            'Belum ada riwayat skor',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          const Text('Mainkan kuis untuk mencatat skor pertamamu.'),
        ],
      ),
    );
  }
}
