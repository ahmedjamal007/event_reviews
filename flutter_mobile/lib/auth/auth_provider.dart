import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/auth_api.dart';
import '../api/client.dart';
import '../models.dart';

const _tokenKey = 'auth_token';

/// Mirrors the RN AuthContext: keeps the current user + token, restores a
/// saved token at startup, and exposes signIn / signOut.
class AuthProvider extends ChangeNotifier {
  User? _user;
  bool _booting = true; // true while we check for a saved token at startup

  User? get user => _user;
  bool get booting => _booting;

  AuthProvider() {
    _restore();
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    if (token != null) {
      api.setAuthToken(token);
      try {
        _user = await fetchMe();
      } catch (_) {
        await prefs.remove(_tokenKey);
        api.setAuthToken(null);
      }
    }
    _booting = false;
    notifyListeners();
  }

  Future<void> signIn(String username, String password) async {
    final result = await login(username, password);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, result.token);
    api.setAuthToken(result.token);
    _user = result.user;
    notifyListeners();
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    api.setAuthToken(null);
    _user = null;
    notifyListeners();
  }
}
