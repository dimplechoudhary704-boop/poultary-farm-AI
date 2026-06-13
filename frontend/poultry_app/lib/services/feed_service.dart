import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/feed_stock.dart';

class FeedService {
  static const String _baseUrl = 'http://127.0.0.1:5000';

  static Future<List<FeedStock>> getInventory() async {
    final response = await http.get(Uri.parse('$_baseUrl/feed'));
    if (response.statusCode != 200) {
      throw Exception('Unable to load feed inventory');
    }

    final body = jsonDecode(response.body) as List<dynamic>;
    return body
        .map((item) => FeedStock.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<FeedStock> addFeed(
    String feedType,
    double quantityKg,
    DateTime purchaseDate,
    double? cost,
    String? notes,
  ) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/feed'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'feed_type': feedType,
        'quantity': quantityKg,
        'purchase_date': purchaseDate.toIso8601String(),
        'cost': cost,
        'notes': notes,
      }),
    );

    if (response.statusCode != 201) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      throw Exception(body['error'] as String? ?? 'Feed stock save failed');
    }

    return FeedStock.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  static Future<FeedStock> consumeFeed(int feedId, double amountKg) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/feed/$feedId/consume'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'amount': amountKg}),
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      throw Exception(body['error'] as String? ?? 'Feed consumption failed');
    }

    return FeedStock.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  static Future<FeedStock> updateFeed(
    int feedId,
    String feedType,
    double quantityKg,
    DateTime purchaseDate,
    double? cost,
    String? notes,
  ) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/feed/$feedId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'feed_type': feedType,
        'quantity_kg': quantityKg,
        'purchase_date': purchaseDate.toIso8601String(),
        'cost': cost,
        'notes': notes,
      }),
    );

    if (response.statusCode != 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      throw Exception(body['error'] as String? ?? 'Feed update failed');
    }

    return FeedStock.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  static Future<void> deleteFeed(int feedId) async {
    final response = await http.delete(Uri.parse('$_baseUrl/feed/$feedId'));
    if (response.statusCode != 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      throw Exception(body['error'] as String? ?? 'Feed delete failed');
    }
  }

  static Future<List<FeedStock>> getLowStock({double threshold = 100.0}) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/feed/low-stock?threshold=$threshold'),
    );
    if (response.statusCode != 200) {
      throw Exception('Unable to load low stock feed items');
    }

    final body = jsonDecode(response.body) as List<dynamic>;
    return body
        .map((item) => FeedStock.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
