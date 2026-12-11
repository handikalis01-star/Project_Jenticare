import '../models/pemeriksaan.dart';
import '../models/pengaturan.dart';
import '../models/pengguna.dart';
import '../models/warga.dart';
import 'local_storage_service.dart';

/// Penyimpanan data lokal untuk versi Android offline.
/// Semua halaman tetap memakai antarmuka yang sama, tetapi data disimpan
/// langsung pada SQLite perangkat sehingga tidak membutuhkan server atau internet.
class StorageService {
  StorageService._();

  static Future<void> init() => LocalStorageService.init();

  // ---------- Pemeriksaan ----------
  static Future<List<Pemeriksaan>> bacaSemuaPemeriksaan() =>
      LocalStorageService.bacaSemuaPemeriksaan();

  static Future<void> tambahPemeriksaan(Pemeriksaan p) =>
      LocalStorageService.tambahPemeriksaan(p);

  static Future<void> ubahPemeriksaan(Pemeriksaan p) =>
      LocalStorageService.ubahPemeriksaan(p);

  static Future<void> hapusPemeriksaan(String id) =>
      LocalStorageService.hapusPemeriksaan(id);

  // ---------- Warga ----------
  static Future<List<Warga>> bacaSemuaWarga() =>
      LocalStorageService.bacaSemuaWarga();

  static Future<void> tambahWarga(Warga w) =>
      LocalStorageService.tambahWarga(w);

  static Future<void> ubahWarga(Warga w) => LocalStorageService.ubahWarga(w);

  static Future<void> hapusWarga(String id) =>
      LocalStorageService.hapusWarga(id);

  // ---------- Pengguna ----------
  static Future<List<Pengguna>> bacaSemuaPengguna({String? peran}) =>
      LocalStorageService.bacaSemuaPengguna(peran: peran);

  static Future<bool> tambahPengguna({
    required String nama,
    required String email,
    required String sandi,
    required String peran,
  }) => LocalStorageService.daftarPengguna(
    nama: nama,
    email: email,
    sandi: sandi,
    peran: peran,
  );

  static Future<bool> hapusPengguna(String nama) =>
      LocalStorageService.hapusPengguna(nama);

  static Future<bool> ubahSandiPengguna({
    required String nama,
    required String sandi,
  }) => LocalStorageService.ubahSandiPengguna(nama: nama, sandi: sandi);

  // ---------- Pengaturan ----------
  static Future<Pengaturan> bacaPengaturan() =>
      LocalStorageService.bacaPengaturan();

  static Future<void> simpanPengaturan(Pengaturan p) =>
      LocalStorageService.simpanPengaturan(p);

  static Future<void> simpanTemaGelap(bool nilai) =>
      LocalStorageService.simpanTemaGelap(nilai);
}

extension PengaturanCopy on Pengaturan {
  Pengaturan copyWith({
    String? namaPetugas,
    String? wilayahTugas,
    bool? temaGelap,
    String? teleponPetugas,
    String? fotoPetugas,
    bool hapusFoto = false,
  }) {
    return Pengaturan(
      namaPetugas: namaPetugas ?? this.namaPetugas,
      wilayahTugas: wilayahTugas ?? this.wilayahTugas,
      temaGelap: temaGelap ?? this.temaGelap,
      teleponPetugas: teleponPetugas ?? this.teleponPetugas,
      fotoPetugas: hapusFoto ? null : (fotoPetugas ?? this.fotoPetugas),
    );
  }
}
