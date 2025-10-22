import 'dart:typed_data';

import 'package:dio/dio.dart';
import '../config/cloudinary_config.dart';

/// Simple Cloudinary uploader for unsigned image uploads.
/// Returns the `secure_url` of the uploaded image.
class CloudinaryUploader {
  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );

  static Future<String> uploadBytes(Uint8List bytes, {required String fileName}) async {
    final cloudName = CloudinaryConfig.cloudName;
    final preset = CloudinaryConfig.uploadPreset;
    if (cloudName.isEmpty || preset.isEmpty) {
      throw Exception('Cloudinary config not set. Please set cloudName and uploadPreset.');
    }

    final url = 'https://api.cloudinary.com/v1_1/$cloudName/image/upload';
    final formData = FormData.fromMap({
      'file': MultipartFile.fromBytes(bytes, filename: fileName),
      'upload_preset': preset,
      if (CloudinaryConfig.folder.isNotEmpty)
        'folder': CloudinaryConfig.folder,
    });

    final response = await _dio.post(url, data: formData);
    final data = response.data is Map<String, dynamic>
        ? response.data as Map<String, dynamic>
        : (response.data is String ? _tryParseJson(response.data as String) : <String, dynamic>{});

    final secureUrl = (data['secure_url'] ?? data['url'])?.toString();
    if (secureUrl == null || secureUrl.isEmpty) {
      throw Exception('Cloudinary upload succeeded but no URL returned');
    }
    return secureUrl;
  }

  static Map<String, dynamic> _tryParseJson(String raw) {
    try {
      return raw as Map<String, dynamic>;
    } catch (_) {
      return <String, dynamic>{};
    }
  }
}