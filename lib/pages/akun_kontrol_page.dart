import 'package:flutter/material.dart';

import '../models/pemeriksaan.dart';
import '../models/pengguna.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../widgets/app_shell.dart';
import '../widgets/ui_components.dart';
import 'form_page.dart';
import 'warga_form_page.dart';

class AkunKontrolPage extends StatefulWidget {
  const AkunKontrolPage({super.key});

  @override
  State<AkunKontrolPage> createState() => _AkunKontrolPageState();
}

class _AkunKontrolPageState extends State<AkunKontrolPage> {
  List<Pengguna> _petugas = [];
  int _jumlahWarga = 0;
  int _jumlahPemeriksaan = 0;
  bool _memuat = true;
  String? _pesanError;

  static final RegExp _polaEmail = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    try {
      final data = await StorageService.bacaSemuaPengguna(peran: 'petugas');
      final warga = await StorageService.bacaSemuaWarga();
      final pemeriksaan = await StorageService.bacaSemuaPemeriksaan();
      if (!mounted) return;
      setState(() {
        _petugas = data;
        _jumlahWarga = warga.length;
        _jumlahPemeriksaan = pemeriksaan.length;
        _pesanError = null;
        _memuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _petugas = [];
        _pesanError = e.toString();
        _memuat = false;
      });
    }
  }

  void _tampilkanPesan(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _tambahPetugas() async {
    final hasil = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => const _DialogTambahPetugas(),
    );
    if (hasil == null) return;
    final berhasil = await StorageService.tambahPengguna(
      nama: hasil['nama']!,
      email: hasil['email']!,
      sandi: hasil['sandi']!,
      peran: 'petugas',
    );
    if (!berhasil) {
      _tampilkanPesan('Username sudah digunakan');
      return;
    }
    _tampilkanPesan('Akun petugas berhasil ditambahkan');
    await _muat();
  }

  Future<void> _ubahSandi(Pengguna p) async {
    final sandi = await showDialog<String>(
      context: context,
      builder: (_) => _DialogUbahSandi(nama: p.nama),
    );
    if (sandi == null) return;
    final berhasil = await StorageService.ubahSandiPengguna(
      nama: p.nama,
      sandi: sandi,
    );
    if (!berhasil) {
      _tampilkanPesan('Gagal memperbarui password');
      return;
    }
    _tampilkanPesan('Password ${p.nama} berhasil diperbarui');
  }

  Future<void> _hapusPetugas(Pengguna p) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus akun petugas?'),
        content: Text(
          'Akun ${p.nama} akan dihapus dan tidak dapat masuk lagi ke aplikasi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (!mounted || ya != true) return;
    final berhasil = await StorageService.hapusPengguna(p.nama);
    if (!berhasil) {
      _tampilkanPesan('Gagal menghapus akun petugas');
      return;
    }
    _tampilkanPesan('Akun petugas ${p.nama} dihapus');
    await _muat();
  }

  Future<void> _tambahWarga() async {
    final hasil = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const WargaFormPage()),
    );
    if (hasil == null) return;
    try {
      await StorageService.tambahWarga(hasil);
      _tampilkanPesan('Data warga berhasil ditambahkan');
    } catch (e) {
      _tampilkanPesan('Gagal menyimpan data warga: $e');
    }
  }

  Future<void> _tambahPemeriksaan() async {
    final hasil = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (_) => const FormPage()),
    );
    if (hasil == null) return;
    try {
      await StorageService.tambahPemeriksaan(
        Pemeriksaan(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          tanggal: hasil['tanggal'] as DateTime,
          nik: hasil['nik'] as String? ?? '',
          namaKepalaKeluarga: hasil['namaKepalaKeluarga'] as String,
          alamat: hasil['alamat'] as String,
          rt: hasil['rt'] as String,
          jumlahPenampunganDiperiksa:
              hasil['jumlahPenampunganDiperiksa'] as int,
          jumlahPositifJentik: hasil['jumlahPositifJentik'] as int,
          jenisPenampunganPositif: hasil['jenisPenampunganPositif'] as String,
          tindakan: hasil['tindakan'] as String,
          catatan: hasil['catatan'] as String,
          fotoWadah: hasil['fotoWadah'] as String?,
          noTelepon: hasil['noTelepon'] as String? ?? '',
          latitude: (hasil['latitude'] as num?)?.toDouble(),
          longitude: (hasil['longitude'] as num?)?.toDouble(),
        ),
      );
      _tampilkanPesan('Data pemeriksaan berhasil ditambahkan');
    } catch (e) {
      _tampilkanPesan('Gagal menyimpan data pemeriksaan: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final admin = AuthService.instance.admin;
    return AppShell(
      section: AppSection.akunKontrol,
      title: 'Akun Kontrol',
      subtitle: 'Kelola akun petugas serta data warga dan pemeriksaan',
      body: !admin
          ? const _AksesDitolak()
          : _memuat
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_pesanError != null) ...[
                        _bannerError(),
                        const SizedBox(height: 16),
                      ],
                      _ringkasan(),
                      const SizedBox(height: 20),
                      _aksiCepat(),
                      const SizedBox(height: 20),
                      SectionHeader(
                        title: 'Akun Petugas',
                        subtitle: '${_petugas.length} akun petugas terdaftar',
                        trailing: FilledButton.icon(
                          onPressed: _tambahPetugas,
                          icon: const Icon(Icons.person_add_alt_1, size: 18),
                          label: const Text('Tambah Petugas'),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _daftarAkun(),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _bannerError() {
    final tema = Theme.of(context);
    final warna = tema.colorScheme.error;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: warna.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, size: 20, color: warna),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Gagal memuat akun petugas: $_pesanError',
              style: tema.textTheme.bodySmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _memuat = true;
                _pesanError = null;
              });
              _muat();
            },
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }

  Widget _ringkasan() {
    return LayoutBuilder(
      builder: (context, c) {
        final kolom = c.maxWidth >= 720 ? 3 : 1;
        final lebar = (c.maxWidth - (kolom - 1) * 16) / kolom;
        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(
              width: lebar,
              child: StatCard(
                label: 'Akun Petugas',
                value: _petugas.length.toString(),
                icon: Icons.badge_outlined,
                color: const Color(0xFF2563EB),
              ),
            ),
            SizedBox(
              width: lebar,
              child: StatCard(
                label: 'Data Warga',
                value: _jumlahWarga.toString(),
                icon: Icons.people_outline,
                color: const Color(0xFF15803D),
                caption: 'Kelola di menu Data Warga',
              ),
            ),
            SizedBox(
              width: lebar,
              child: StatCard(
                label: 'Pemeriksaan',
                value: _jumlahPemeriksaan.toString(),
                icon: Icons.fact_check_outlined,
                color: const Color(0xFFD97706),
                caption: 'Kelola di menu Dashboard',
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _aksiCepat() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Tambah Data',
            subtitle:
                'Admin dapat langsung menambahkan data warga atau pemeriksaan.',
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: _tambahWarga,
                icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
                label: const Text('Tambah Data Warga'),
              ),
              FilledButton.tonalIcon(
                onPressed: _tambahPemeriksaan,
                icon: const Icon(Icons.add_task_outlined, size: 18),
                label: const Text('Tambah Pemeriksaan'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _daftarAkun() {
    if (_petugas.isEmpty) {
      return AppCard(
        child: EmptyState(
          icon: Icons.person_off_outlined,
          title: 'Belum ada akun petugas',
          message:
              'Tambahkan akun petugas agar kader dapat masuk dan mencatat '
              'pemeriksaan jentik.',
          action: FilledButton.icon(
            onPressed: _tambahPetugas,
            icon: const Icon(Icons.person_add_alt_1, size: 18),
            label: const Text('Tambah Petugas'),
          ),
        ),
      );
    }
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (int i = 0; i < _petugas.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            _barisAkun(_petugas[i]),
          ],
        ],
      ),
    );
  }

  Widget _barisAkun(Pengguna p) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: tema.colorScheme.primaryContainer,
            child: Icon(
              Icons.badge_outlined,
              color: tema.colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.nama, style: tema.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  p.email.isEmpty ? 'Tanpa email' : p.email,
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: () => _ubahSandi(p),
            icon: const Icon(Icons.password_outlined, size: 17),
            label: const Text('Ubah Sandi'),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Hapus akun',
            icon: const Icon(
              Icons.delete_outline,
              size: 20,
              color: Color(0xFFDC2626),
            ),
            onPressed: () => _hapusPetugas(p),
          ),
        ],
      ),
    );
  }
}

class _AksesDitolak extends StatelessWidget {
  const _AksesDitolak();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: AppCard(
        child: EmptyState(
          icon: Icons.lock_outline,
          title: 'Akses khusus admin',
          message: 'Halaman akun kontrol hanya dapat dibuka oleh admin.',
        ),
      ),
    );
  }
}

class _DialogTambahPetugas extends StatefulWidget {
  const _DialogTambahPetugas();

  @override
  State<_DialogTambahPetugas> createState() => _DialogTambahPetugasState();
}

class _DialogTambahPetugasState extends State<_DialogTambahPetugas> {
  final _namaCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _sandiCtrl = TextEditingController();
  final _ulangiCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _namaCtrl.dispose();
    _emailCtrl.dispose();
    _sandiCtrl.dispose();
    _ulangiCtrl.dispose();
    super.dispose();
  }

  void _simpan() {
    final nama = _namaCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final sandi = _sandiCtrl.text;
    if (nama.isEmpty) {
      setState(() => _error = 'Username wajib diisi');
      return;
    }
    if (email.isNotEmpty && !_AkunKontrolPageState._polaEmail.hasMatch(email)) {
      setState(() => _error = 'Format email tidak valid');
      return;
    }
    if (sandi.length < AuthService.sandiMinimal) {
      setState(
        () => _error = 'Password minimal ${AuthService.sandiMinimal} karakter',
      );
      return;
    }
    if (sandi != _ulangiCtrl.text) {
      setState(() => _error = 'Konfirmasi password tidak sama');
      return;
    }
    Navigator.pop(context, {'nama': nama, 'email': email, 'sandi': sandi});
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Akun Petugas'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _namaCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email (opsional)',
                  prefixIcon: Icon(Icons.alternate_email),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _sandiCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  helperText: 'Minimal ${AuthService.sandiMinimal} karakter',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _ulangiCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Ulangi Password',
                  prefixIcon: Icon(Icons.lock_reset_outlined),
                ),
                onSubmitted: (_) => _simpan(),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _simpan, child: const Text('Tambah')),
      ],
    );
  }
}

class _DialogUbahSandi extends StatefulWidget {
  const _DialogUbahSandi({required this.nama});

  final String nama;

  @override
  State<_DialogUbahSandi> createState() => _DialogUbahSandiState();
}

class _DialogUbahSandiState extends State<_DialogUbahSandi> {
  final _sandiCtrl = TextEditingController();
  final _ulangiCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _sandiCtrl.dispose();
    _ulangiCtrl.dispose();
    super.dispose();
  }

  void _simpan() {
    final sandi = _sandiCtrl.text;
    if (sandi.length < AuthService.sandiMinimal) {
      setState(
        () => _error = 'Password minimal ${AuthService.sandiMinimal} karakter',
      );
      return;
    }
    if (sandi != _ulangiCtrl.text) {
      setState(() => _error = 'Konfirmasi password tidak sama');
      return;
    }
    Navigator.pop(context, sandi);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Ubah Sandi ${widget.nama}'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _sandiCtrl,
              autofocus: true,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Password Baru',
                prefixIcon: const Icon(Icons.lock_outline),
                helperText: 'Minimal ${AuthService.sandiMinimal} karakter',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ulangiCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Ulangi Password Baru',
                prefixIcon: Icon(Icons.lock_reset_outlined),
              ),
              onSubmitted: (_) => _simpan(),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _simpan, child: const Text('Simpan')),
      ],
    );
  }
}
