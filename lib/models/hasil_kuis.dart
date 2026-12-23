/// Model hasil satu kali bermain kuis, disimpan sebagai riwayat skor.
class HasilKuis {
  final String id;

  /// Jumlah jawaban yang benar.
  final int jumlahBenar;

  /// Jumlah soal yang dimainkan.
  final int totalSoal;

  /// Kategori yang dimainkan, atau "Semua".
  final String kategori;

  final DateTime tanggal;

  HasilKuis({
    required this.id,
    required this.jumlahBenar,
    required this.totalSoal,
    required this.tanggal,
    this.kategori = 'Semua',
  });

  /// Skor dalam skala 0 sampai 100.
  int get skor => totalSoal == 0 ? 0 : (jumlahBenar * 100 / totalSoal).round();

  Map<String, dynamic> toJson() => {
    'id': id,
    'jumlahBenar': jumlahBenar,
    'totalSoal': totalSoal,
    'kategori': kategori,
    // DateTime disimpan sebagai teks ISO 8601, misalnya 2026-12-17T10:30:00.
    'tanggal': tanggal.toIso8601String(),
  };

  factory HasilKuis.fromJson(Map<String, dynamic> json) => HasilKuis(
    id: json['id'] as String,
    jumlahBenar: json['jumlahBenar'] as int,
    totalSoal: json['totalSoal'] as int,
    // Riwayat lama yang belum punya kategori dianggap "Semua".
    kategori: json['kategori'] as String? ?? 'Semua',
    tanggal: DateTime.parse(json['tanggal'] as String),
  );
}
