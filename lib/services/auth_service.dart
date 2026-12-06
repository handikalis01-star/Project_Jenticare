import 'package:flutter/foundation.dart';

import 'api_client.dart';

/// Peran pengguna di aplikasi.
enum PeranPengguna { admin, petugas }

/// Menyimpan sesi login. Validasi peran dilakukan oleh backend: admin dapat
/// melakukan CRUD penuh, sedangkan petugas hanya dapat menambah dan melihat.
class AuthService extends ChangeNotifier {
  AuthService._();

  static final AuthService instance = AuthService._();

  /// Sandi admin bawaan (dibuat otomatis oleh backend saat pertama kali).
  static const String sandiAdmin = 'admin123';

  /// Panjang minimal sandi saat mendaftar (sama dengan validasi backend).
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
      final hasil = await ApiClient.post('/api/login', {
        'peran': peran.name,
        'nama': namaBersih,
        'sandi': sandi,
      });
      if (hasil is! Map) {
        _pesanError = 'Respons server tidak valid';
        notifyListeners();
        return false;
      }
      final data = Map<String, dynamic>.from(hasil);
      final token = data['token'] as String?;
      if (token == null || token.isEmpty) {
        _pesanError = 'Respons server tidak valid';
        notifyListeners();
        return false;
      }
      ApiClient.token = token;
      _peran = PeranPengguna.values.firstWhere(
        (p) => p.name == data['peran'],
        orElse: () => peran,
      );
      _nama = (data['nama'] as String?) ?? namaBersih;
      _email = (data['email'] as String?) ?? '';
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _pesanError = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      _pesanError = 'Gagal masuk. Periksa koneksi ke server.';
      notifyListeners();
      return false;
    }
  }

  /// Mendaftarkan akun baru ke backend. Tidak otomatis masuk; pengguna
  /// diarahkan untuk login memakai akun yang baru dibuat.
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
      await ApiClient.post('/api/register', {
        'peran': peran.name,
        'nama': namaBersih,
        'email': emailBersih,
        'sandi': sandi,
      });
      return true;
    } on ApiException catch (e) {
      _pesanError = e.message;
      notifyListeners();
      return false;
    } catch (_) {
      _pesanError = 'Gagal mendaftar. Periksa koneksi ke server.';
      notifyListeners();
      return false;
    }
  }

  void keluar() {
    ApiClient.token = null;
    _peran = PeranPengguna.petugas;
    _nama = '';
    _email = '';
    _pesanError = null;
    notifyListeners();
  }
}
