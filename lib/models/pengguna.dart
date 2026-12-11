class Pengguna {
  const Pengguna({
    required this.nama,
    required this.email,
    required this.peran,
  });

  final String nama;
  final String email;
  final String peran;

  bool get admin => peran == 'admin';

  factory Pengguna.fromMap(Map<String, dynamic> m) => Pengguna(
    nama: m['nama'] as String? ?? '',
    email: m['email'] as String? ?? '',
    peran: m['peran'] as String? ?? 'petugas',
  );
}
