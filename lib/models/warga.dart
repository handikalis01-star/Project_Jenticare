class Warga {
  const Warga({
    required this.id,
    required this.nik,
    required this.nama,
    this.alamat = '',
    this.rt = '',
    this.noTelepon = '',
    this.fotoProfil,
    this.fotoKtp,
  });

  final String id;
  final String nik;
  final String nama;
  final String alamat;
  final String rt;
  final String noTelepon;

  /// Foto profil warga dalam bentuk data URI (base64).
  final String? fotoProfil;

  /// Foto KTP warga dalam bentuk data URI (base64).
  final String? fotoKtp;

  bool get adaFotoProfil => fotoProfil != null && fotoProfil!.isNotEmpty;
  bool get adaFotoKtp => fotoKtp != null && fotoKtp!.isNotEmpty;

  Map<String, dynamic> toMap() => {
    'id': id,
    'nik': nik,
    'nama': nama,
    'alamat': alamat,
    'rt': rt,
    'noTelepon': noTelepon,
    'fotoProfil': fotoProfil,
    'fotoKtp': fotoKtp,
  };

  factory Warga.fromMap(Map<String, dynamic> m) => Warga(
    id: m['id'] as String,
    nik: m['nik'] as String? ?? '',
    nama: m['nama'] as String? ?? '',
    alamat: m['alamat'] as String? ?? '',
    rt: m['rt'] as String? ?? '',
    noTelepon: m['noTelepon'] as String? ?? '',
    fotoProfil: m['fotoProfil'] as String?,
    fotoKtp: m['fotoKtp'] as String?,
  );
}
