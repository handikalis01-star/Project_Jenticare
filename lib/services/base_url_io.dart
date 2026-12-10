import 'dart:io';

/// Mengembalikan URL backend default berbasis IP LAN mesin,
/// atau null jika tidak ditemukan.
Future<String?> cariBaseUrlDefault() async {
  try {
    final interfaces = await NetworkInterface.list();
    for (final interface in interfaces) {
      for (final addr in interface.addresses) {
        if (!addr.isLoopback) {
          return 'http://${addr.host}:3000';
        }
      }
    }
  } catch (_) {}
  return null;
}
