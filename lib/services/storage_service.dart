import '../models/pemeriksaan.dart';
import '../models/pengaturan.dart';
import 'api_client.dart';

export 'api_client.dart' show ApiException;

/// Penyimpanan data terpusat melalui backend SQLite.
///
/// Antarmuka sengaja dipertahankan sama seperti versi lokal agar halaman
/// tidak perlu berubah banyak: semua data pemeriksaan dan pengaturan kini
/// dibaca/ditulis lewat REST API.
class StorageService {
  StorageService._();

  /// Tidak ada database lokal lagi; disediakan agar alur startup tetap sama.
  static Future<void> init() async {}

  // ---------- Pemeriksaan ----------
  static Future<List<Pemeriksaan>> bacaSemuaPemeriksaan() async {
    final data = await ApiClient.get('/api/pemeriksaan');
    if (data is! List) return [];
    return data
        .whereType<Map>()
        .map((e) => Pemeriksaan.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  static Future<void> tambahPemeriksaan(Pemeriksaan p) async {
    await ApiClient.post('/api/pemeriksaan', p.toMap());
  }

  static Future<void> ubahPemeriksaan(Pemeriksaan p) async {
    await ApiClient.put(
      '/api/pemeriksaan/${Uri.encodeComponent(p.id)}',
      p.toMap(),
    );
  }

  static Future<void> hapusPemeriksaan(String id) async {
    await ApiClient.delete('/api/pemeriksaan/${Uri.encodeComponent(id)}');
  }

  // ---------- Pengaturan ----------
  static Future<Pengaturan> bacaPengaturan() async {
    final data = await ApiClient.get('/api/pengaturan');
    if (data is Map) {
      return Pengaturan.fromMap(Map<String, dynamic>.from(data));
    }
    return const Pengaturan(
      namaPetugas: '',
      wilayahTugas: '',
      temaGelap: false,
      teleponPetugas: '',
      fotoPetugas: null,
    );
  }

  static Future<void> simpanPengaturan(Pengaturan p) async {
    await ApiClient.put('/api/pengaturan', p.toMap());
  }

  static Future<void> simpanTemaGelap(bool nilai) async {
    final pengaturan = await bacaPengaturan();
    await simpanPengaturan(pengaturan.copyWith(temaGelap: nilai));
  }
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
