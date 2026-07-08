import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';

class CloudinaryService {
  static const String _baseUrl = 'https://api.cloudinary.com/v1_1';

  /// Uploads a CV file (PDF/DOCX) to Cloudinary using an unsigned upload preset.
  /// Returns the secure URL of the uploaded file, or null on failure.
  Future<String?> uploadCV(dynamic file, {String? fileName}) async {
    try {
      if (!ApiConfig.hasCloudinaryConfig) {
        throw StateError('Cloudinary is not configured.');
      }

      debugPrint('CloudinaryService: Starting upload...');
      final uri = Uri.parse(
        '$_baseUrl/${ApiConfig.cloudinaryCloudName}/upload',
      );

      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = ApiConfig.cloudinaryUploadPreset
        ..fields['resource_type'] = 'raw'
        ..fields['folder'] = 'smartcv_resumes';

      if (kIsWeb && file is Uint8List) {
        debugPrint(
          'CloudinaryService: Web upload - file size: ${file.length} bytes',
        );
        request.files.add(
          http.MultipartFile.fromBytes(
            'file',
            file,
            filename: fileName ?? 'resume.pdf',
          ),
        );
      } else if (file is File) {
        debugPrint('CloudinaryService: Mobile upload selected');
        request.files.add(await http.MultipartFile.fromPath('file', file.path));
      } else {
        throw Exception(
          'Unsupported file type for upload: ${file.runtimeType}',
        );
      }

      debugPrint('CloudinaryService: Sending request to Cloudinary...');
      final streamedResponse = await request.send();
      final responseBody = await streamedResponse.stream.bytesToString();

      if (streamedResponse.statusCode == 200) {
        final json = jsonDecode(responseBody) as Map<String, dynamic>;
        debugPrint('CloudinaryService: Upload successful');
        return json['secure_url'] as String?;
      }

      debugPrint(
        'Cloudinary upload failed [${streamedResponse.statusCode}]: '
        '$responseBody',
      );
      return null;
    } catch (e) {
      debugPrint('Cloudinary upload error: $e');
      return null;
    }
  }
}
