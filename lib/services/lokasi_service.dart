import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

class LokasiException implements Exception {
  LokasiException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Membantu mengambil titik GPS peserta (rumah yang diperiksa) dan membuka
/// lokasinya di aplikasi peta.
class LokasiService {
  LokasiService._();

  /// Browser hanya mengizinkan GPS pada konteks aman (HTTPS atau localhost).
  static bool get _konteksAman {
    if (!kIsWeb) return true;
    final uri = Uri.base;
    if (uri.scheme == 'https') return true;
    return uri.host == 'localhost' || uri.host == '127.0.0.1';
  }

  static Future<Position> ambilLokasi() async {
    if (!_konteksAman) {
      throw LokasiException(
        'GPS browser hanya aktif lewat HTTPS atau localhost. '
        'Sementara ini gunakan tombol "Pilih Lokasi di Peta" untuk menandai '
        'titik rumah.',
      );
    }
    final aktif = await Geolocator.isLocationServiceEnabled();
    if (!aktif) {
      throw LokasiException(
        'Layanan lokasi (GPS) tidak aktif. Aktifkan lokasi perangkat.',
      );
    }

    var izin = await Geolocator.checkPermission();
    if (izin == LocationPermission.denied) {
      izin = await Geolocator.requestPermission();
    }
    if (izin == LocationPermission.denied) {
      throw LokasiException('Izin lokasi ditolak.');
    }
    if (izin == LocationPermission.deniedForever) {
      throw LokasiException(
        'Izin lokasi ditolak permanen. Atur melalui pengaturan aplikasi.',
      );
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );
  }

  static String format(double latitude, double longitude) {
    return '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';
  }

  static Future<bool> bukaPeta(double latitude, double longitude) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude',
    );
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
