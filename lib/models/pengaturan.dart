class Pengaturan {
  const Pengaturan({
    required this.namaPetugas,
    required this.wilayahTugas,
    required this.temaGelap,
    this.teleponPetugas = '',
    this.fotoPetugas,
  });

  final String namaPetugas;
  final String wilayahTugas;
  final bool temaGelap;
  final String teleponPetugas;

  /// Foto profil petugas dalam bentuk data URI (base64).
  final String? fotoPetugas;

  Map<String, dynamic> toMap() => {
    'namaPetugas': namaPetugas,
    'wilayahTugas': wilayahTugas,
    'temaGelap': temaGelap,
    'teleponPetugas': teleponPetugas,
    'fotoPetugas': fotoPetugas,
  };

  factory Pengaturan.fromMap(Map<String, dynamic> m) => Pengaturan(
    namaPetugas: m['namaPetugas'] as String? ?? '',
    wilayahTugas: m['wilayahTugas'] as String? ?? '',
    temaGelap: m['temaGelap'] is bool
        ? m['temaGelap'] as bool
        : (m['temaGelap'] as int? ?? 0) != 0,
    teleponPetugas: m['teleponPetugas'] as String? ?? '',
    fotoPetugas: m['fotoPetugas'] as String?,
  );
}
