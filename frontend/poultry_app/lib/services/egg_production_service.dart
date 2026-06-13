import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/egg_production.dart';

class EggProductionService {
  static const String _baseUrl = 'http://127.0.0.1:5000';

  static Future<List<EggProduction>> getHistory() async {
    final response = await http.get(Uri.parse('$_baseUrl/production'));
    if (response.statusCode != 200) {
      throw Exception('Unable to load production history');
    }

    final body = jsonDecode(response.body) as List<dynamic>;
    return body
        .map((item) => EggProduction.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<List<EggProduction>> getWeeklyProduction() async {
    final response = await http.get(Uri.parse('$_baseUrl/production/weekly'));
    if (response.statusCode != 200) {
      throw Exception('Unable to load weekly production');
    }

    final body = jsonDecode(response.body) as List<dynamic>;
    return body
        .map((item) => EggProduction.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<Map<String, dynamic>> getMonthlyReport() async {
    final response = await http.get(Uri.parse('$_baseUrl/production/monthly'));
    if (response.statusCode != 200) {
      throw Exception('Unable to load monthly production report');
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<EggProduction> createProduction(
    DateTime date,
    int eggsCount,
  ) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/production'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'date': date.toIso8601String(),
        'eggs_count': eggsCount,
      }),
    );

    if (response.statusCode != 201) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      throw Exception(body['error'] as String? ?? 'Production save failed');
    }

    return EggProduction.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  static Future<EggProduction> updateProduction(
    int productionId,
    DateTime date,
    int eggsCount,
  ) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/production/$productionId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'date': date.toIso8601String(),
        'eggs_count': eggsCount,
      }),
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      throw Exception(body['error'] as String? ?? 'Production update failed');
    }

    return EggProduction.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  static Future<void> deleteProduction(int productionId) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/production/$productionId'),
    );
    if (response.statusCode != 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      throw Exception(body['error'] as String? ?? 'Production delete failed');
    }
  }
}
