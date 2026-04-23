import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const _base = 'http://10.0.2.2:3000/api';

  static Future<String?> _token() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<Map<String, String>> _headers({bool auth = true}) async {
    final headers = {'Content-Type': 'application/json'};
    if (auth) {
      final token = await _token();
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  static Future<Map<String, dynamic>> _handle(http.Response res) {
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode >= 200 && res.statusCode < 300) return Future.value(body);
    throw ApiException(body['error'] ?? 'Unknown error', res.statusCode);
  }

  // ── Auth ────────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$_base/auth/admin/login'),
      headers: await _headers(auth: false),
      body: jsonEncode({'email': email, 'password': password}),
    );
    final data = await _handle(res);
    if (data['token'] != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', data['token'] as String);
      await prefs.setString('officer_email', email);
    }
    return data;
  }

  static Future<Map<String, dynamic>> getMe() async {
    final res = await http.get(
      Uri.parse('$_base/auth/me'),
      headers: await _headers(),
    );
    return _handle(res);
  }

  // ── District data ────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getMyDistrict(String district) async {
    final res = await http.get(
      Uri.parse('$_base/districts/$district'),
      headers: await _headers(),
    );
    return _handle(res);
  }

  static Future<Map<String, dynamic>> getFarmers({String? search, String? status}) async {
    final uri = Uri.parse('$_base/farmers').replace(queryParameters: {
      if (search != null && search.isNotEmpty) 'search': search,
      if (status != null && status != 'all') 'status': status,
    });
    final res = await http.get(uri, headers: await _headers());
    return _handle(res);
  }

  static Future<Map<String, dynamic>> getVillages(String district) async {
    final res = await http.get(
      Uri.parse('$_base/villages?district=$district'),
      headers: await _headers(),
    );
    return _handle(res);
  }

  static Future<Map<String, dynamic>> getAlerts() async {
    final res = await http.get(
      Uri.parse('$_base/fraud?status=open'),
      headers: await _headers(),
    );
    return _handle(res);
  }

  static Future<Map<String, dynamic>> resolveAlert(String alertId) async {
    final res = await http.patch(
      Uri.parse('$_base/fraud/$alertId/resolve'),
      headers: await _headers(),
    );
    return _handle(res);
  }

  static Future<Map<String, dynamic>> updateFarmerStatus(String farmerId, String status) async {
    final res = await http.patch(
      Uri.parse('$_base/farmers/$farmerId/status'),
      headers: await _headers(),
      body: jsonEncode({'status': status}),
    );
    return _handle(res);
  }
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  const ApiException(this.message, this.statusCode);
  @override
  String toString() => 'ApiException($statusCode): $message';
}
