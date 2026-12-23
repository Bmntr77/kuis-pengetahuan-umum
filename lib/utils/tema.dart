import 'package:material_ui/material_ui.dart';

/// Warna utama aplikasi (ungu tua kebiruan).
const Color warnaUtama = Color(0xFF3A2C8C);

/// Latar belakang bergradasi untuk halaman "game" (kuis dan hasil).
const LinearGradient gradienUtama = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF1A1F4B), Color(0xFF3A2C8C)],
);

/// Warna ubin jawaban A, B, C, D. Teks putih tetap terbaca di atasnya.
const List<Color> warnaPilihan = [
  Color(0xFFE03131), // A merah koral
  Color(0xFF7048E8), // B ungu
  Color(0xFFE8590C), // C oranye
  Color(0xFF0C8599), // D toska
];

/// Ikon untuk tiap kategori soal.
IconData ikonKategori(String kategori) => switch (kategori) {
  'Sains' => Icons.science,
  'Sejarah' => Icons.account_balance,
  'Geografi' => Icons.public,
  'Teknologi' => Icons.memory,
  'Semua' => Icons.apps,
  _ => Icons.lightbulb,
};

/// Warna untuk tiap kategori soal.
Color warnaKategori(String kategori) => switch (kategori) {
  'Sains' => const Color(0xFF099268),
  'Sejarah' => const Color(0xFFE8590C),
  'Geografi' => const Color(0xFF1971C2),
  'Teknologi' => const Color(0xFF7048E8),
  'Semua' => warnaUtama,
  _ => const Color(0xFFD6336C),
};
