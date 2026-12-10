import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../widgets/chatbot_assistant.dart';
import '../widgets/foto_image.dart';
import '../widgets/ui_components.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _sandiCtrl = TextEditingController();
  final _sandiKonfirmasiCtrl = TextEditingController();
  String? _fotoPetugas;
  PeranPengguna _peran = PeranPengguna.petugas;
  bool _modeDaftar = false;
  bool _memproses = false;

  static final RegExp _polaEmail = RegExp(
    r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$',
  );

  @override
  void initState() {
    super.initState();
    _muatFoto();
  }

  Future<void> _muatFoto() async {
    try {
      final p = await StorageService.bacaPengaturan();
      if (!mounted) return;
      setState(() => _fotoPetugas = p.fotoPetugas);
    } catch (_) {
      // Abaikan bila database lokal belum siap; form tetap dapat dipakai.
    }
  }

  void _tampilkanPesan(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }

  void _gantiMode(bool daftar) {
    setState(() {
      _modeDaftar = daftar;
      _sandiCtrl.clear();
      _sandiKonfirmasiCtrl.clear();
      if (!daftar) _emailCtrl.clear();
    });
  }

  Future<void> _kirim() async {
    if (_memproses) return;
    if (_modeDaftar) {
      await _daftar();
    } else {
      await _masuk();
    }
  }

  Future<void> _masuk() async {
    if (_memproses) return;
    final identitas = _usernameCtrl.text.trim();
    if (identitas.isEmpty) {
      _tampilkanPesan('Username atau email wajib diisi');
      return;
    }
    if (_sandiCtrl.text.isEmpty) {
      _tampilkanPesan('Password wajib diisi');
      return;
    }

    setState(() => _memproses = true);
    final berhasil = await AuthService.instance.masuk(
      peran: _peran,
      nama: identitas,
      sandi: _sandiCtrl.text,
    );
    if (!mounted) return;
    setState(() => _memproses = false);
    if (!berhasil) {
      _tampilkanPesan(AuthService.instance.pesanError ?? 'Gagal masuk');
      return;
    }

    if (_peran == PeranPengguna.petugas) {
      try {
        final lama = await StorageService.bacaPengaturan();
        if (lama.namaPetugas.trim().isEmpty) {
          await StorageService.simpanPengaturan(
            lama.copyWith(namaPetugas: AuthService.instance.nama),
          );
        }
      } catch (_) {
        // Profil gagal disimpan, tetapi sesi login tetap berlanjut.
      }
    }

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/dashboard');
  }

  Future<void> _daftar() async {
    if (_memproses) return;
    final username = _usernameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final sandi = _sandiCtrl.text;
    if (username.isEmpty) {
      _tampilkanPesan('Username wajib diisi');
      return;
    }
    if (email.isEmpty) {
      _tampilkanPesan('Email wajib diisi');
      return;
    }
    if (!_polaEmail.hasMatch(email)) {
      _tampilkanPesan('Format email tidak valid');
      return;
    }
    if (sandi.length < AuthService.sandiMinimal) {
      _tampilkanPesan('Password minimal ${AuthService.sandiMinimal} karakter');
      return;
    }
    if (sandi != _sandiKonfirmasiCtrl.text) {
      _tampilkanPesan('Konfirmasi password tidak sama');
      return;
    }

    setState(() => _memproses = true);
    final berhasil = await AuthService.instance.daftar(
      peran: _peran,
      nama: username,
      email: email,
      sandi: sandi,
    );
    if (!mounted) return;
    setState(() {
      _memproses = false;
      if (berhasil) {
        _modeDaftar = false;
        _usernameCtrl.text = username;
        _emailCtrl.clear();
        _sandiCtrl.clear();
        _sandiKonfirmasiCtrl.clear();
      }
    });
    if (!berhasil) {
      _tampilkanPesan(AuthService.instance.pesanError ?? 'Gagal mendaftar');
      return;
    }
    _tampilkanPesan('Akun berhasil dibuat. Silakan masuk.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: const ChatbotLauncher(),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final lebar = constraints.maxWidth >= 900;
          if (lebar) {
            return Row(
              children: [
                const Expanded(flex: 5, child: _PanelMerek()),
                Expanded(
                  flex: 4,
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(48),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 440),
                        child: _kartuForm(context),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }
          return SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: _kartuForm(context),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _kartuForm(BuildContext context) {
    final tema = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  gradient: gradasiMerek().gradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: _fotoPetugas == null
                    ? const Icon(
                        Icons.coronavirus_rounded,
                        color: Colors.white,
                        size: 30,
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: FotoImage(
                          _fotoPetugas!,
                          height: 54,
                          width: 54,
                          fit: BoxFit.cover,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              _modeDaftar ? 'Daftar Akun Baru' : 'JentikCare Local',
              style: tema.textTheme.headlineSmall?.copyWith(fontSize: 26),
            ),
            const SizedBox(height: 6),
            Text(
              _modeDaftar
                  ? 'Buat akun petugas atau admin terlebih dahulu.'
                  : 'Pendataan Pemeriksaan Jentik Nyamuk',
              style: tema.textTheme.bodyMedium?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            SegmentedButton<PeranPengguna>(
              segments: const [
                ButtonSegment(
                  value: PeranPengguna.petugas,
                  icon: Icon(Icons.badge_outlined),
                  label: Text('Petugas'),
                ),
                ButtonSegment(
                  value: PeranPengguna.admin,
                  icon: Icon(Icons.admin_panel_settings_outlined),
                  label: Text('Admin'),
                ),
              ],
              selected: {_peran},
              showSelectedIcon: false,
              onSelectionChanged: (v) => setState(() => _peran = v.first),
            ),
            const SizedBox(height: 10),
            Text(
              _peran == PeranPengguna.admin
                  ? 'Admin dapat menambah, mengubah, dan menghapus data.'
                  : 'Petugas dapat menambah dan melihat data pemeriksaan.',
              style: tema.textTheme.bodySmall?.copyWith(
                color: tema.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _usernameCtrl,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              decoration: InputDecoration(
                labelText: _modeDaftar ? 'Username' : 'Username atau Email',
                prefixIcon: const Icon(Icons.person_outline),
                helperText: _modeDaftar
                    ? 'Username dipakai untuk masuk ke aplikasi'
                    : 'Gunakan username atau email akun Anda',
              ),
            ),
            if (_modeDaftar) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.alternate_email),
                  helperText: 'Email aktif untuk akun Anda',
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextFormField(
              controller: _sandiCtrl,
              obscureText: true,
              textInputAction: _modeDaftar
                  ? TextInputAction.next
                  : TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onFieldSubmitted: _modeDaftar ? null : (_) => _masuk(),
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline),
                helperText: _modeDaftar
                    ? 'Minimal ${AuthService.sandiMinimal} karakter'
                    : (_peran == PeranPengguna.admin
                          ? 'Sandi admin bawaan: ${AuthService.sandiAdmin}'
                          : null),
              ),
            ),
            if (_modeDaftar) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _sandiKonfirmasiCtrl,
                obscureText: true,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _daftar(),
                decoration: const InputDecoration(
                  labelText: 'Ulangi Password',
                  prefixIcon: Icon(Icons.lock_reset_outlined),
                ),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _memproses ? null : _kirim,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: _memproses
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(_modeDaftar ? 'Daftar' : 'Masuk'),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  _modeDaftar ? 'Sudah punya akun?' : 'Belum punya akun?',
                  style: tema.textTheme.bodySmall?.copyWith(
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                ),
                TextButton(
                  onPressed: _memproses
                      ? null
                      : () => _gantiMode(!_modeDaftar),
                  child: Text(_modeDaftar ? 'Masuk di sini' : 'Daftar akun'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PanelMerek extends StatelessWidget {
  const _PanelMerek();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: gradasiMerek(),
      child: Stack(
        children: [
          Positioned(
            right: -80,
            top: -80,
            child: _lingkaran(220, Colors.white.withValues(alpha: 0.06)),
          ),
          Positioned(
            left: -60,
            bottom: -100,
            child: _lingkaran(260, Colors.white.withValues(alpha: 0.05)),
          ),
          LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.all(56),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight > 112
                      ? constraints.maxHeight - 112
                      : 0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                      child: const Icon(
                        Icons.coronavirus_rounded,
                        color: Colors.white,
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      'JentikCare Local',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Sistem pendataan pemeriksaan jentik nyamuk yang cepat, '
                      'rapi, dan tersimpan secara lokal.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 40),
                    const _Fitur(
                      icon: Icons.assignment_turned_in_outlined,
                      judul: 'Pencatatan Terstruktur',
                      deskripsi: 'Kelola data pemeriksaan per rumah dan RT.',
                    ),
                    const SizedBox(height: 20),
                    const _Fitur(
                      icon: Icons.insights_outlined,
                      judul: 'Rekap ABJ Otomatis',
                      deskripsi: 'Pantau angka bebas jentik secara real-time.',
                    ),
                    const SizedBox(height: 20),
                    const _Fitur(
                      icon: Icons.lock_outline,
                      judul: 'Data Lokal Aman',
                      deskripsi:
                          'Tersimpan di perangkat tanpa koneksi internet.',
                    ),
                    const SizedBox(height: 48),
                    Text(
                      '© ${DateTime.now().year} JentikCare Local',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _lingkaran(double ukuran, Color warna) {
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(color: warna, shape: BoxShape.circle),
    );
  }
}

class _Fitur extends StatelessWidget {
  const _Fitur({
    required this.icon,
    required this.judul,
    required this.deskripsi,
  });

  final IconData icon;
  final String judul;
  final String deskripsi;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                judul,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                deskripsi,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.75),
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
