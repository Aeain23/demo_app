
import 'dart:convert';
import 'package:demo_app/models/items.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

List<Item> parseItems(String responseBody) {
  final data = jsonDecode(responseBody)['data'] as List;
  return data.map((json) => Item.fromJson(json)).toList();
}

class ApiService {
  String baseUrl = 'http://192.168.0.114:8000';
  final storage = const FlutterSecureStorage();

  // Login
  Future<bool> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login.php'),
      body: {'email': email, 'password': password},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['success'] == true && data['token'] != null) {
        await storage.write(key: 'jwt', value: data['token']);
        return true;
      }
    }
    return false;
  }

  // Authenticated GET request through JWT
  Future<http.Response> getWithAuth(String path) async {
    final token = await storage.read(key: 'jwt');
    final response = await http.get(
      Uri.parse('$baseUrl/$path'),
      headers: {'Authorization': 'Bearer $token'},
    );
    return response;
  }

  // Fetch paginated items
  Future<List<Item>> fetchPaginatedItems(int page) async {
    final response = await getWithAuth('pagination.php?page=$page');
    if (response.statusCode == 200) {
      return compute(parseItems, response.body);
    } else {
      throw Exception('Failed to load items');
    }
  }

  Future<void> logout() async {
    await storage.delete(key: 'jwt');
  }
}
