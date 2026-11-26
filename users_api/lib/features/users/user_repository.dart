import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/users_cache.dart';

typedef UsersResult = ({List<User> items, bool fromCache});

abstract interface class UserRepository {
  Future<UsersResult> getAll();
  Future<User> getById(int id);
  Future<User> create(User draft);
}

class HttpUserRepository implements UserRepository {
  final ApiClient _api;
  final UsersCache? cache;

  HttpUserRepository(this._api, {this.cache});

  HttpUserRepository.withClient(
    http.Client client, {
    String host = 'jsonplaceholder.typicode.com',
    this.cache,
  }) : _api = ApiClient(client, host: host);

  Future<List<User>> _fetchAll() async {
    final uri = Uri.https(_api.host, '/users');
    final data = await _api.get(uri);
    try {
      final list = data as List<dynamic>;
      return list
          .map((item) => User.fromJson(item as Map<String, dynamic>))
          .toList();
    } on TypeError catch (e) {
      throw BadResponseException('users: $e');
    }
  }

  @override
  Future<UsersResult> getAll() async {
    try {
      final fresh = await _fetchAll();
      await cache?.save(fresh);
      return (items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await cache?.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
  }

  @override
  Future<User> getById(int id) async {
    final uri = Uri.https(_api.host, '/users/$id');
    final data = await _api.get(uri);
    try {
      return User.fromJson(data as Map<String, dynamic>);
    } on TypeError catch (e) {
      throw BadResponseException('users/$id: $e');
    }
  }

  @override
  Future<User> create(User draft) async {
    final uri = Uri.https(_api.host, '/users');
    final body = jsonEncode(draft.toJson());
    final data = await _api.post(
      uri,
      body: body,
      extraHeaders: {'Content-Type': 'application/json'},
    );
    try {
      return User.fromJson(data as Map<String, dynamic>);
    } on TypeError catch (e) {
      throw BadResponseException('create user: $e');
    }
  }
}
