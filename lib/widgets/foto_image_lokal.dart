import 'package:flutter/material.dart';

/// Versi web: path file lokal tidak dapat diakses, jadi tampilkan placeholder.
Widget gambarDariPath(
  String path, {
  double? height,
  double? width,
  BoxFit fit = BoxFit.cover,
}) {
  return Container(
    height: height,
    width: width,
    color: const Color(0xFFE0E0E0),
    alignment: Alignment.center,
    child: const Icon(Icons.image_not_supported_outlined, color: Colors.grey),
  );
}
