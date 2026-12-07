import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class CloudinaryUploadResult {
  final String url;
  final String? deleteToken;

  const CloudinaryUploadResult({
    required this.url,
    this.deleteToken,
  });
}

class CloudinaryService {
  static const String cloudName = 'nmrz6zzj';
  static const String uploadPreset = 'clinicflow_unsigned';

  static Future<String> uploadFile(File file) async {
    final result = await uploadFileWithDeleteToken(file);
    return result.url;
  }

  static Future<CloudinaryUploadResult> uploadFileWithDeleteToken(
    File file,
  ) async {
    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/auto/upload',
    );

    final request = http.MultipartRequest('POST', uri);
    request.fields['upload_preset'] = uploadPreset;
    request.files.add(
      await http.MultipartFile.fromPath('file', file.path),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final secureUrl = data['secure_url']?.toString();
      if (secureUrl != null && secureUrl.isNotEmpty) {
        return CloudinaryUploadResult(
          url: secureUrl,
          deleteToken: data['delete_token'] as String?,
        );
      }
      throw Exception('Cloudinary response is missing secure_url.');
    }

    throw Exception(
      'Cloudinary upload failed (${response.statusCode}): ${response.body}',
    );
  }

  static Future<void> deleteByToken(String deleteToken) async {
    try {
      final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/$cloudName/delete_by_token',
      );
      await http.post(uri, body: {'token': deleteToken});
    } catch (_) {}
  }
}
