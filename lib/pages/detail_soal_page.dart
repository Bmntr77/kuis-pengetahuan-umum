import 'package:material_ui/material_ui.dart';

import '../models/soal.dart';
import 'form_soal_page.dart';

/// Aksi yang dilakukan pengguna di halaman detail.
enum AksiDetail { ubah, hapus }

/// Data yang dikirim balik dari halaman detail ke halaman daftar.
class HasilDetail {
  final AksiDetail aksi;

  /// Soal hasil perubahan (hanya diisi jika [aksi] = ubah).
  final Soal? soal;

  HasilDetail(this.aksi, [this.soal]);
}

/// Halaman yang menampilkan isi lengkap satu soal beserta jawaban benarnya.
class DetailSoalPage extends StatelessWidget {
  final Soal soal;

  const DetailSoalPage({super.key, required this.soal});

  Future<void> _ubah(BuildContext context) async {
    final hasil = await Navigator.push<Soal>(
      context,
      MaterialPageRoute(builder: (_) => FormSoalPage(soal: soal)),
    );
    if (hasil != null && context.mounted) {
      Navigator.pop(context, HasilDetail(AksiDetail.ubah, hasil));
    }
  }

  Future<void> _hapus(BuildContext context) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus soal?'),
        content: const Text(
          'Soal yang dihapus tidak bisa dikembalikan. Yakin ingin menghapus?',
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
    if (yakin == true && context.mounted) {
      Navigator.pop(context, HasilDetail(AksiDetail.hapus));
    }
  }

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Soal'),
        actions: [
          IconButton(
            tooltip: 'Ubah',
            icon: const Icon(Icons.edit),
            onPressed: () => _ubah(context),
          ),
          IconButton(
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete),
            onPressed: () => _hapus(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Chip(
              avatar: const Icon(Icons.label, size: 18),
              label: Text(soal.kategori),
            ),
          ),
          const SizedBox(height: 8),
          Text(soal.pertanyaan, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          for (var i = 0; i < 4; i++)
            Card(
              color: i == soal.jawabanBenar ? Colors.green.shade50 : null,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(
                  color: i == soal.jawabanBenar
                      ? Colors.green
                      : warna.outlineVariant,
                ),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: i == soal.jawabanBenar
                      ? Colors.green
                      : warna.secondaryContainer,
                  foregroundColor: i == soal.jawabanBenar
                      ? Colors.white
                      : warna.onSecondaryContainer,
                  child: Text(hurufPilihan[i]),
                ),
                title: Text(soal.pilihan[i]),
                trailing: i == soal.jawabanBenar
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : null,
              ),
            ),
          const SizedBox(height: 8),
          Text(
            'Jawaban benar: ${hurufPilihan[soal.jawabanBenar]}. ${soal.teksJawabanBenar}',
            style: TextStyle(color: Colors.green.shade800),
          ),
        ],
      ),
    );
  }
}
