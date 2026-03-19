import 'package:flutter/material.dart';
import '../models/user.dart';
import 'api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  User? _user;
  bool _isLoading = false;
  bool _isLoggedIn = false;

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;

  Future<void> checkAuth() async {
    _isLoading = true;
    notifyListeners();

    try {
      final loggedIn = await _api.isLoggedIn();
      if (loggedIn) {
        _user = await _api.getMe();
        _isLoggedIn = true;
      }
    } catch (_) {
      _isLoggedIn = false;
      _user = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final res = await _api.login(email, password);
      if (res['success'] == true) {
        final token = res['data']['token'] as String;
        await _api.saveToken(token);

        // Ambil data lengkap user dari /me agar role & farmer data tersedia
        try {
          _user = await _api.getMe();
        } catch (_) {
          _user = User.fromJson(res['data']['user']);
        }

        _isLoggedIn = true;
        notifyListeners();
        return null;
      }
      return 'Login gagal';
    } catch (e) {
      return e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshUser() async {
  try {
    _user = await _api.getMe();
    notifyListeners();
  } catch (_) {}
}

  Future<void> logout() async {
    await _api.logout();
    _user = null;
    _isLoggedIn = false;
    notifyListeners();
  }
}
