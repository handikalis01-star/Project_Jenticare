import 'dart:convert';

import 'package:flutter/material.dart';

import '../services/api_client.dart';
import 'foto_image_lokal.dart'
    if (dart.library.io) 'foto_image_lokal_io.dart'
    as lokal;

/// Menampilkan foto yang tersimpan sebagai data URI, URL, atau path file
/// lama. Data URI dipakai agar foto tetap tampil di web maupun Android.
class FotoImage extends StatelessWidget {
  const FotoImage(
    this.sumber, {
    super.key,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  final String sumber;
  final double? height;
  final double? width;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final gambar = _bangun(context);
    if (borderRadius == null) return gambar;
    return ClipRRect(borderRadius: borderRadius!, child: gambar);
  }

  Widget _bangun(BuildContext context) {
    final sumberBersih = _rapikanSumber(sumber);
    if (sumberBersih.startsWith('data:')) {
      try {
        final koma = sumberBersih.indexOf(',');
        final bytes = base64Decode(sumberBersih.substring(koma + 1));
        return Image.memory(
          bytes,
          height: height,
          width: width,
          fit: fit,
          errorBuilder: _gagal,
        );
      } catch (_) {
        return _gagal(context, Object(), null);
      }
    }

    if (sumberBersih.startsWith('http://') || sumberBersih.startsWith('https://')) {
      return Image.network(
        sumberBersih,
        height: height,
        width: width,
        fit: fit,
        errorBuilder: _gagal,
      );
    }

    return lokal.gambarDariPath(sumberBersih, height: height, width: width, fit: fit);
  }

  /// Mengganti origin default (`localhost:3000`) pada URL gambar
  /// dengan baseUrl aktif, agar gambar dapat diakses dari perangkat lain.
  String _rapikanSumber(String sumber) {
    const defaultUri = 'http://localhost:3000';
    if (sumber.startsWith(defaultUri)) {
      return '${ApiClient.baseUrl}${sumber.substring(defaultUri.length)}';
    }
    const defaultUriLoopback = 'http://127.0.0.1:3000';
    if (sumber.startsWith(defaultUriLoopback)) {
      return '${ApiClient.baseUrl}${sumber.substring(defaultUriLoopback.length)}';
    }
    return sumber;
  }

  Widget _gagal(BuildContext context, Object error, StackTrace? stack) {
    return Container(
      height: height,
      width: width,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        Icons.broken_image_outlined,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}
