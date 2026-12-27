import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class VideoUploadService {
  static const String cloudName = 'YOUR_CLOUD_NAME';
  static const String uploadPreset = 'YOUR_UPLOAD_PRESET';

  static Future<String?> uploadVideo(File video) async {
    try {
      final url = Uri.parse(
        'https://api.cloudinary.com/v1_1/$cloudName/video/upload',
      );

      final request = http.MultipartRequest('POST', url);
      request.fields['upload_preset'] = uploadPreset;
      request.files.add(
        await http.MultipartFile.fromPath('file', video.path),
      );

      final response = await request.send();
      final result = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        return jsonDecode(result)['secure_url'];
      }

      return null;
    } catch (e) {
      return null;
    }
  }
}