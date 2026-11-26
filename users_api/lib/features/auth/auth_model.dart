import 'package:flutter/foundation.dart';
import 'package:users_api/core/storage/secure_store.dart';

class AuthModel extends ChangeNotifier {
  AuthModel(this._store, {String? initialToken}) : _token = initialToken;

  final SecureStore? _store;
  String? _token;
  bool _loading = false;
  String? _error;

  bool get signedIn => _token != null;
  String? get token => _token;
  bool get loading => _loading;
  String? get error => _error;

  Future<bool> login(String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();

    await Future<void>.delayed(const Duration(seconds: 1));

    if (password.length < 8) {
      _loading = false;
      _error = 'Password must be at least 8 characters';
      notifyListeners();
      return false;
    }

    final issued = 'tok_${email.hashCode}';
    _token = issued;
    _loading = false;
    notifyListeners();
    await _store?.saveToken(issued);
    return true;
  }

  Future<void> logout() async {
    _token = null;
    _error = null;
    notifyListeners();
    await _store?.clear();
  }
}
