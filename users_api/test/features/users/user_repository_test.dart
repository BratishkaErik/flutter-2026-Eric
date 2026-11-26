import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/user_repository.dart';

void main() {
  const sampleUserJson = '''
  {
    "id": 1,
    "name": "Leanne Graham",
    "username": "Bret",
    "email": "Sincere@april.biz",
    "address": {
      "street": "Kulas Light",
      "suite": "Apt. 556",
      "city": "Gwenborough",
      "zipcode": "92998-3874",
      "geo": {
        "lat": "-37.3159",
        "lng": "81.1496"
      }
    },
    "phone": "1-770-736-8031 x56442",
    "website": "hildegard.org",
    "company": {
      "name": "Romaguera-Crona",
      "catchPhrase": "Multi-layered client-server neural-net",
      "bs": "harness real-time e-markets"
    }
  }
  ''';

  test('getAll returns list of users', () async {
    final client = MockClient((request) async {
      expect(request.url.path, equals('/users'));
      return http.Response('[$sampleUserJson]', 200);
    });

    final repo = HttpUserRepository(ApiClient(client));
    final result = await repo.getAll();

    expect(result.items.length, equals(1));
    expect(result.items.first.name, equals('Leanne Graham'));
    expect(result.fromCache, isFalse);
  });

  test('getById throws NotFoundException on 404', () async {
    final client = MockClient((request) async {
      return http.Response('{}', 404);
    });

    final repo = HttpUserRepository(ApiClient(client));
    expect(() => repo.getById(999), throwsA(isA<NotFoundException>()));
  });

  test('getAll throws UnauthorizedException on 401', () async {
    final client = MockClient((request) async {
      return http.Response('Unauthorized', 401);
    });

    final repo = HttpUserRepository(ApiClient(client));
    expect(() => repo.getAll(), throwsA(isA<UnauthorizedException>()));
  });

  test('getAll throws ServerException on 500', () async {
    final client = MockClient((request) async {
      return http.Response('Server Error', 500);
    });

    final repo = HttpUserRepository(ApiClient(client));
    expect(() => repo.getAll(), throwsA(isA<ServerException>()));
  });

  test('getAll throws NoConnectionException on SocketException', () async {
    final client = MockClient((request) async {
      throw const SocketException('down');
    });

    final repo = HttpUserRepository(ApiClient(client));
    expect(() => repo.getAll(), throwsA(isA<NoConnectionException>()));
  });

  test('getAll throws BadResponseException on invalid json format', () async {
    final client = MockClient((request) async {
      return http.Response('invalid json', 200);
    });

    final repo = HttpUserRepository(ApiClient(client));
    expect(() => repo.getAll(), throwsA(isA<BadResponseException>()));
  });

  test('getAll throws BadResponseException when geo.lat is a number', () async {
    final badUserJson = sampleUserJson.replaceFirst(
      '"lat": "-37.3159"',
      '"lat": -37.3159',
    );
    final client = MockClient((request) async {
      return http.Response('[$badUserJson]', 200);
    });

    final repo = HttpUserRepository(ApiClient(client));
    expect(() => repo.getAll(), throwsA(isA<BadResponseException>()));
  });

  test('create returns created user with id', () async {
    final client = MockClient((request) async {
      expect(request.url.path, equals('/users'));
      expect(request.method, equals('POST'));
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      body['id'] = 11;
      return http.Response(jsonEncode(body), 201);
    });

    final repo = HttpUserRepository(ApiClient(client));
    const draft = User(
      id: 0,
      name: 'New User',
      username: 'newuser',
      email: 'new@user.com',
      phone: '123456',
      address: Address(
        street: 'Main',
        suite: '1',
        city: 'City',
        zipcode: '12345',
        geo: Geo(lat: 0, lng: 0),
      ),
      company: (name: 'Co', catchPhrase: 'Phrase'),
    );

    final created = await repo.create(draft);
    expect(created.id, equals(11));
    expect(created.name, equals('New User'));
  });
}
