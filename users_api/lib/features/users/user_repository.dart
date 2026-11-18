import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user.dart';

class UserRepository {
  final ApiClient _api;

  UserRepository(this._api);

  UserRepository.withClient(
    http.Client client, {
    String host = 'jsonplaceholder.typicode.com',
  }) : _api = ApiClient(client, host: host);

  Future<List<User>> getAll() async {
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

  Future<User> getById(int id) async {
    final uri = Uri.https(_api.host, '/users/$id');
    final data = await _api.get(uri);
    try {
      return User.fromJson(data as Map<String, dynamic>);
    } on TypeError catch (e) {
      throw BadResponseException('users/$id: $e');
    }
  }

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
