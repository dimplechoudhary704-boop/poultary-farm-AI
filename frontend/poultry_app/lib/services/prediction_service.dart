import 'dart:convert';

import 'package:http/http.dart' as http;

class PredictionService {
  static const String _baseUrl = 'http://127.0.0.1:5000';

  static Future<Map<String, dynamic>> getEggPredictions({int days = 7}) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/predict-eggs?days=$days'),
    );
    if (response.statusCode != 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>?;
      throw Exception(body?['error'] as String? ?? 'Unable to load egg predictions');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> getFeedPredictions({int days = 7}) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/predict-feed?days=$days'),
    );
    if (response.statusCode != 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>?;
      throw Exception(body?['error'] as String? ?? 'Unable to load feed predictions');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
