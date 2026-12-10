import '../models/pemeriksaan.dart';
import '../models/pengaturan.dart';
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
