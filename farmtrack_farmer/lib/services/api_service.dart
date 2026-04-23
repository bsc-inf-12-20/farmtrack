import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // Change to your server IP/domain in production
  static const _base = 'http://10.0.2.2:3000/api'; // Android emulator localhost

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
  static Future<Map<String, dynamic>> requestOtp(String phone) async {
    final res = await http.post(
      Uri.parse('$_base/auth/farmer/request-otp'),
      headers: await _headers(auth: false),
      body: jsonEncode({'phone': phone}),
    );
    return _handle(res);
  }

  static Future<Map<String, dynamic>> verifyOtp(String phone, String code) async {
    final res = await http.post(
      Uri.parse('$_base/auth/farmer/verify-otp'),
      headers: await _headers(auth: false),
      body: jsonEncode({'phone': phone, 'code': code}),
    );
    final data = await _handle(res);
    if (data['token'] != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', data['token'] as String);
    }
    return data;
  }

  // ── Farmer ──────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getMe() async {
    final res = await http.get(
      Uri.parse('$_base/auth/me'),
      headers: await _headers(),
    );
    return _handle(res);
  }

  static Future<Map<String, dynamic>> getFarmer(String id) async {
    final res = await http.get(
      Uri.parse('$_base/farmers/$id'),
      headers: await _headers(),
    );
    return _handle(res);
  }

  // ── Coupons ─────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getMyCoupons() async {
    final res = await http.get(
      Uri.parse('$_base/coupons'),
      headers: await _headers(),
    );
    return _handle(res);
  }

  // ── Dealers ─────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getDealers({String? district}) async {
    final uri = Uri.parse('$_base/dealers').replace(
      queryParameters: district != null ? {'district': district} : null,
    );
    final res = await http.get(uri, headers: await _headers());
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
