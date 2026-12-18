import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

class RastaAiService {
  static const String baseUrl = 'https://rasta-ai.onrender.com';

  Future<Map<String, dynamic>> detectPotholes({
    required Uint8List imageBytes,
    required String fileName,
  }) async {
    final uri = Uri.parse('$baseUrl/detect');

    final request = http.MultipartRequest('POST', uri);

    request.files.add(
      http.MultipartFile.fromBytes('file', imageBytes, filename: fileName),
    );

    final streamedResponse = await request.send().timeout(
      const Duration(seconds: 180),
    );

    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != 200) {
      throw Exception(
        'AI server error (${response.statusCode}): ${response.body}',
      );
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic> || decoded['success'] != true) {
      throw Exception('Invalid response received from RASTA AI.');
    }

    return decoded;
  }
}
