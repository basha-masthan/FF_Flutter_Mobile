import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../constants/api_constants.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<String?> getAdminToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('adminToken');
  }

  Future<Map<String, String>> _getHeaders({bool adminAuth = false}) async {
    final token = adminAuth ? await getAdminToken() : await getToken();
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      // Prevent 304 Not Modified / Caching issues
      'Cache-Control': 'no-cache',
      'Pragma': 'no-cache',
      'Expires': '0',
    };
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<dynamic> get(String endpoint, {bool adminAuth = false}) async {
    final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    final headers = await _getHeaders(adminAuth: adminAuth);

    if (kDebugMode) {
      print('[API Request] GET: $url');
    }

    try {
      final response = await http.get(url, headers: headers);
      return _processResponse(response);
    } catch (e) {
      if (kDebugMode) print('[API Error] GET $url: $e');
      rethrow;
    }
  }

  Future<dynamic> post(String endpoint, {dynamic body, bool adminAuth = false}) async {
    final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    final headers = await _getHeaders(adminAuth: adminAuth);

    if (kDebugMode) {
      print('[API Request] POST: $url');
      if (body != null) print('[API Request Body]: ${jsonEncode(body)}');
    }

    try {
      final response = await http.post(
        url,
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      );
      return _processResponse(response);
    } catch (e) {
      if (kDebugMode) print('[API Error] POST $url: $e');
      rethrow;
    }
  }

  Future<dynamic> put(String endpoint, {dynamic body, bool adminAuth = false}) async {
    final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    final headers = await _getHeaders(adminAuth: adminAuth);

    try {
      final response = await http.put(
        url,
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      );
      return _processResponse(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<dynamic> patch(String endpoint, {dynamic body, bool adminAuth = false}) async {
    final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    final headers = await _getHeaders(adminAuth: adminAuth);

    try {
      final response = await http.patch(
        url,
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      );
      return _processResponse(response);
    } catch (e) {
      rethrow;
    }
  }

  Future<dynamic> delete(String endpoint, {bool adminAuth = false}) async {
    final url = Uri.parse('${ApiConstants.baseUrl}$endpoint');
    final headers = await _getHeaders(adminAuth: adminAuth);

    try {
      final response = await http.delete(url, headers: headers);
      return _processResponse(response);
    } catch (e) {
      rethrow;
    }
  }

  dynamic _processResponse(http.Response response) {
    if (kDebugMode) {
      print('[API Response] Status: ${response.statusCode}');
      // Truncate long bodies in logs
      final displayBody = response.body.length > 500 ? '${response.body.substring(0, 500)}...' : response.body;
      print('[API Response] Body: $displayBody');
    }

    if (response.body.isEmpty) {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return null;
      }
      throw Exception('Empty response with status: ${response.statusCode}');
    }

    // Handle 404 Not Found gracefully (usually means resource doesn't exist, which is fine)
    if (response.statusCode == 404) {
      return null;
    }

    try {
      final data = jsonDecode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return data;
      } else {
        throw Exception(data['message'] ?? 'Request failed with status: ${response.statusCode}');
      }
    } catch (e) {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response.body; // Return as string if not JSON but success
      }
      throw Exception('Failed to parse response: $e');
    }
  }
}
