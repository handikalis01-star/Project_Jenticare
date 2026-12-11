class Pemeriksaan {
  const Pemeriksaan({
    required this.id,
    required this.tanggal,
    this.nik = '',
    required this.namaKepalaKeluarga,
    required this.alamat,
    required this.rt,
    required this.jumlahPenampunganDiperiksa,
    required this.jumlahPositifJentik,
    required this.jenisPenampunganPositif,
    required this.tindakan,
    required this.catatan,
    this.fotoWadah,
    this.noTelepon = '',
    this.latitude,
    this.longitude,
  });

  final String id;
  final DateTime tanggal;

  /// NIK warga yang diperiksa, diambil dari data warga.
  final String nik;
  final String namaKepalaKeluarga;
  final String alamat;
  final String rt;
  final int jumlahPenampunganDiperiksa;
  final int jumlahPositifJentik;
  final String jenisPenampunganPositif;
  final String tindakan;
  final String catatan;
  final String? fotoWadah;
  final String noTelepon;

  /// Titik GPS peserta/rumah yang diperiksa (opsional).
  final double? latitude;
  final double? longitude;

  bool get adaLokasi => latitude != null && longitude != null;

  bool get positif => jumlahPositifJentik > 0;

  int get rumahTanpaJentik => jumlahPenampunganDiperiksa - jumlahPositifJentik;

  Map<String, dynamic> toMap() => {
    'id': id,
    'tanggal': tanggal.toIso8601String(),
    'nik': nik,
    'namaKepalaKeluarga': namaKepalaKeluarga,
    'alamat': alamat,
    'rt': rt,
    'jumlahPenampunganDiperiksa': jumlahPenampunganDiperiksa,
    'jumlahPositifJentik': jumlahPositifJentik,
    'jenisPenampunganPositif': jenisPenampunganPositif,
    'tindakan': tindakan,
    'catatan': catatan,
    'fotoWadah': fotoWadah,
    'noTelepon': noTelepon,
    'latitude': latitude,
    'longitude': longitude,
  };

  factory Pemeriksaan.fromMap(Map<String, dynamic> m) => Pemeriksaan(
    id: m['id'] as String,
    tanggal: DateTime.parse(m['tanggal'] as String),
    nik: m['nik'] as String? ?? '',
    namaKepalaKeluarga: m['namaKepalaKeluarga'] as String,
    alamat: m['alamat'] as String,
    rt: m['rt'] as String,
    jumlahPenampunganDiperiksa: m['jumlahPenampunganDiperiksa'] as int,
    jumlahPositifJentik: m['jumlahPositifJentik'] as int,
    jenisPenampunganPositif: m['jenisPenampunganPositif'] as String,
    tindakan: m['tindakan'] as String,
    catatan: m['catatan'] as String,
    fotoWadah: m['fotoWadah'] as String?,
    noTelepon: m['noTelepon'] as String? ?? '',
    latitude: (m['latitude'] as num?)?.toDouble(),
    longitude: (m['longitude'] as num?)?.toDouble(),
  );
}

class RekapRT {
  const RekapRT({
    required this.rt,
    required this.totalDiperiksa,
    required this.totalPositif,
  });

  final String rt;
  final int totalDiperiksa;
  final int totalPositif;

  double get abj {
    if (totalDiperiksa == 0) return 0;
    return ((totalDiperiksa - totalPositif) / totalDiperiksa) * 100;
  }
}
