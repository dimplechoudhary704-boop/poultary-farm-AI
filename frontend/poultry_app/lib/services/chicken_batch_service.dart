import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/chicken_batch.dart';

class ChickenBatchService {
  static const String _baseUrl = 'http://127.0.0.1:5000';

  static Future<List<ChickenBatch>> getBatches({String query = ''}) async {
    final uri = query.isEmpty
        ? Uri.parse('$_baseUrl/batches')
        : Uri.parse('$_baseUrl/batches').replace(queryParameters: {'q': query});
    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Unable to load batches');
    }

    final body = jsonDecode(response.body) as List<dynamic>;
    return body
        .map((item) => ChickenBatch.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<ChickenBatch> createBatch(ChickenBatch batch) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/batches'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(batch.toJson()),
    );

    if (response.statusCode != 201) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      throw Exception(body['error'] as String? ?? 'Batch creation failed');
    }

    return ChickenBatch.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  static Future<ChickenBatch> updateBatch(
    String batchId,
    ChickenBatch batch,
  ) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/batches/$batchId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(batch.toJson()),
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      throw Exception(body['error'] as String? ?? 'Batch update failed');
    }

    return ChickenBatch.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  static Future<void> deleteBatch(String batchId) async {
    final response = await http.delete(Uri.parse('$_baseUrl/batches/$batchId'));
    if (response.statusCode != 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      throw Exception(body['error'] as String? ?? 'Batch delete failed');
    }
  }
}
