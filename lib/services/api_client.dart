import 'dart:async';
import 'dart:convert';

import 'base_url_stub.dart'
    if (dart.library.io) 'base_url_io.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

/// Kesalahan komunikasi dengan backend (jaringan maupun respons server).
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Klien HTTP tipis untuk backend SQLite JentikCare.
class ApiClient {
  ApiClient._();

  /// Dapat diganti dengan `MockClient` saat pengujian.
  static http.Client client = http.Client();

  static String? token;

  static const Duration _batasWaktu = Duration(seconds: 12);

  /// Override URL base yang diisi otomatis dari IP LAN mesin
  /// (untuk Android). `null` berarti belum diinisialisasi.
  static String? _baseUrlKhusus;

  /// Memanggil sekali di `main()` untuk mendeteksi IP LAN
  /// sehingga perangkat Android dapat menjangkau server.
  static Future<void> inisialisasiBaseUrl() async {
    _baseUrlKhusus ??= await cariBaseUrlDefault();
  }

  /// Default mengarah ke server lokal. Untuk hosting lain, jalankan:
  /// flutter build web --dart-define=API_BASE_URL=https://domain-anda
  static String get baseUrl {
    const dariEnv = String.fromEnvironment('API_BASE_URL');
    if (dariEnv.isNotEmpty) {
      return dariEnv.endsWith('/')
          ? dariEnv.substring(0, dariEnv.length - 1)
          : dariEnv;
    }
    if (_baseUrlKhusus != null) return _baseUrlKhusus!;
    if (kIsWeb) {
      final uri = Uri.base;
      final lokal = uri.host == 'localhost' || uri.host == '127.0.0.1';
      if (!lokal) return uri.origin;
      if (uri.port == 3000) return uri.origin;
    }
    return 'http://localhost:3000';
  }

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (token != null && token!.isNotEmpty) 'Authorization': 'Bearer $token',
  };

  static Uri _uri(String path) => Uri.parse('$baseUrl$path');

  static Future<dynamic> get(String path) => _kirim('GET', path);

  static Future<dynamic> post(String path, Map<String, dynamic> body) =>
      _kirim('POST', path, body: body);

  static Future<dynamic> put(String path, Map<String, dynamic> body) =>
      _kirim('PUT', path, body: body);

  static Future<dynamic> delete(String path) => _kirim('DELETE', path);

  static Future<dynamic> _kirim(
    String metode,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    http.Response res;
    try {
      final uri = _uri(path);
      final payload = body == null ? null : jsonEncode(body);
      if (metode == 'GET') {
        res = await client.get(uri, headers: _headers).timeout(_batasWaktu);
      } else if (metode == 'POST') {
        res = await client
            .post(uri, headers: _headers, body: payload)
            .timeout(_batasWaktu);
      } else if (metode == 'PUT') {
        res = await client
            .put(uri, headers: _headers, body: payload)
            .timeout(_batasWaktu);
      } else if (metode == 'DELETE') {
        res = await client.delete(uri, headers: _headers).timeout(_batasWaktu);
      } else {
        throw ApiException('Metode tidak didukung: $metode');
      }
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException('Server tidak merespons. Pastikan backend berjalan.');
    } catch (_) {
      throw ApiException('Tidak dapat terhubung ke server ($baseUrl).');
    }

    dynamic data;
    if (res.body.isNotEmpty) {
      try {
        data = jsonDecode(res.body);
      } catch (_) {
        data = null;
      }
    }

    if (res.statusCode >= 200 && res.statusCode < 300) return data;

    final pesan = (data is Map && data['error'] is String)
        ? data['error'] as String
        : 'Permintaan gagal (${res.statusCode})';
    throw ApiException(pesan, statusCode: res.statusCode);
  }
}
