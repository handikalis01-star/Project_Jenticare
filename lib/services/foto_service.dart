import 'dart:convert';

import 'package:image_picker/image_picker.dart';

/// Mengelola pengambilan foto dari galeri/kamera dan menyimpannya sebagai
/// data URI (base64). Cara ini bekerja baik di Android (APK) maupun saat
/// aplikasi di-hosting sebagai web, karena tidak bergantung pada path file.
class FotoService {
  FotoService._();

  static const Map<String, String> _mimeByEkstensi = {
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
    'gif': 'image/gif',
    'heic': 'image/heic',
    'heif': 'image/heif',
  };

  /// Membuka galeri/kamera lalu mengembalikan data URI, atau `null` jika
  /// pengguna membatalkan.
  static Future<String?> pilihFoto(ImageSource source) async {
    final picker = ImagePicker();
    final XFile? file = await picker.pickImage(
      source: source,
      imageQuality: 70,
      maxWidth: 1024,
    );
    if (file == null) return null;

    final bytes = await file.readAsBytes();
    if (bytes.isEmpty) return null;

    final nama = file.name.toLowerCase();
    final ekstensi = nama.contains('.') ? nama.split('.').last : '';
    final mime = _mimeByEkstensi[ekstensi] ?? file.mimeType ?? 'image/jpeg';

    return 'data:$mime;base64,${base64Encode(bytes)}';
  }

  static bool apakahDataUri(String? sumber) =>
      sumber != null && sumber.startsWith('data:');
}
