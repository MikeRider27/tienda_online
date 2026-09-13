import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api_service.dart';
import 'models.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService api;

  AppUser? _user;
  String? _token;
  bool _isLoading = false;
  String? _error;

  AuthProvider(this.api);

  AppUser? get user => _user;
  bool get isAuthenticated => _token != null;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final name = prefs.getString('user_name');
    final email = prefs.getString('user_email');
    final id = prefs.getInt('user_id');
    if (token != null && name != null && email != null && id != null) {
      _token = token;
      _user = AppUser(id: id, name: name, email: email);
      api.setToken(token);
      notifyListeners();
    }
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await api.login(email, password);
      await _persistSession(data);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final data = await api.register(name, email, password);
      await _persistSession(data);
      return true;
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _persistSession(Map<String, dynamic> data) async {
    final token = data['token'] as String;
    final user = AppUser.fromJson(data['user'] as Map<String, dynamic>);

    _token = token;
    _user = user;
    api.setToken(token);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    await prefs.setInt('user_id', user.id);
    await prefs.setString('user_name', user.name);
    await prefs.setString('user_email', user.email);
  }

  void applyUpdatedProfile(AppUser updated) {
    _user = updated;
    notifyListeners();
    SharedPreferences.getInstance().then((prefs) {
      prefs.setString('user_name', updated.name);
    });
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    api.setToken(null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }
}
