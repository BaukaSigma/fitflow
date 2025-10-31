import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Api {
  static const String baseUrl =
      String.fromEnvironment('API_URL', defaultValue: 'http://127.0.0.1:3000');

  static String? _token;

  static Future<void> init() async {
    final sp = await SharedPreferences.getInstance();
    _token = sp.getString('token');
  }

  static Future<void> setToken(String? t) async {
    final sp = await SharedPreferences.getInstance();
    _token = t;
    if (t == null) {
      await sp.remove('token');
    } else {
      await sp.setString('token', t);
    }
  }

  static bool get isAuthed => _token != null;

  static Map<String, String> _headersJson() => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  // AUTH
  static Future<String> register({
    required String username,
    required String email,
    required String phone,
    required String password,
  }) async {
    final r = await http.post(
      Uri.parse('$baseUrl/api/auth/register'),
      headers: _headersJson(),
      body: jsonEncode({
        'username': username,
        'email': email,
        'phone': phone,
        'password': password
      }),
    );
    final b = jsonDecode(r.body);
    if (r.statusCode >= 200 && r.statusCode < 300) return b['token'];
    throw Exception(b['error'] ?? 'register failed');
  }

  static Future<String> login({
    required String username,
    required String password,
  }) async {
    final r = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: _headersJson(),
      body: jsonEncode({'username': username, 'password': password}),
    );
    final b = jsonDecode(r.body);
    if (r.statusCode >= 200 && r.statusCode < 300) return b['token'];
    throw Exception(b['error'] ?? 'login failed');
  }

  // PROFILE
  static Future<Map<String, dynamic>> getProfile() async {
    final r =
        await http.get(Uri.parse('$baseUrl/api/profile'), headers: _headersJson());
    if (r.statusCode == 401) throw Exception('unauthorized');
    return jsonDecode(r.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> updateProfile(
      Map<String, dynamic> body) async {
    final r = await http.put(Uri.parse('$baseUrl/api/profile'),
        headers: _headersJson(), body: jsonEncode(body));
    if (r.statusCode == 401) throw Exception('unauthorized');
    return jsonDecode(r.body) as Map<String, dynamic>;
  }

  // MEALS
  static Future<Map<String, dynamic>> getMeals({String? date}) async {
    final url =
        date == null ? '$baseUrl/api/meals' : '$baseUrl/api/meals?date=$date';
    final r = await http.get(Uri.parse(url), headers: _headersJson());
    if (r.statusCode == 401) throw Exception('unauthorized');
    return jsonDecode(r.body) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> addMeal(String title, int kcal,
      {String? date}) async {
    final r = await http.post(Uri.parse('$baseUrl/api/meals'),
        headers: _headersJson(),
        body: jsonEncode({'title': title, 'kcal': kcal, if (date != null) 'date': date}));
    if (r.statusCode == 401) throw Exception('unauthorized');
    return jsonDecode(r.body) as Map<String, dynamic>;
  }

  static Future<void> deleteMeal(String id) async {
    final r = await http.delete(Uri.parse('$baseUrl/api/meals/$id'),
        headers: _headersJson());
    if (r.statusCode == 401) throw Exception('unauthorized');
  }
}
