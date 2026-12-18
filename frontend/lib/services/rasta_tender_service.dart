import 'dart:convert';

import 'package:http/http.dart' as http;

class RastaTenderService {
  static const String baseUrl = 'https://rasta-ai.onrender.com';

  Future<List<Map<String, dynamic>>> fetchTenders() async {
    final uri = Uri.parse(
      '$baseUrl/tenders/?village=Poonthandalam&block=Kundrathur',
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 60));

    if (response.statusCode != 200) {
      throw Exception('Tender API error: ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic> || decoded['success'] != true) {
      throw Exception('Invalid tender API response.');
    }

    final records = decoded['tenders'];

    if (records is! List) {
      throw Exception('Tender list is missing.');
    }

    return records.whereType<Map<String, dynamic>>().toList();
  }
}
