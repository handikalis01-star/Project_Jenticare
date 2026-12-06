import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import '../models/pemeriksaan.dart';
import '../services/foto_service.dart';
import '../services/lokasi_service.dart';
import '../widgets/chatbot_assistant.dart';
import '../widgets/foto_image.dart';
import '../widgets/ui_components.dart';

class FormPage extends StatefulWidget {
  const FormPage({super.key, this.awal});

  final Pemeriksaan? awal;

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _alamatCtrl = TextEditingController();
  final _rtCtrl = TextEditingController();
  final _jmlDiperiksaCtrl = TextEditingController();
  final _jmlPositifCtrl = TextEditingController();
  final _teleponCtrl = TextEditingController();
  final _catatanCtrl = TextEditingController();

  DateTime? _tanggal;
  String _jenisPenampungan = 'Bak';
  String _tindakan = 'Buang';

  String? _fotoWadahBaru;
  String? _fotoWadahPathLama;
  bool _menghapusFoto = false;

  double? _latitude;
  double? _longitude;
  bool _mengambilLokasi = false;

  static const List<String> _jenisList = [
    'Bak',
    'Drum',
    'Tempat Bunga',
    'Vas',
    'Wadah Makan Hewan',
    'Lainnya',
  ];

  static const List<String> _tindakanList = [
    'Buang',
    'Tutup',
    'Abadi',
    'Bersihkan',
    'Lainnya',
  ];

  @override
  void initState() {
    super.initState();
    final a = widget.awal;
    if (a != null) {
      _tanggal = a.tanggal;
      _namaCtrl.text = a.namaKepalaKeluarga;
      _alamatCtrl.text = a.alamat;
      _rtCtrl.text = a.rt;
      _jmlDiperiksaCtrl.text = a.jumlahPenampunganDiperiksa.toString();
      _jmlPositifCtrl.text = a.jumlahPositifJentik.toString();
      _jenisPenampungan = _jenisList.contains(a.jenisPenampunganPositif)
          ? a.jenisPenampunganPositif
          : _jenisList.first;
      _tindakan = _tindakanList.contains(a.tindakan)
          ? a.tindakan
          : _tindakanList.first;
      _teleponCtrl.text = a.noTelepon;
      _catatanCtrl.text = a.catatan;
      _fotoWadahPathLama = a.fotoWadah;
      _latitude = a.latitude;
      _longitude = a.longitude;
    }
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _alamatCtrl.dispose();
    _rtCtrl.dispose();
    _jmlDiperiksaCtrl.dispose();
    _jmlPositifCtrl.dispose();
    _teleponCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggal ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked != null) setState(() => _tanggal = picked);
  }

  Future<void> _pilihFoto(ImageSource source) async {
    try {
      final hasil = await FotoService.pilihFoto(source);
      if (hasil == null) return;
      if (!mounted) return;
      setState(() {
        _fotoWadahBaru = hasil;
        _menghapusFoto = false;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Gagal mengambil foto')));
    }
  }

  void _hapusFoto() {
    setState(() {
      _fotoWadahBaru = null;
      _menghapusFoto = true;
    });
  }

  Future<void> _ambilLokasi() async {
    setState(() => _mengambilLokasi = true);
    try {
      final posisi = await LokasiService.ambilLokasi();
      if (!mounted) return;
      setState(() {
        _latitude = posisi.latitude;
        _longitude = posisi.longitude;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lokasi GPS berhasil diambil')),
      );
    } on LokasiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal mengambil lokasi. Pastikan GPS aktif dan izin diberikan.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _mengambilLokasi = false);
    }
  }

  void _hapusLokasi() {
    setState(() {
      _latitude = null;
      _longitude = null;
    });
  }

  Future<void> _bukaPeta() async {
    final lat = _latitude;
    final lon = _longitude;
    if (lat == null || lon == null) return;
    final berhasil = await LokasiService.bukaPeta(lat, lon);
    if (!berhasil && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka aplikasi peta')),
      );
    }
  }

  Future<void> _pilihLokasiPeta() async {
    final awal = (_latitude != null && _longitude != null)
        ? LatLng(_latitude!, _longitude!)
        : const LatLng(-6.200000, 106.816666);
    final hasil = await showDialog<LatLng>(
      context: context,
      builder: (ctx) => _PetaPilihLokasi(awal: awal),
    );
    if (hasil == null || !mounted) return;
    setState(() {
      _latitude = hasil.latitude;
      _longitude = hasil.longitude;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Lokasi berhasil dipilih dari peta')),
    );
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    if (_tanggal == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Tanggal wajib dipilih')));
      return;
    }

    String? fotoPathAkhir;
    if (_menghapusFoto) {
      fotoPathAkhir = null;
    } else if (_fotoWadahBaru != null) {
      fotoPathAkhir = _fotoWadahBaru;
    } else {
      fotoPathAkhir = _fotoWadahPathLama;
    }

    if (!mounted) return;
    Navigator.pop(context, {
      'tanggal': _tanggal!,
      'namaKepalaKeluarga': _namaCtrl.text.trim(),
      'alamat': _alamatCtrl.text.trim(),
      'rt': _rtCtrl.text.trim(),
      'jumlahPenampunganDiperiksa': int.tryParse(_jmlDiperiksaCtrl.text) ?? 0,
      'jumlahPositifJentik': int.tryParse(_jmlPositifCtrl.text) ?? 0,
      'jenisPenampunganPositif': _jenisPenampungan,
      'tindakan': _tindakan,
      'catatan': _catatanCtrl.text.trim(),
      'fotoWadah': fotoPathAkhir,
      'noTelepon': _teleponCtrl.text.trim(),
      'latitude': _latitude,
      'longitude': _longitude,
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.awal != null;
    return Scaffold(
      floatingActionButton: const ChatbotLauncher(),
      appBar: AppBar(
        title: Text(isEdit ? 'Ubah Pemeriksaan' : 'Tambah Pemeriksaan'),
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
                  _kartuKunjungan(context),
                  const SizedBox(height: 16),
                  _kartuLokasi(context),
                  const SizedBox(height: 16),
                  _kartuPemeriksaan(context),
                  const SizedBox(height: 16),
                  _kartuCatatanFoto(context),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerRight,
                    child: SizedBox(
                      width: 260,
                      child: FilledButton.icon(
                        onPressed: _simpan,
                        icon: const Icon(Icons.save_outlined, size: 18),
                        label: Text(
                          isEdit ? 'Simpan Perubahan' : 'Simpan Data',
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

  Widget _kartuKunjungan(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Informasi Kunjungan',
            subtitle: 'Waktu dan identitas rumah yang diperiksa.',
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: _pilihTanggal,
            borderRadius: BorderRadius.circular(12),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Tanggal Pemeriksaan',
                prefixIcon: Icon(Icons.calendar_today_outlined),
                suffixIcon: Icon(Icons.expand_more),
              ),
              child: Text(
                _tanggal == null
                    ? 'Belum dipilih'
                    : '${_tanggal!.day}/${_tanggal!.month}/${_tanggal!.year}',
                style: TextStyle(
                  color: _tanggal == null
                      ? Theme.of(context).colorScheme.onSurfaceVariant
                      : null,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _grid([
            TextFormField(
              controller: _namaCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Kepala Keluarga',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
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

  Widget _kartuLokasi(BuildContext context) {
    final tema = Theme.of(context);
    final adaLokasi = _latitude != null && _longitude != null;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Lokasi GPS Peserta',
            subtitle: 'Tandai titik rumah peserta yang diperiksa.',
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: tema.colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.35,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: tema.dividerTheme.color ?? tema.dividerColor,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  adaLokasi
                      ? Icons.location_on
                      : Icons.location_searching_outlined,
                  color: adaLokasi
                      ? tema.colorScheme.primary
                      : tema.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        adaLokasi
                            ? 'Titik lokasi tersimpan'
                            : 'Belum ada lokasi',
                        style: tema.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        adaLokasi
                            ? LokasiService.format(_latitude!, _longitude!)
                            : 'Ambil lokasi saat berada di rumah peserta.',
                        style: tema.textTheme.bodySmall?.copyWith(
                          color: tema.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: _mengambilLokasi ? null : _ambilLokasi,
                icon: _mengambilLokasi
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.my_location, size: 18),
                label: Text(
                  _mengambilLokasi
                      ? 'Mengambil lokasi...'
                      : (adaLokasi ? 'Perbarui Lokasi' : 'Ambil Lokasi GPS'),
                ),
              ),
              OutlinedButton.icon(
                onPressed: _pilihLokasiPeta,
                icon: const Icon(Icons.map_outlined, size: 18),
                label: Text(
                  adaLokasi ? 'Pilih Ulang di Peta' : 'Pilih Lokasi di Peta',
                ),
              ),
              if (adaLokasi) ...[
                OutlinedButton.icon(
                  onPressed: _bukaPeta,
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: const Text('Buka di Aplikasi Peta'),
                ),
                TextButton.icon(
                  onPressed: _hapusLokasi,
                  icon: const Icon(
                    Icons.delete_outline,
                    size: 18,
                    color: Colors.red,
                  ),
                  label: const Text(
                    'Hapus Lokasi',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _kartuPemeriksaan(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Data Pemeriksaan',
            subtitle: 'Hasil pemeriksaan jentik pada rumah ini.',
          ),
          const SizedBox(height: 16),
          _grid([
            TextFormField(
              controller: _alamatCtrl,
              decoration: const InputDecoration(
                labelText: 'Alamat',
                prefixIcon: Icon(Icons.home_outlined),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Alamat wajib diisi' : null,
            ),
            TextFormField(
              controller: _rtCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'RT',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'RT wajib diisi' : null,
            ),
            TextFormField(
              controller: _jmlDiperiksaCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Jumlah Penampungan Diperiksa',
                prefixIcon: Icon(Icons.water_drop_outlined),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Wajib diisi';
                final angka = int.tryParse(v);
                if (angka == null) return 'Harus berupa angka';
                if (angka < 0) return 'Tidak boleh negatif';
                return null;
              },
              onChanged: (_) => _formKey.currentState?.validate(),
            ),
            TextFormField(
              controller: _jmlPositifCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Jumlah Positif Jentik',
                prefixIcon: Icon(Icons.warning_amber_rounded),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Wajib diisi';
                final angka = int.tryParse(v);
                if (angka == null) return 'Harus berupa angka';
                if (angka < 0) return 'Tidak boleh negatif';
                final diperiksa = int.tryParse(_jmlDiperiksaCtrl.text) ?? 0;
                if (angka > diperiksa) {
                  return 'Positif tidak boleh melebihi diperiksa';
                }
                return null;
              },
              onChanged: (_) => _formKey.currentState?.validate(),
            ),
            DropdownButtonFormField<String>(
              initialValue: _jenisPenampungan,
              items: _jenisList
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => _jenisPenampungan = v!),
              decoration: const InputDecoration(
                labelText: 'Jenis Penampungan Positif',
                prefixIcon: Icon(Icons.inventory_2_outlined),
              ),
            ),
            DropdownButtonFormField<String>(
              initialValue: _tindakan,
              items: _tindakanList
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => _tindakan = v!),
              decoration: const InputDecoration(
                labelText: 'Tindakan',
                prefixIcon: Icon(Icons.cleaning_services_outlined),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _kartuCatatanFoto(BuildContext context) {
    final tema = Theme.of(context);
    final adaFotoLama =
        _fotoWadahPathLama != null && _fotoWadahPathLama!.isNotEmpty;
    final adaFotoBaru = _fotoWadahBaru != null;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader(
            title: 'Catatan & Dokumentasi',
            subtitle: 'Tambahkan catatan dan foto wadah bila perlu.',
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _catatanCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Catatan',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 20),
          Text('Foto Wadah', style: tema.textTheme.labelLarge),
          const SizedBox(height: 10),
          if (adaFotoLama || adaFotoBaru)
            Stack(
              children: [
                FotoImage(
                  adaFotoBaru ? _fotoWadahBaru! : _fotoWadahPathLama!,
                  height: 220,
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
                      onPressed: _hapusFoto,
                    ),
                  ),
                ),
              ],
            )
          else
            Container(
              height: 120,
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
                      Icons.add_photo_alternate_outlined,
                      size: 30,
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
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.image_outlined, size: 18),
                  label: const Text('Pilih dari Galeri'),
                  onPressed: () => _pilihFoto(ImageSource.gallery),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.camera_alt_outlined, size: 18),
                  label: const Text('Kamera'),
                  onPressed: () => _pilihFoto(ImageSource.camera),
                ),
              ),
            ],
          ),
        ],
      ),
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

class _PetaPilihLokasi extends StatefulWidget {
  const _PetaPilihLokasi({required this.awal});

  final LatLng awal;

  @override
  State<_PetaPilihLokasi> createState() => _PetaPilihLokasiState();
}

class _PetaPilihLokasiState extends State<_PetaPilihLokasi> {
  final MapController _mapCtrl = MapController();
  late LatLng _pilih = widget.awal;
  bool _mencari = false;

  @override
  void dispose() {
    _mapCtrl.dispose();
    super.dispose();
  }

  Future<void> _keLokasiSaya() async {
    setState(() => _mencari = true);
    try {
      final posisi = await LokasiService.ambilLokasi();
      final titik = LatLng(posisi.latitude, posisi.longitude);
      if (!mounted) return;
      setState(() => _pilih = titik);
      _mapCtrl.move(titik, 17);
    } on LokasiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Gagal mengambil lokasi. Pastikan GPS aktif dan izin diberikan.',
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _mencari = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760, maxHeight: 640),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 8, 14),
              child: Row(
                children: [
                  Icon(Icons.map_outlined, color: tema.colorScheme.primary),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pilih Lokasi di Peta',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Ketuk peta untuk menandai titik rumah warga.',
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapCtrl,
                    options: MapOptions(
                      initialCenter: widget.awal,
                      initialZoom: 16,
                      minZoom: 3,
                      maxZoom: 19,
                      onTap: (_, titik) => setState(() => _pilih = titik),
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName:
                            'com.example.jentikcare_local',
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _pilih,
                            width: 48,
                            height: 48,
                            alignment: Alignment.topCenter,
                            child: const Icon(
                              Icons.location_on,
                              size: 48,
                              color: Color(0xFFDC2626),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Positioned(
                    left: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        '© OpenStreetMap contributors',
                        style: TextStyle(fontSize: 10, color: Colors.black87),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    bottom: 12,
                    child: FloatingActionButton.small(
                      tooltip: 'Lokasi saya',
                      onPressed: _mencari ? null : _keLokasiSaya,
                      child: _mencari
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.my_location),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.place_outlined,
                        size: 18,
                        color: tema.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${_pilih.latitude.toStringAsFixed(6)}, '
                          '${_pilih.longitude.toStringAsFixed(6)}',
                          style: tema.textTheme.bodySmall?.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Batal'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => Navigator.pop(context, _pilih),
                          icon: const Icon(Icons.check, size: 18),
                          label: const Text('Gunakan Lokasi'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
