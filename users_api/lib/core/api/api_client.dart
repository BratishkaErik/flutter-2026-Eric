import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:users_api/core/api/api_exception.dart';

class ApiClient {
  final http.Client _client;
  final String host;

  ApiClient(this._client, {this.host = 'jsonplaceholder.typicode.com'});

  Map<String, String> get headers => {'Accept': 'application/json'};

  Future<http.Response> _send(Future<http.Response> Function() call) async {
    try {
      return await call().timeout(const Duration(seconds: 10));
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }
  }

  void _check(http.Response r) {
    if (r.statusCode == 401) {
      throw const UnauthorizedException();
    }
    if (r.statusCode == 404) {
      throw const NotFoundException();
    }
    if (r.statusCode >= 500) {
      throw ServerException(r.statusCode);
    }
  }

  dynamic _decode(http.Response r) {
    try {
      return jsonDecode(r.body);
    } on FormatException catch (e) {
      throw BadResponseException(e.message);
    }
  }

  Future<dynamic> get(Uri uri) async {
    final response = await _send(() => _client.get(uri, headers: headers));
    if (kDebugMode) {
      log('${response.statusCode} GET $uri: ${response.body}', name: 'api');
    }
    _check(response);
    return _decode(response);
  }

  Future<dynamic> post(
    Uri uri, {
    required Object body,
    Map<String, String>? extraHeaders,
  }) async {
    final mergedHeaders = {...headers, ...?extraHeaders};
    final response = await _send(
      () => _client.post(uri, headers: mergedHeaders, body: body),
    );
    if (kDebugMode) {
      log('${response.statusCode} POST $uri: ${response.body}', name: 'api');
    }
    _check(response);
    return _decode(response);
  }
}
