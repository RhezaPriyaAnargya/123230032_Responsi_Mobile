import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/login_page.dart';
import 'screens/main_page.dart'; 

void main() async {
  // Pastikan binding Flutter sudah siap sebelum menjalankan kode async di main
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inisialisasi Hive
  await Hive.initFlutter();
  // Buka box untuk menyimpan data favorit
  // Karena kriteria tidak mewajibkan pakai Model (poin A.b.vi), kita bisa simpan data Map secara langsung
  await Hive.openBox('favoritesBox'); 

  // Cek status login
  SharedPreferences prefs = await SharedPreferences.getInstance();
  bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

  runApp(MyApp(isLoggedIn: isLoggedIn));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;

  const MyApp({Key? key, required this.isLoggedIn}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hydra Games',
      theme: ThemeData(
        brightness: Brightness.dark, // Menggunakan tema gelap seperti di contoh desain
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.black,
      ),
      debugShowCheckedModeBanner: false,
      // Jika sudah login, langsung ke MainPage, jika belum ke LoginPage
      home: isLoggedIn ? const MainPage() : const LoginPage(), 
    );
  }
}