import 'package:material_ui/material_ui.dart';

import '../data/soal_contoh.dart';
import '../models/soal.dart';
import '../services/storage_service.dart';
import '../utils/tema.dart';
import 'detail_soal_page.dart';
import 'form_soal_page.dart';
import 'pengaturan_kuis_page.dart';
import 'riwayat_page.dart';

/// Halaman utama: menampilkan semua soal dan menjadi pusat CRUD soal.
class DaftarSoalPage extends StatefulWidget {
  const DaftarSoalPage({super.key});

  @override
  State<DaftarSoalPage> createState() => _DaftarSoalPageState();
}

class _DaftarSoalPageState extends State<DaftarSoalPage> {
  List<Soal> _daftarSoal = [];
  bool _memuat = true;

  /// Teks pencarian dan kategori yang sedang dipilih untuk filter.
  final _cariController = TextEditingController();
  String _kataKunci = '';
  String _filterKategori = 'Semua';

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  @override
  void dispose() {
    _cariController.dispose();
    super.dispose();
  }

  Future<void> _muatData() async {
    final data = await StorageService.ambilSoal();
    setState(() {
      _daftarSoal = data;
      _memuat = false;
    });
  }

  /// Soal yang tampil setelah disaring dengan pencarian dan kategori.
  List<Soal> get _soalTampil {
    final kunci = _kataKunci.trim().toLowerCase();
    return _daftarSoal.where((soal) {
      final cocokKategori =
          _filterKategori == 'Semua' || soal.kategori == _filterKategori;
      final cocokKataKunci =
          kunci.isEmpty || soal.pertanyaan.toLowerCase().contains(kunci);
      return cocokKategori && cocokKataKunci;
    }).toList();
  }

  /// Menyimpan perubahan ke shared_preferences lalu memperbarui tampilan.
  Future<void> _simpanDanTampilkan(List<Soal> daftarBaru) async {
    await StorageService.simpanSoal(daftarBaru);
    setState(() => _daftarSoal = daftarBaru);
  }

  void _tampilkanPesan(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  // CREATE
  Future<void> _tambahSoal() async {
    final soalBaru = await Navigator.push<Soal>(
      context,
      MaterialPageRoute(builder: (_) => const FormSoalPage()),
    );
    if (soalBaru == null) return;
    await _simpanDanTampilkan([..._daftarSoal, soalBaru]);
    _tampilkanPesan('Soal berhasil ditambahkan');
  }

  // READ (detail) + UPDATE + DELETE
  Future<void> _bukaDetail(Soal soal) async {
    final hasil = await Navigator.push<HasilDetail>(
      context,
      MaterialPageRoute(builder: (_) => DetailSoalPage(soal: soal)),
    );
    if (hasil == null) return;

    switch (hasil.aksi) {
      case AksiDetail.ubah:
        final daftarBaru = _daftarSoal
            .map((s) => s.id == soal.id ? hasil.soal! : s)
            .toList();
        await _simpanDanTampilkan(daftarBaru);
        _tampilkanPesan('Soal berhasil diubah');
      case AksiDetail.hapus:
        final daftarBaru = _daftarSoal.where((s) => s.id != soal.id).toList();
        await _simpanDanTampilkan(daftarBaru);
        _tampilkanPesan('Soal berhasil dihapus');
    }
  }

  /// Menambahkan soal contoh yang belum ada di daftar.
  Future<void> _tambahSoalContoh() async {
    final idYangAda = _daftarSoal.map((s) => s.id).toSet();
    final baru = soalContoh().where((s) => !idYangAda.contains(s.id)).toList();
    if (baru.isEmpty) {
      _tampilkanPesan('Semua soal contoh sudah ada di daftar');
      return;
    }
    await _simpanDanTampilkan([..._daftarSoal, ...baru]);
    _tampilkanPesan('${baru.length} soal contoh ditambahkan');
  }

  void _mulaiKuis() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PengaturanKuisPage(semuaSoal: _daftarSoal),
      ),
    );
  }

  void _bukaRiwayat() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RiwayatPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kuis Pengetahuan Umum'),
        actions: [
          IconButton(
            tooltip: 'Riwayat skor',
            icon: const Icon(Icons.history),
            onPressed: _bukaRiwayat,
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'contoh') _tambahSoalContoh();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'contoh',
                child: ListTile(
                  leading: Icon(Icons.auto_awesome),
                  title: Text('Tambah soal contoh'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : _daftarSoal.isEmpty
          ? _PesanKosong(onTambahContoh: _tambahSoalContoh)
          : _buildDaftar(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tambahSoal,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Soal'),
      ),
    );
  }

  Widget _buildDaftar() {
    final soalTampil = _soalTampil;

    return Column(
      children: [
        _KartuMulai(jumlahSoal: _daftarSoal.length, onMulai: _mulaiKuis),
        // Kolom pencarian: daftar langsung tersaring saat mengetik.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: TextField(
            controller: _cariController,
            decoration: InputDecoration(
              hintText: 'Cari pertanyaan...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _kataKunci.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _cariController.clear();
                        setState(() => _kataKunci = '');
                      },
                    ),
              border: const OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (value) => setState(() => _kataKunci = value),
          ),
        ),
        // Filter kategori dengan ChoiceChip yang bisa digeser ke samping.
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            children: [
              for (final kategori in ['Semua', ...daftarKategori])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    avatar: Icon(
                      ikonKategori(kategori),
                      size: 18,
                      color: warnaKategori(kategori),
                    ),
                    showCheckmark: false,
                    label: Text(kategori),
                    selected: _filterKategori == kategori,
                    onSelected: (_) =>
                        setState(() => _filterKategori = kategori),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: soalTampil.isEmpty
              ? const Center(child: Text('Tidak ada soal yang cocok'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 88),
                  itemCount: soalTampil.length,
                  itemBuilder: (context, index) {
                    final soal = soalTampil[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: warnaKategori(soal.kategori)
                              .withValues(alpha: 0.15),
                          foregroundColor: warnaKategori(soal.kategori),
                          child: Icon(ikonKategori(soal.kategori)),
                        ),
                        title: Text(
                          soal.pertanyaan,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          '${soal.kategori} • Jawaban: ${soal.teksJawabanBenar}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _bukaDetail(soal),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// Kartu di atas daftar: jumlah soal dan tombol untuk mulai bermain.
class _KartuMulai extends StatelessWidget {
  final int jumlahSoal;
  final VoidCallback onMulai;

  const _KartuMulai({required this.jumlahSoal, required this.onMulai});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: gradienUtama,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Siap uji wawasanmu?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$jumlahSoal soal • ${daftarKategori.length} kategori',
                  style: const TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: onMulai,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: warnaUtama,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 14,
                    ),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text(
                    'MAIN SEKARANG',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.emoji_events, size: 72, color: Color(0xFFFCC419)),
        ],
      ),
    );
  }
}

/// Tampilan saat belum ada soal sama sekali.
class _PesanKosong extends StatelessWidget {
  final VoidCallback onTambahContoh;

  const _PesanKosong({required this.onTambahContoh});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.quiz_outlined,
              size: 72,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'Belum ada data soal',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            const Text(
              'Tekan tombol "Tambah Soal" untuk membuat soal pertama.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onTambahContoh,
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Pakai soal contoh'),
            ),
          ],
        ),
      ),
    );
  }
}
