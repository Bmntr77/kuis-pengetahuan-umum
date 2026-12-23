# Kuis Pengetahuan Umum

Aplikasi kuis pilihan ganda berbasis Flutter. Pengguna bisa mengelola bank soal sendiri, memainkan kuis satu soal per layar, dan melihat riwayat skornya.

Proyek UAS mata kuliah Pemrograman Mobile (SI23P0704).

| | |
|---|---|
| Nama | I Gede Mantre Bimantara Giri |
| NIM | 2401010020 |
| Kelas | SI PAGI1 |

## Tampilan

| Daftar soal | Pengaturan kuis | Main kuis |
|---|---|---|
| ![Daftar soal](docs/screenshots/daftar-soal.png) | ![Pengaturan kuis](docs/screenshots/pengaturan.png) | ![Main kuis](docs/screenshots/main-kuis.png) |

| Jawaban benar | Hasil | Riwayat skor |
|---|---|---|
| ![Jawaban benar](docs/screenshots/jawaban-benar.png) | ![Hasil](docs/screenshots/hasil.png) | ![Riwayat skor](docs/screenshots/riwayat.png) |

## Fitur

**Fitur utama**

- Tambah, lihat, ubah, dan hapus soal (pertanyaan, 4 pilihan, jawaban benar).
- Validasi form: kolom wajib diisi dan pilihan jawaban tidak boleh sama.
- Dialog konfirmasi sebelum soal dihapus.
- Kuis tampil satu soal per layar, dan skor akhir muncul di halaman hasil.
- Riwayat skor dan soal tetap tersimpan setelah aplikasi ditutup.

**Fitur tambahan**

- Kategori soal, pencarian, dan filter.
- Pilihan jumlah soal dan timer 15 detik per soal.
- Urutan soal dan pilihan jawaban diacak setiap kali bermain.
- Hitungan jawaban benar beruntun.
- Review jawaban di halaman hasil.
- Statistik dan grafik skor dari 10 permainan terakhir.
- 15 soal contoh saat aplikasi pertama kali dibuka.

## Cara menjalankan

Butuh Flutter dengan Dart 3.14 ke atas, serta emulator atau HP Android.

```bash
flutter pub get
flutter run
```

Memeriksa kode dan menjalankan test:

```bash
flutter analyze
flutter test
```

## Struktur kode

```text
lib/
├── main.dart                      Titik awal aplikasi dan tema
├── models/
│   ├── soal.dart                  Model soal (toJson dan fromJson)
│   └── hasil_kuis.dart            Model hasil kuis dan rumus skor
├── services/
│   └── storage_service.dart       Baca dan simpan data ke shared_preferences
├── data/
│   └── soal_contoh.dart           15 soal bawaan
├── pages/
│   ├── daftar_soal_page.dart      Halaman utama
│   ├── form_soal_page.dart        Tambah dan ubah soal
│   ├── detail_soal_page.dart      Detail dan hapus soal
│   ├── pengaturan_kuis_page.dart  Pilih kategori, jumlah soal, dan timer
│   ├── kuis_page.dart             Main kuis
│   ├── hasil_page.dart            Skor akhir dan review
│   └── riwayat_page.dart          Riwayat dan grafik skor
└── utils/
    ├── helper.dart                Format tanggal, warna, dan pesan skor
    └── tema.dart                  Warna dan ikon
```

## Penyimpanan data

Data disimpan di perangkat memakai `shared_preferences` dalam bentuk teks JSON:

```text
List<Soal> → toJson() → jsonEncode() → shared_preferences
shared_preferences → jsonDecode() → fromJson() → List<Soal>
```
