import '../models/soal.dart';

/// Soal contoh yang otomatis dimuat saat aplikasi pertama kali dibuka,
/// supaya kuis bisa langsung dimainkan tanpa mengetik soal dulu.
List<Soal> soalContoh() => [
  // ---------- Umum ----------
  Soal(
    id: 'contoh-1',
    pertanyaan: 'Berapa jumlah hari dalam satu tahun kabisat?',
    pilihan: ['365', '366', '364', '367'],
    jawabanBenar: 1,
    kategori: 'Umum',
  ),
  Soal(
    id: 'contoh-2',
    pertanyaan: 'Apa judul lagu kebangsaan Indonesia?',
    pilihan: [
      'Indonesia Raya',
      'Halo-Halo Bandung',
      'Garuda Pancasila',
      'Tanah Airku',
    ],
    jawabanBenar: 0,
    kategori: 'Umum',
  ),
  Soal(
    id: 'contoh-3',
    pertanyaan: 'Hewan apa yang dijuluki "raja hutan"?',
    pilihan: ['Harimau', 'Gajah', 'Singa', 'Serigala'],
    jawabanBenar: 2,
    kategori: 'Umum',
  ),

  // ---------- Sains ----------
  Soal(
    id: 'contoh-4',
    pertanyaan: 'Planet terbesar di tata surya adalah?',
    pilihan: ['Mars', 'Bumi', 'Jupiter', 'Saturnus'],
    jawabanBenar: 2,
    kategori: 'Sains',
  ),
  Soal(
    id: 'contoh-5',
    pertanyaan: 'Apa rumus kimia air?',
    pilihan: ['CO2', 'H2O', 'O2', 'NaCl'],
    jawabanBenar: 1,
    kategori: 'Sains',
  ),
  Soal(
    id: 'contoh-6',
    pertanyaan: 'Gas apa yang kita butuhkan untuk bernapas?',
    pilihan: ['Oksigen', 'Karbon dioksida', 'Nitrogen', 'Hidrogen'],
    jawabanBenar: 0,
    kategori: 'Sains',
  ),

  // ---------- Sejarah ----------
  Soal(
    id: 'contoh-7',
    pertanyaan: 'Kapan proklamasi kemerdekaan Indonesia dibacakan?',
    pilihan: [
      '20 Mei 1908',
      '28 Oktober 1928',
      '1 Juni 1945',
      '17 Agustus 1945',
    ],
    jawabanBenar: 3,
    kategori: 'Sejarah',
  ),
  Soal(
    id: 'contoh-8',
    pertanyaan: 'Siapa presiden pertama Republik Indonesia?',
    pilihan: ['Soeharto', 'Soekarno', 'B.J. Habibie', 'Megawati'],
    jawabanBenar: 1,
    kategori: 'Sejarah',
  ),
  Soal(
    id: 'contoh-9',
    pertanyaan: 'Sumpah Pemuda diikrarkan pada tahun?',
    pilihan: ['1908', '1928', '1945', '1998'],
    jawabanBenar: 1,
    kategori: 'Sejarah',
  ),

  // ---------- Geografi ----------
  Soal(
    id: 'contoh-10',
    pertanyaan: 'Gunung tertinggi di Indonesia adalah?',
    pilihan: [
      'Gunung Semeru',
      'Puncak Jaya',
      'Gunung Rinjani',
      'Gunung Kerinci',
    ],
    jawabanBenar: 1,
    kategori: 'Geografi',
  ),
  Soal(
    id: 'contoh-11',
    pertanyaan: 'Danau Toba terletak di provinsi?',
    pilihan: ['Sumatera Barat', 'Aceh', 'Sumatera Utara', 'Riau'],
    jawabanBenar: 2,
    kategori: 'Geografi',
  ),
  Soal(
    id: 'contoh-12',
    pertanyaan: 'Benua terluas di dunia adalah?',
    pilihan: ['Afrika', 'Amerika', 'Eropa', 'Asia'],
    jawabanBenar: 3,
    kategori: 'Geografi',
  ),

  // ---------- Teknologi ----------
  Soal(
    id: 'contoh-13',
    pertanyaan: 'Apa kepanjangan dari CPU?',
    pilihan: [
      'Central Processing Unit',
      'Computer Personal Unit',
      'Central Program Utility',
      'Control Processing Unit',
    ],
    jawabanBenar: 0,
    kategori: 'Teknologi',
  ),
  Soal(
    id: 'contoh-14',
    pertanyaan: 'Bahasa pemrograman yang dipakai Flutter adalah?',
    pilihan: ['Java', 'Kotlin', 'Dart', 'Swift'],
    jawabanBenar: 2,
    kategori: 'Teknologi',
  ),
  Soal(
    id: 'contoh-15',
    pertanyaan: '1 byte sama dengan berapa bit?',
    pilihan: ['4', '8', '16', '32'],
    jawabanBenar: 1,
    kategori: 'Teknologi',
  ),
];
