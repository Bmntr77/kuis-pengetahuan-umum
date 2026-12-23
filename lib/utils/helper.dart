import 'package:material_ui/material_ui.dart';

const List<String> _namaBulan = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// Mengubah DateTime menjadi teks, misalnya "17 Des 2026, 09:05".
String formatTanggal(DateTime t) {
  String duaDigit(int n) => n.toString().padLeft(2, '0');
  return '${t.day} ${_namaBulan[t.month - 1]} ${t.year}, '
      '${duaDigit(t.hour)}:${duaDigit(t.minute)}';
}

/// Warna untuk sebuah skor (0 sampai 100).
Color warnaSkor(int skor) {
  if (skor >= 80) return Colors.green;
  if (skor >= 60) return Colors.blue;
  if (skor >= 40) return Colors.orange;
  return Colors.red;
}

/// Pesan penyemangat sesuai skor.
String pesanSkor(int skor) {
  if (skor >= 80) return 'Luar biasa!';
  if (skor >= 60) return 'Bagus, pertahankan!';
  if (skor >= 40) return 'Lumayan, terus belajar!';
  return 'Jangan menyerah, coba lagi!';
}
