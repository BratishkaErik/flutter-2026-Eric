import 'package:flutter/foundation.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/user_repository.dart';

class UsersModel extends ChangeNotifier {
  final UserRepository _repo;

  UsersModel(this._repo);

  List<User> items = const [];
  ApiException? error;
  bool loading = false;
  bool fromCache = false;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      final result = await _repo.getAll();
      items = result.items;
      fromCache = result.fromCache;
    } on ApiException catch (e) {
      error = e;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> createUser(User draft) async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      final created = await _repo.create(draft);
      items = [created, ...items];
      return true;
    } on ApiException catch (e) {
      error = e;
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
