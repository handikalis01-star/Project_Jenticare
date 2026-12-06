import 'package:flutter/foundation.dart';

/// Menyimpan status tema secara global agar perubahan dari halaman
/// Pengaturan langsung diterapkan ke seluruh aplikasi.
class ThemeService extends ChangeNotifier {
  ThemeService._();

  static final ThemeService instance = ThemeService._();

  bool _gelap = false;

  bool get gelap => _gelap;

  /// Dipakai saat startup, tanpa memicu rebuild sebelum aplikasi tampil.
  void init(bool nilai) {
    _gelap = nilai;
  }

  void setGelap(bool nilai) {
    if (_gelap == nilai) return;
    _gelap = nilai;
    notifyListeners();
  }

  void toggle() => setGelap(!_gelap);
}
