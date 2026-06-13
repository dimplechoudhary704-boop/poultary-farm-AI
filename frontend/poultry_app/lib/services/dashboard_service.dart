import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/dashboard_model.dart';

class DashboardService {
  DashboardService._();

  static const _baseUrl = 'http://127.0.0.1:5000';
  static const _dashboardPath = '/dashboard';

  static Future<DashboardData> fetchDashboardData() async {
    final uri = Uri.parse('$_baseUrl$_dashboardPath');
    final response = await http.get(uri).timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw Exception('Failed to load dashboard data (${response.statusCode})');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return DashboardData.fromJson(json);
  }
}
