import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../utils/report_validators.dart';

/// Kesalahan saat memilih atau mengunggah foto.
/// [message] sudah berupa kalimat ramah yang bisa langsung ditampilkan ke pengguna.
class PhotoUploadException implements Exception {
  final String message;
  const PhotoUploadException(this.message);

  @override
  String toString() => message;
}

/// Unggah foto barang ke Cloudinary memakai unsigned upload preset.
///
/// Catatan: cloud name dan upload preset bukan rahasia. Jangan pernah
/// menaruh API Secret Cloudinary di kode aplikasi atau di GitHub.
class CloudinaryService {
  static const String cloudName = 'qnvz3cfm';
  static const String uploadPreset = 'campus_lost_found';

  /// Batas waktu unggah supaya aplikasi tidak menunggu tanpa akhir.
  static const Duration timeout = Duration(seconds: 30);

  /// Mengunggah foto dan mengembalikan URL aman (https) dari Cloudinary.
  /// Melempar [PhotoUploadException] jika gagal.
  static Future<String> uploadImage({
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    final validationError = validatePhoto(
      fileName: fileName,
      sizeInBytes: imageBytes.length,
    );
    if (validationError != null) {
      throw PhotoUploadException(validationError);
    }

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );

    final request = http.MultipartRequest('POST', uri);
    request.fields['upload_preset'] = uploadPreset;
    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        imageBytes,
        filename: fileName,
      ),
    );

    int statusCode = 0;
    String body = '';

    try {
      final response = await request.send().timeout(timeout);
      statusCode = response.statusCode;
      body = await response.stream.bytesToString();
    } on TimeoutException {
      throw const PhotoUploadException(
        'Unggah foto terlalu lama. Periksa koneksi internet lalu coba lagi.',
      );
    } on http.ClientException {
      throw const PhotoUploadException(
        'Tidak dapat terhubung ke server foto. '
        'Periksa koneksi internet lalu coba lagi.',
      );
    }

    if (statusCode != 200 && statusCode != 201) {
      debugPrint('Cloudinary error ($statusCode): $body');
      final reason = _readErrorMessage(body);
      throw PhotoUploadException(
        reason == null
            ? 'Foto gagal diunggah (kode $statusCode).'
            : 'Foto gagal diunggah: $reason',
      );
    }

    try {
      final data = jsonDecode(body) as Map<String, dynamic>;
      final imageUrl = data['secure_url'] as String?;

      if (imageUrl == null || imageUrl.isEmpty) {
        throw const PhotoUploadException('URL foto tidak ditemukan.');
      }
      return imageUrl;
    } on FormatException {
      throw const PhotoUploadException(
        'Respons server foto tidak dapat dibaca.',
      );
    }
  }

  // Mengambil pesan error dari JSON Cloudinary: {"error": {"message": "..."}}
  static String? _readErrorMessage(String body) {
    try {
      final data = jsonDecode(body);
      if (data is Map && data['error'] is Map) {
        final message = (data['error'] as Map)['message'];
        if (message is String && message.isNotEmpty) return message;
      }
    } catch (_) {}
    return null;
  }
}
