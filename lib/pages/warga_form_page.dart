import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/warga.dart';
import '../services/foto_service.dart';
import '../widgets/chatbot_assistant.dart';
import '../widgets/foto_image.dart';
import '../widgets/ui_components.dart';

class WargaFormPage extends StatefulWidget {
  const WargaFormPage({super.key, this.awal});

  final Warga? awal;

  @override
  State<WargaFormPage> createState() => _WargaFormPageState();
}

class _WargaFormPageState extends State<WargaFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nikCtrl = TextEditingController();
  final _namaCtrl = TextEditingController();
  final _alamatCtrl = TextEditingController();
  final _rtCtrl = TextEditingController();
  final _teleponCtrl = TextEditingController();

  String? _fotoProfil;
  String? _fotoKtp;

  @override
  void initState() {
    super.initState();
    final a = widget.awal;
    if (a != null) {
      _nikCtrl.text = a.nik;
      _namaCtrl.text = a.nama;
      _alamatCtrl.text = a.alamat;
      _rtCtrl.text = a.rt;
      _teleponCtrl.text = a.noTelepon;
      _fotoProfil = a.fotoProfil;
      _fotoKtp = a.fotoKtp;
    }
  }

  @override
  void dispose() {
    _nikCtrl.dispose();
    _namaCtrl.dispose();
    _alamatCtrl.dispose();
    _rtCtrl.dispose();
    _teleponCtrl.dispose();
    super.dispose();
  }

  Future<void> _pilihFoto(ImageSource source, {required bool ktp}) async {
    try {
      final hasil = await FotoService.pilihFoto(source);
      if (hasil == null || !mounted) return;
      setState(() {
        if (ktp) {
          _fotoKtp = hasil;
        } else {
          _fotoProfil = hasil;
        }
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Gagal mengambil foto')));
    }
  }

  void _hapusFoto({required bool ktp}) {
    setState(() {
      if (ktp) {
        _fotoKtp = null;
      } else {
        _fotoProfil = null;
      }
    });
  }

  void _simpan() {
    if (!_formKey.currentState!.validate()) return;
    final id =
        widget.awal?.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    Navigator.pop(
      context,
      Warga(
        id: id,
        nik: _nikCtrl.text.trim(),
        nama: _namaCtrl.text.trim(),
        alamat: _alamatCtrl.text.trim(),
        rt: _rtCtrl.text.trim(),
        noTelepon: _teleponCtrl.text.trim(),
        fotoProfil: _fotoProfil,
        fotoKtp: _fotoKtp,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.awal != null;
    return Scaffold(
      floatingActionButton: const ChatbotLauncher(),
      appBar: AppBar(
        title: Text(isEdit ? 'Ubah Data Warga' : 'Tambah Data Warga'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _kartuIdentitas(context),
                  const SizedBox(height: 16),
                  _kartuAlamat(context),
                  const SizedBox(height: 16),
                  _kartuFoto(context),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerRight,
                    child: SizedBox(
                      width: 260,
                      child: FilledButton.icon(
                        onPressed: _simpan,
                        icon: const Icon(Icons.save_outlined, size: 18),
                        label: Text(
                          isEdit ? 'Simpan Perubahan' : 'Simpan Data Warga',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _kartuIdentitas(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Identitas Warga',
            subtitle: 'NIK sesuai KTP dan nama lengkap warga.',
          ),
          const SizedBox(height: 16),
          _grid([
            TextFormField(
              controller: _nikCtrl,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'NIK',
                prefixIcon: Icon(Icons.credit_card_outlined),
                helperText: '16 digit sesuai KTP',
              ),
              validator: (v) {
                final nik = (v ?? '').trim();
                if (nik.isEmpty) return 'NIK wajib diisi';
                if (!RegExp(r'^\d+$').hasMatch(nik)) {
                  return 'NIK hanya boleh berisi angka';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _namaCtrl,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
            ),
          ]),
        ],
      ),
    );
  }

  Widget _kartuAlamat(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Alamat & Kontak',
            subtitle: 'Informasi domisili warga yang dapat dihubungi.',
          ),
          const SizedBox(height: 16),
          _grid([
            TextFormField(
              controller: _alamatCtrl,
              decoration: const InputDecoration(
                labelText: 'Alamat',
                prefixIcon: Icon(Icons.home_outlined),
              ),
            ),
            TextFormField(
              controller: _rtCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'RT',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
            ),
            TextFormField(
              controller: _teleponCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Nomor Telepon (opsional)',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _kartuFoto(BuildContext context) {
    final tema = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Foto Profil & KTP',
            subtitle: 'Ambil langsung dari kamera atau unggah berkas foto dari perangkat.',
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, c) {
              final duaKolom = c.maxWidth >= 640;
              final profil = _blokFoto(
                tema: tema,
                judul: 'Foto Profil',
                foto: _fotoProfil,
                ikonKosong: Icons.person_outline,
                tombol: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.photo_library_outlined, size: 18),
                    label: const Text('Galeri'),
                    onPressed: () =>
                        _pilihFoto(ImageSource.gallery, ktp: false),
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.photo_camera_outlined, size: 18),
                    label: const Text('Kamera'),
                    onPressed: () => _pilihFoto(ImageSource.camera, ktp: false),
                  ),
                ],
                onHapus: () => _hapusFoto(ktp: false),
              );
              final ktp = _blokFoto(
                tema: tema,
                judul: 'Foto KTP',
                foto: _fotoKtp,
                ikonKosong: Icons.badge_outlined,
                tombol: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.upload_file_outlined, size: 18),
                    label: const Text('Upload File'),
                    onPressed: () => _pilihFoto(ImageSource.gallery, ktp: true),
                  ),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.photo_camera_outlined, size: 18),
                    label: const Text('Kamera'),
                    onPressed: () => _pilihFoto(ImageSource.camera, ktp: true),
                  ),
                ],
                onHapus: () => _hapusFoto(ktp: true),
              );
              if (!duaKolom) {
                return Column(
                  children: [profil, const SizedBox(height: 20), ktp],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: profil),
                  const SizedBox(width: 20),
                  Expanded(child: ktp),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _blokFoto({
    required ThemeData tema,
    required String judul,
    required String? foto,
    required IconData ikonKosong,
    required List<Widget> tombol,
    required VoidCallback onHapus,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(judul, style: tema.textTheme.labelLarge),
        const SizedBox(height: 10),
        if (foto != null)
          Stack(
            children: [
              FotoImage(
                foto,
                height: 200,
                width: double.infinity,
                borderRadius: BorderRadius.circular(12),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: Material(
                  color: Colors.black.withValues(alpha: 0.6),
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'Hapus foto',
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 20,
                    ),
                    onPressed: onHapus,
                  ),
                ),
              ),
            ],
          )
        else
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: tema.colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.35,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: tema.dividerTheme.color ?? tema.dividerColor,
              ),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    ikonKosong,
                    size: 34,
                    color: tema.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Belum ada foto',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
        Wrap(spacing: 10, runSpacing: 8, children: tombol),
      ],
    );
  }

  Widget _grid(List<Widget> fields) {
    return LayoutBuilder(
      builder: (context, c) {
        final duaKolom = c.maxWidth >= 640;
        if (!duaKolom) {
          return Column(
            children: [
              for (int i = 0; i < fields.length; i++) ...[
                if (i > 0) const SizedBox(height: 14),
                fields[i],
              ],
            ],
          );
        }
        final baris = <Widget>[];
        for (int i = 0; i < fields.length; i += 2) {
          baris.add(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: fields[i]),
                const SizedBox(width: 16),
                Expanded(
                  child: i + 1 < fields.length
                      ? fields[i + 1]
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          );
          if (i + 2 < fields.length) baris.add(const SizedBox(height: 14));
        }
        return Column(children: baris);
      },
    );
  }
}
