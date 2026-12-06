import 'package:url_launcher/url_launcher.dart';

class TeleponService {
  TeleponService._();

  /// Membersihkan nomor agar aman dipakai pada skema `tel:`.
  static String bersihkan(String nomor) {
    return nomor.replaceAll(RegExp(r'[^0-9+]'), '');
  }

  static bool valid(String nomor) => bersihkan(nomor).isNotEmpty;

  /// Membuka aplikasi telepon pada perangkat (Android) atau handler `tel:`
  /// pada browser saat aplikasi di-hosting.
  static Future<bool> panggil(String nomor) async {
    final bersih = bersihkan(nomor);
    if (bersih.isEmpty) return false;

    final uri = Uri(scheme: 'tel', path: bersih);
    try {
      return await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (_) {
      return false;
    }
  }
}
