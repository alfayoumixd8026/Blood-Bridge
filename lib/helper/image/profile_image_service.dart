import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../constant/app_key.dart';

class ProfileImageException implements Exception {
  ProfileImageException(this.messageKey);

  final String messageKey;
}

class ProfileImageService {
  ProfileImageService({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<String?> pickAndUploadProfileImage(String userId) async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (picked == null) return null;

    return uploadImage(File(picked.path), userId: userId);
  }

  Future<String> uploadImage(
    File file, {
    required String userId,
  }) async {
    if (AppKey.cloudName.trim().isEmpty) {
      throw ProfileImageException('profile_image_cloud_not_configured');
    }

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/${AppKey.cloudName.trim()}/image/upload',
    );

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = AppKey.uploadPreset
      ..fields['folder'] = AppKey.profileFolder
      ..fields['public_id'] = 'profile_$userId'
      ..files.add(await http.MultipartFile.fromPath('file', file.path));

    final response = await request.send();
    final body = await response.stream.bytesToString();

    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (kDebugMode) {
        debugPrint('Cloudinary upload failed: ${response.statusCode} $body');
      }
      throw ProfileImageException('profile_image_upload_failed');
    }

    final data = jsonDecode(body) as Map<String, dynamic>;
    final imageUrl = data['secure_url'] as String?;

    if (imageUrl == null || imageUrl.trim().isEmpty) {
      throw ProfileImageException('profile_image_upload_failed');
    }

    return imageUrl.trim();
  }
}
