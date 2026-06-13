import 'dart:convert';

import 'package:http/http.dart' as http;

class AiInsightsService {
  static const String _baseUrl = 'http://127.0.0.1:5000';

  static Future<Map<String, dynamic>> getInsights() async {
    final response = await http.get(Uri.parse('$_baseUrl/ai-insights'));
    if (response.statusCode != 200) {
      throw Exception('Unable to load AI insights');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
