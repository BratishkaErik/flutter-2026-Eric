import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/features/users/user.dart';

void main() {
  const user1Json = r'''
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

  group('User.fromJson', () {
    test('parses valid user 1 JSON', () {
      final decoded = jsonDecode(user1Json) as Map<String, dynamic>;
      final user = User.fromJson(decoded);

      expect(user.id, equals(1));
      expect(user.name, equals('Leanne Graham'));
      expect(user.address.city, equals('Gwenborough'));
      expect(user.address.geo.lat, isA<double>());
      expect(user.address.geo.lat, equals(-37.3159));
      expect(user.address.geo.lng, equals(81.1496));
      expect(user.phoneDigits, equals('1770736803156442'));
      expect(user.company.name, equals('Romaguera-Crona'));

      final roundTrip = User.fromJson(user.toJson());
      expect(roundTrip.id, equals(user.id));
      expect(roundTrip.name, equals(user.name));
      expect(roundTrip.address.city, equals(user.address.city));
    });

    test('throws TypeError when id is a String', () {
      final badJson = jsonDecode(user1Json) as Map<String, dynamic>;
      badJson['id'] = '1';
      expect(() => User.fromJson(badJson), throwsA(isA<TypeError>()));
    });

    test('throws TypeError when geo.lat is a number instead of String', () {
      expect(
        () => Geo.fromJson({'lat': -37.3159, 'lng': '81.1496'}),
        throwsA(isA<TypeError>()),
      );
    });
  });
}
