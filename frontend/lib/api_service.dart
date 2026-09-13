import 'dart:convert';
import 'package:http/http.dart' as http;

import 'models.dart';

// Se puede sobreescribir en tiempo de build con:
// flutter build web --dart-define=API_BASE_URL=http://mi-host:8080/api
const String _defaultBaseUrl = 'http://localhost:8080/api';
const String apiBaseUrl =
    String.fromEnvironment('API_BASE_URL', defaultValue: _defaultBaseUrl);

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  String? _token;

  void setToken(String? token) => _token = token;

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await http.post(
      Uri.parse('$apiBaseUrl/auth/login'),
      headers: _headers,
      body: jsonEncode({'email': email, 'password': password}),
    );
    return _decode(res);
  }

  Future<Map<String, dynamic>> register(
      String name, String email, String password) async {
    final res = await http.post(
      Uri.parse('$apiBaseUrl/auth/register'),
      headers: _headers,
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );
    return _decode(res);
  }

  Future<AppUser> getProfile() async {
    final res = await http.get(Uri.parse('$apiBaseUrl/auth/me'), headers: _headers);
    final data = _decode(res) as Map<String, dynamic>;
    return AppUser.fromJson(data);
  }

  Future<AppUser> updateProfile({required String name, String? phone, String? address}) async {
    final res = await http.put(
      Uri.parse('$apiBaseUrl/auth/me'),
      headers: _headers,
      body: jsonEncode({'name': name, 'phone': phone, 'address': address}),
    );
    final data = _decode(res) as Map<String, dynamic>;
    return AppUser.fromJson(data);
  }

  Future<List<Product>> getProducts() async {
    final res = await http.get(Uri.parse('$apiBaseUrl/products'), headers: _headers);
    final data = _decode(res, isList: true) as List<dynamic>;
    return data.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Order> createOrder(List<CartItem> items) async {
    final res = await http.post(
      Uri.parse('$apiBaseUrl/orders'),
      headers: _headers,
      body: jsonEncode({
        'items': items
            .map((c) => {
                  'product_id': c.product.id,
                  'product_name': c.product.name,
                  'unit_price': c.product.price,
                  'quantity': c.quantity,
                })
            .toList(),
      }),
    );
    final data = _decode(res) as Map<String, dynamic>;
    return Order.fromJson(data);
  }

  Future<List<Order>> getOrders() async {
    final res = await http.get(Uri.parse('$apiBaseUrl/orders'), headers: _headers);
    final data = _decode(res, isList: true) as List<dynamic>;
    return data.map((e) => Order.fromJson(e as Map<String, dynamic>)).toList();
  }

  dynamic _decode(http.Response res, {bool isList = false}) {
    final body = res.body.isEmpty ? (isList ? '[]' : '{}') : res.body;
    final decoded = jsonDecode(body);
    if (res.statusCode >= 200 && res.statusCode < 300) {
      return decoded;
    }
    final message = (decoded is Map && decoded['error'] != null)
        ? decoded['error'] as String
        : 'Error inesperado (${res.statusCode})';
    throw ApiException(message);
  }
}
