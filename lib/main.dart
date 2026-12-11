import 'package:flutter/material.dart';

import 'pages/akun_kontrol_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/login_page.dart';
import 'pages/pengaturan_page.dart';
import 'pages/rekap_page.dart';
import 'pages/warga_page.dart';

import 'services/storage_service.dart';
import 'services/theme_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.init();
  bool gelap = false;
  try {
    final pengaturan = await StorageService.bacaPengaturan();
    gelap = pengaturan.temaGelap;
  } catch (_) {
    // Penyimpanan lokal belum siap atau gagal dibuka; aplikasi tetap dapat dijalankan.
  }
  ThemeService.instance.init(gelap);
  runApp(JentikApp(gelapAwal: gelap));
}

class JentikApp extends StatefulWidget {
  const JentikApp({super.key, required this.gelapAwal});

  final bool gelapAwal;

  @override
  State<JentikApp> createState() => _JentikAppState();
}

class _JentikAppState extends State<JentikApp> {
  @override
  void initState() {
    super.initState();
    ThemeService.instance.init(widget.gelapAwal);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ThemeService.instance,
      builder: (context, _) {
        return MaterialApp(
          title: 'JentikCare Local',
          debugShowCheckedModeBanner: false,
          themeMode: ThemeService.instance.gelap
              ? ThemeMode.dark
              : ThemeMode.light,
          theme: AppTheme.terang,
          darkTheme: AppTheme.gelap,
          initialRoute: '/',
          routes: {
            '/': (context) => const LoginPage(),
            '/dashboard': (context) => const DashboardPage(),
            '/warga': (context) => const WargaPage(),
            '/pengaturan': (context) => const PengaturanPage(),
            '/rekap': (context) => const RekapPage(),
            '/akun-kontrol': (context) => const AkunKontrolPage(),
          },
        );
      },
    );
  }
}
