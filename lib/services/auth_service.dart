import 'package:flutter/foundation.dart';

import 'local_storage_service.dart';

/// Peran pengguna di aplikasi.
enum PeranPengguna { admin, petugas }

/// Menyimpan sesi login untuk versi offline berbasis SQLite lokal.
class AuthService extends ChangeNotifier {
  AuthService._();

  static final AuthService instance = AuthService._();

  static const String sandiAdmin = 'admin123';
  static const int sandiMinimal = 6;

  PeranPengguna _peran = PeranPengguna.petugas;
  String _nama = '';
  String _email = '';
  String? _pesanError;

  PeranPengguna get peran => _peran;
  String get nama => _nama;
  String get email => _email;
  String? get pesanError => _pesanError;
  bool get admin => _peran == PeranPengguna.admin;
  bool get sudahMasuk => _nama.isNotEmpty;

  Future<bool> masuk({
    required PeranPengguna peran,
    required String nama,
    String sandi = '',
  }) async {
    _pesanError = null;
    final namaBersih = nama.trim();
    if (namaBersih.isEmpty) {
      _pesanError = 'Username wajib diisi';
      notifyListeners();
      return false;
    }
    if (sandi.isEmpty) {
      _pesanError = 'Password wajib diisi';
      notifyListeners();
      return false;
    }

    try {
      final data = await LocalStorageService.loginPengguna(
        nama: namaBersih,
        sandi: sandi,
      );
      if (data == null) {
        _pesanError = 'Username atau password salah';
        notifyListeners();
        return false;
      }

      final peranTersimpan = data['peran'] == 'admin'
          ? PeranPengguna.admin
          : PeranPengguna.petugas;
      if (peran != peranTersimpan) {
        _pesanError = 'Akun tidak sesuai dengan peran yang dipilih';
        notifyListeners();
        return false;
      }

      _peran = peranTersimpan;
      _nama = data['nama'] as String? ?? namaBersih;
      _email = data['email'] as String? ?? '';
      notifyListeners();
      return true;
    } catch (_) {
      _pesanError = 'Gagal membuka data akun lokal';
      notifyListeners();
      return false;
    }
  }

  Future<bool> daftar({
    required PeranPengguna peran,
    required String nama,
    required String email,
    required String sandi,
  }) async {
    _pesanError = null;
    final namaBersih = nama.trim();
    final emailBersih = email.trim();
    if (namaBersih.isEmpty) {
      _pesanError = 'Username wajib diisi';
      notifyListeners();
      return false;
    }
    if (emailBersih.isEmpty) {
      _pesanError = 'Email wajib diisi';
      notifyListeners();
      return false;
    }
    if (sandi.length < sandiMinimal) {
      _pesanError = 'Password minimal $sandiMinimal karakter';
      notifyListeners();
      return false;
    }

    try {
      final berhasil = await LocalStorageService.daftarPengguna(
        nama: namaBersih,
        email: emailBersih,
        sandi: sandi,
        peran: peran.name,
      );
      if (!berhasil) {
        _pesanError = 'Username sudah digunakan';
        notifyListeners();
      }
      return berhasil;
    } catch (_) {
      _pesanError = 'Gagal menyimpan akun lokal';
      notifyListeners();
      return false;
    }
  }

  void keluar() {
    _peran = PeranPengguna.petugas;
    _nama = '';
    _email = '';
    _pesanError = null;
    notifyListeners();
  }
}
