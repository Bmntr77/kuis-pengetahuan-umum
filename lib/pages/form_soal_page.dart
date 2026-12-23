import 'package:material_ui/material_ui.dart';

import '../models/soal.dart';

/// Halaman form untuk menambah soal baru atau mengubah soal yang sudah ada.
///
/// Jika [soal] diisi, form berjalan dalam mode "ubah" dan field langsung terisi.
/// Saat disimpan, halaman ini mengirim objek Soal kembali lewat Navigator.pop.
class FormSoalPage extends StatefulWidget {
  final Soal? soal;

  const FormSoalPage({super.key, this.soal});

  @override
  State<FormSoalPage> createState() => _FormSoalPageState();
}

class _FormSoalPageState extends State<FormSoalPage> {
  final _formKey = GlobalKey<FormState>();
  final _pertanyaanController = TextEditingController();
  final List<TextEditingController> _pilihanControllers = List.generate(
    4,
    (_) => TextEditingController(),
  );
  int? _jawabanBenar;
  String _kategori = daftarKategori.first;

  /// Awalnya error baru muncul saat tombol Simpan ditekan. Setelah itu,
  /// field divalidasi ulang setiap kali diketik supaya pesan error langsung
  /// hilang begitu isinya sudah benar.
  AutovalidateMode _modeValidasi = AutovalidateMode.disabled;

  bool get _modeUbah => widget.soal != null;

  @override
  void initState() {
    super.initState();
    final soal = widget.soal;
    if (soal != null) {
      _pertanyaanController.text = soal.pertanyaan;
      for (var i = 0; i < 4; i++) {
        _pilihanControllers[i].text = soal.pilihan[i];
      }
      _jawabanBenar = soal.jawabanBenar;
      _kategori = soal.kategori;
    }
  }

  @override
  void dispose() {
    _pertanyaanController.dispose();
    for (final c in _pilihanControllers) {
      c.dispose();
    }
    super.dispose();
  }

  /// Validator untuk pilihan jawaban: wajib diisi dan tidak boleh sama
  /// dengan pilihan lain.
  String? _validasiPilihan(int index, String? value) {
    final teks = value?.trim() ?? '';
    if (teks.isEmpty) return 'Pilihan ${hurufPilihan[index]} wajib diisi';
    for (var i = 0; i < 4; i++) {
      if (i != index &&
          _pilihanControllers[i].text.trim().toLowerCase() ==
              teks.toLowerCase()) {
        return 'Pilihan ${hurufPilihan[index]} sama dengan pilihan ${hurufPilihan[i]}';
      }
    }
    return null;
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) {
      setState(() => _modeValidasi = AutovalidateMode.onUserInteraction);
      return;
    }

    final soal = Soal(
      // Soal baru diberi id dari waktu sekarang supaya unik.
      id: widget.soal?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      pertanyaan: _pertanyaanController.text.trim(),
      pilihan: _pilihanControllers.map((c) => c.text.trim()).toList(),
      jawabanBenar: _jawabanBenar!,
      kategori: _kategori,
    );
    Navigator.pop(context, soal);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_modeUbah ? 'Ubah Soal' : 'Tambah Soal')),
      body: Form(
        key: _formKey,
        autovalidateMode: _modeValidasi,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _pertanyaanController,
              decoration: const InputDecoration(
                labelText: 'Pertanyaan',
                border: OutlineInputBorder(),
              ),
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              validator: (value) {
                final teks = value?.trim() ?? '';
                if (teks.isEmpty) return 'Pertanyaan wajib diisi';
                if (teks.length < 5) return 'Pertanyaan minimal 5 karakter';
                return null;
              },
            ),
            const SizedBox(height: 16),
            for (var i = 0; i < 4; i++) ...[
              TextFormField(
                controller: _pilihanControllers[i],
                decoration: InputDecoration(
                  labelText: 'Pilihan ${hurufPilihan[i]}',
                  border: const OutlineInputBorder(),
                  prefixIcon: CircleAvatar(
                    radius: 14,
                    child: Text(hurufPilihan[i]),
                  ),
                  prefixIconConstraints: const BoxConstraints(minWidth: 48),
                ),
                textCapitalization: TextCapitalization.sentences,
                validator: (value) => _validasiPilihan(i, value),
                // Rebuild supaya teks di dropdown "Jawaban benar" ikut berubah.
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 4),
            DropdownButtonFormField<int>(
              initialValue: _jawabanBenar,
              decoration: const InputDecoration(
                labelText: 'Jawaban benar',
                border: OutlineInputBorder(),
              ),
              items: [
                for (var i = 0; i < 4; i++)
                  DropdownMenuItem(
                    value: i,
                    child: Text(
                      _pilihanControllers[i].text.trim().isEmpty
                          ? 'Pilihan ${hurufPilihan[i]}'
                          : '${hurufPilihan[i]}. ${_pilihanControllers[i].text.trim()}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (value) => setState(() => _jawabanBenar = value),
              validator: (value) =>
                  value == null ? 'Pilih jawaban yang benar' : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _kategori,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final k in daftarKategori)
                  DropdownMenuItem(value: k, child: Text(k)),
              ],
              onChanged: (value) => setState(() => _kategori = value!),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _simpan,
              icon: const Icon(Icons.save),
              label: Text(_modeUbah ? 'Simpan Perubahan' : 'Simpan Soal'),
            ),
          ],
        ),
      ),
    );
  }
}
