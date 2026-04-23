import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const _base = 'http://localhost:3000/api'; // Desktop — direct localhost

  static String? _token;

  static void setToken(String token) => _token = token;

  static Map<String, String> _headers({bool auth = true}) => {
    'Content-Type': 'application/json',
    if (auth && _token != null) 'Authorization': 'Bearer $_token',
  };

  static Future<Map<String, dynamic>> _handle(http.Response res) {
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode >= 200 && res.statusCode < 300) return Future.value(body);
    throw ApiException(body['error'] ?? 'Unknown error', res.statusCode);
  }

  // ── Auth ────────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$_base/auth/admin/login'),
      headers: _headers(auth: false),
      body: jsonEncode({'email': email, 'password': password}),
    );
    final data = await _handle(res);
    if (data['token'] != null) setToken(data['token'] as String);
    return data;
  }

  // ── Dashboard ────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getDashboard() async {
    final res = await http.get(Uri.parse('$_base/analytics/dashboard'), headers: _headers());
    return _handle(res);
  }

  // ── Farmers ─────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getFarmers({String search = '', String status = 'all', int limit = 50, int offset = 0}) async {
    final uri = Uri.parse('$_base/farmers').replace(queryParameters: {
      if (search.isNotEmpty) 'search': search,
      if (status != 'all') 'status': status,
      'limit': '$limit', 'offset': '$offset',
    });
    final res = await http.get(uri, headers: _headers());
    return _handle(res);
  }

  static Future<Map<String, dynamic>> registerFarmer(Map<String, dynamic> data) async {
    final res = await http.post(Uri.parse('$_base/farmers'), headers: _headers(), body: jsonEncode(data));
    return _handle(res);
  }

  static Future<Map<String, dynamic>> updateFarmerStatus(String id, String status) async {
    final res = await http.patch(Uri.parse('$_base/farmers/$id/status'), headers: _headers(), body: jsonEncode({'status': status}));
    return _handle(res);
  }

  // ── Coupons ─────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getCoupons({String search = '', String status = 'all'}) async {
    final uri = Uri.parse('$_base/coupons').replace(queryParameters: {
      if (search.isNotEmpty) 'search': search,
      if (status != 'all') 'status': status,
    });
    final res = await http.get(uri, headers: _headers());
    return _handle(res);
  }

  static Future<Map<String, dynamic>> issueCoupons(String farmerId, List<Map<String, String>> inputs, {String? dealerId}) async {
    final res = await http.post(Uri.parse('$_base/coupons/issue'), headers: _headers(),
        body: jsonEncode({'farmer_id': farmerId, 'inputs': inputs, if (dealerId != null) 'dealer_id': dealerId}));
    return _handle(res);
  }

  static Future<Map<String, dynamic>> blockCoupon(String code) async {
    final res = await http.patch(Uri.parse('$_base/coupons/$code/block'), headers: _headers());
    return _handle(res);
  }

  // ── Dealers ─────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getDealers({String search = ''}) async {
    final uri = Uri.parse('$_base/dealers').replace(queryParameters: {
      if (search.isNotEmpty) 'search': search,
    });
    final res = await http.get(uri, headers: _headers());
    return _handle(res);
  }

  static Future<Map<String, dynamic>> addDealer(Map<String, dynamic> data) async {
    final res = await http.post(Uri.parse('$_base/dealers'), headers: _headers(), body: jsonEncode(data));
    return _handle(res);
  }

  static Future<Map<String, dynamic>> updateDealerStatus(String id, String status) async {
    final res = await http.patch(Uri.parse('$_base/dealers/$id/status'), headers: _headers(), body: jsonEncode({'status': status}));
    return _handle(res);
  }

  // ── Districts ────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getDistricts() async {
    final res = await http.get(Uri.parse('$_base/analytics/districts'), headers: _headers());
    return _handle(res);
  }

  // ── Stock ────────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getStock() async {
    final res = await http.get(Uri.parse('$_base/stock'), headers: _headers());
    return _handle(res);
  }

  // ── Fraud ────────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getFraudAlerts({String status = 'open'}) async {
    final res = await http.get(Uri.parse('$_base/fraud?status=$status'), headers: _headers());
    return _handle(res);
  }

  static Future<Map<String, dynamic>> resolveAlert(String id) async {
    final res = await http.patch(Uri.parse('$_base/fraud/$id/resolve'), headers: _headers());
    return _handle(res);
  }

  // ── Audit ────────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> getAuditLog() async {
    final res = await http.get(Uri.parse('$_base/audit'), headers: _headers());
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
