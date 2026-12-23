/// Daftar kategori yang bisa dipilih untuk sebuah soal.
const List<String> daftarKategori = [
  'Umum',
  'Sains',
  'Sejarah',
  'Geografi',
  'Teknologi',
];

/// Label huruf untuk 4 pilihan jawaban.
const List<String> hurufPilihan = ['A', 'B', 'C', 'D'];

/// Model satu soal kuis pilihan ganda.
class Soal {
  final String id;
  final String pertanyaan;

  /// Selalu berisi 4 pilihan jawaban (A, B, C, D).
  final List<String> pilihan;

  /// Index jawaban yang benar di dalam [pilihan] (0 = A, 1 = B, dst).
  final int jawabanBenar;

  final String kategori;

  Soal({
    required this.id,
    required this.pertanyaan,
    required this.pilihan,
    required this.jawabanBenar,
    this.kategori = 'Umum',
  });

  /// Teks jawaban yang benar, misalnya "Jakarta".
  String get teksJawabanBenar => pilihan[jawabanBenar];

  /// Mengubah objek menjadi Map supaya bisa disimpan sebagai JSON.
  Map<String, dynamic> toJson() => {
    'id': id,
    'pertanyaan': pertanyaan,
    'pilihan': pilihan,
    'jawabanBenar': jawabanBenar,
    'kategori': kategori,
  };

  /// Membuat objek Soal dari Map hasil membaca JSON.
  factory Soal.fromJson(Map<String, dynamic> json) => Soal(
    id: json['id'] as String,
    pertanyaan: json['pertanyaan'] as String,
    pilihan: List<String>.from(json['pilihan'] as List),
    jawabanBenar: json['jawabanBenar'] as int,
    kategori: json['kategori'] as String? ?? 'Umum',
  );
}
