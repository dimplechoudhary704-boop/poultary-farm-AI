import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

class DownloadResult {
  const DownloadResult({required this.bytes, required this.filename});

  final Uint8List bytes;
  final String filename;
}

class ReportService {
  static const String _baseUrl = 'http://127.0.0.1:5000';

  static Future<Map<String, dynamic>> getDailyReport(String date) async {
    final response = await http.get(Uri.parse('$_baseUrl/reports/daily?date=$date'));
    if (response.statusCode != 200) {
      throw Exception('Unable to load daily report');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> getWeeklyReport({String? endDate}) async {
    final query = endDate != null ? '?end=$endDate' : '';
    final response = await http.get(Uri.parse('$_baseUrl/reports/weekly$query'));
    if (response.statusCode != 200) {
      throw Exception('Unable to load weekly report');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> getMonthlyReport(int year, int month) async {
    final response = await http.get(Uri.parse('$_baseUrl/reports/monthly?year=$year&month=$month'));
    if (response.statusCode != 200) {
      throw Exception('Unable to load monthly report');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> getSummary() async {
    final response = await http.get(Uri.parse('$_baseUrl/reports/summary'));
    if (response.statusCode != 200) {
      throw Exception('Unable to load report summary');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  static Future<DownloadResult> downloadReport({
    required String reportType,
    required String format,
    String? date,
    String? end,
    int? year,
    int? month,
  }) async {
    final params = <String, String>{'type': reportType};
    if (date != null) params['date'] = date;
    if (end != null) params['end'] = end;
    if (year != null) params['year'] = year.toString();
    if (month != null) params['month'] = month.toString();

    final query = params.entries
        .map((e) => '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(e.value)}')
        .join('&');
    final response = await http.get(Uri.parse('$_baseUrl/reports/export/$format?$query'));

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>?;
      throw Exception(body != null ? body['error'] as String? ?? 'Export failed' : 'Export failed');
    }

    final contentDisposition = response.headers['content-disposition'];
    final filename = contentDisposition != null
        ? _extractFileName(contentDisposition)
        : 'poultry_report.$format';

    return DownloadResult(bytes: response.bodyBytes, filename: filename);
  }

  static String _extractFileName(String disposition) {
    final regex = RegExp(r'filename="?([^";]+)"?');
    final match = regex.firstMatch(disposition);
    return match?.group(1) ?? 'poultry_report';
  }
}
