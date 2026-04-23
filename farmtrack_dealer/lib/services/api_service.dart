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
  static Future<Map<String, dynamic>> login(String dealerId, String pin) async {
    final res = await http.post(
      Uri.parse('$_base/auth/dealer/login'),
      headers: await _headers(auth: false),
      body: jsonEncode({'dealer_id': dealerId, 'pin': pin}),
    );
    final data = await _handle(res);
    if (data['token'] != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', data['token'] as String);
      await prefs.setString('dealer_id', dealerId);
    }
    return data;
  }

  // ── Coupons ─────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> verifyCoupon(String code) async {
    final res = await http.get(
      Uri.parse('$_base/coupons/$code'),
      headers: await _headers(),
    );
    return _handle(res);
  }

  static Future<Map<String, dynamic>> redeemCoupon(String code, {double? lat, double? lng}) async {
    final res = await http.post(
      Uri.parse('$_base/coupons/redeem'),
      headers: await _headers(),
      body: jsonEncode({
        'coupon_code': code,
        if (lat != null) 'scan_lat': lat,
        if (lng != null) 'scan_lng': lng,
      }),
    );
    return _handle(res);
  }

  // ── History ─────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getHistory(String dealerId) async {
    final res = await http.get(
      Uri.parse('$_base/dealers/$dealerId/history'),
      headers: await _headers(),
    );
    return _handle(res);
  }

  // ── Dealer profile ───────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getDealer(String dealerId) async {
    final res = await http.get(
      Uri.parse('$_base/dealers/$dealerId'),
      headers: await _headers(),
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
