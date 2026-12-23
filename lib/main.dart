import 'package:material_ui/material_ui.dart';

import 'pages/daftar_soal_page.dart';
import 'utils/tema.dart';

void main() {
  runApp(const KuisApp());
}

class KuisApp extends StatelessWidget {
  const KuisApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kuis Pengetahuan Umum',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: warnaUtama),
        useMaterial3: true,
      ),
      home: const DaftarSoalPage(),
    );
  }
}
