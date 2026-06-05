import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  
  static const String baseUrl = 'http://localhost:5000/api';
  //static const String baseUrl = "http://10.167.166.87:5000/api";
  //static const String baseUrl = 'http://10.0.2.2:5000/api';
  // Android emulator  → 10.0.2.2:5000
  // iOS simulator     → localhost:5000
  // Real device       → your LAN IP, e.g. 192.168.1.5:5000

  // ── TOKEN STORAGE ────────────────────────────────────────────────────────
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('jwt_token', token);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
  }

  static Future<Map<String, String>> _authHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ── AUTH ─────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl/auth/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 10));
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (e) {
      return {'error': 'Cannot connect to server. Is your backend running?'};
    }
  }

  static Future<Map<String, dynamic>> register(
      Map<String, dynamic> data) async {
    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl/auth/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 10));
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (e) {
      return {'error': 'Cannot connect to server.'};
    }
  }

  // ── INTERNSHIPS ──────────────────────────────────────────────────────────
  static Future<List<dynamic>> getInternships(
      {String? category, String? search}) async {
    try {
      String url = '$baseUrl/internships';
      final params = <String, String>{};
      if (category != null && category != 'All') params['category'] = category;
      if (search != null && search.isNotEmpty) params['search'] = search;
      if (params.isNotEmpty) {
        url +=
            '?${params.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&')}';
      }
      final res = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 10));
      final decoded = jsonDecode(res.body);
      return decoded is List ? decoded : [];
    } catch (e) {
      return [];
    }
  }

  // FIX 4: Added getProviderListings (was missing, caused crash in ProviderListingsProvider)
  static Future<List<dynamic>> getProviderListings() async {
    try {
      final res = await http
          .get(
            Uri.parse('$baseUrl/internships/provider/mine'),
            headers: await _authHeaders(),
          )
          .timeout(const Duration(seconds: 10));
      final decoded = jsonDecode(res.body);
      return decoded is List ? decoded : [];
    } catch (e) {
      return [];
    }
  }

  static Future<Map<String, dynamic>> createInternship(
      Map<String, dynamic> data) async {
    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl/internships'),
            headers: await _authHeaders(),
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 10));
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  static Future<Map<String, dynamic>> deleteInternship(String id) async {
    try {
      final res = await http
          .delete(
            Uri.parse('$baseUrl/internships/$id'),
            headers: await _authHeaders(),
          )
          .timeout(const Duration(seconds: 10));
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  // ── APPLICATIONS ─────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> applyToInternship(
      Map<String, dynamic> data) async {
    try {
      final res = await http
          .post(
            Uri.parse('$baseUrl/applications'),
            headers: await _authHeaders(),
            body: jsonEncode(data),
          )
          .timeout(const Duration(seconds: 10));
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (e) {
      return {'error': e.toString()};
    }
  }

  static Future<List<dynamic>> getMyApplications() async {
    try {
      final res = await http
          .get(
            Uri.parse('$baseUrl/applications/my'),
            headers: await _authHeaders(),
          )
          .timeout(const Duration(seconds: 10));
      final decoded = jsonDecode(res.body);
      return decoded is List ? decoded : [];
    } catch (e) {
      return [];
    }
  }

  static Future<List<dynamic>> getProviderApplications() async {
    try {
      final res = await http
          .get(
            Uri.parse('$baseUrl/applications/provider'),
            headers: await _authHeaders(),
          )
          .timeout(const Duration(seconds: 10));
      final decoded = jsonDecode(res.body);
      return decoded is List ? decoded : [];
    } catch (e) {
      return [];
    }
  }

  static Future<void> updateApplicationStatus(
      String id, String status) async {
    try {
      await http
          .patch(
            Uri.parse('$baseUrl/applications/$id/status'),
            headers: await _authHeaders(),
            body: jsonEncode({'status': status}),
          )
          .timeout(const Duration(seconds: 10));
    } catch (_) {}
  }

  static Future<void> updateInternship(Map<String, Object> map) async {}
}
