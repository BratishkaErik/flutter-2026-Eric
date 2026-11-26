import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/features/auth/auth_model.dart';
import 'package:users_api/features/settings/settings_model.dart';
import 'package:users_api/features/users/user_repository.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/features/users/users_screen.dart';
import 'package:users_api/main.dart';

import '../../fakes/fake_user_repository.dart';

void main() {
  testWidgets('shows the offline view and Retry', (WidgetTester tester) async {
    final model = UsersModel(
      FakeUserRepository(fail: true, delay: const Duration(milliseconds: 50)),
    );
    await tester.runAsync(model.load);

    await tester.pumpWidget(
      MaterialApp(
        home: MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => SettingsModel(null, dark: false),
            ),
            ChangeNotifierProvider.value(value: model),
          ],
          child: const UsersScreen(),
        ),
      ),
    );

    expect(find.text('No connection'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 60));
    expect(find.text('No connection'), findsOneWidget);
  });

  testWidgets('App renders loading and users list', (
    WidgetTester tester,
  ) async {
    final client = MockClient((request) async {
      return http.Response('''
      [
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
            "catchPhrase": "Multi-layered client-server neural-net"
          }
        }
      ]
      ''', 200);
    });

    final model = UsersModel(HttpUserRepository(ApiClient(client)));
    await model.load();
    final settings = SettingsModel(null, dark: false);
    final auth = AuthModel(null, initialToken: 'tok_test');

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider.value(value: model),
        ],
        child: const App(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Leanne Graham'), findsOneWidget);
    expect(find.text('Sincere@april.biz • Gwenborough'), findsOneWidget);
  });

  testWidgets('New user form validates and creates user', (
    WidgetTester tester,
  ) async {
    final client = MockClient((request) async {
      if (request.method == 'GET') {
        return http.Response('[]', 200);
      }
      return http.Response('''
      {
        "id": 11,
        "name": "John Doe",
        "username": "johndoe",
        "email": "john@example.com",
        "phone": "123-456-7890",
        "address": {
          "street": "Main St",
          "suite": "Apt 1",
          "city": "Metropolis",
          "zipcode": "12345",
          "geo": {"lat": "0.0", "lng": "0.0"}
        },
        "company": {
          "name": "Default Co",
          "catchPhrase": "Innovation first"
        }
      }
      ''', 201);
    });

    final model = UsersModel(HttpUserRepository(ApiClient(client)));
    await model.load();
    final settings = SettingsModel(null, dark: false);
    final auth = AuthModel(null, initialToken: 'tok_test');

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: settings),
          ChangeNotifierProvider.value(value: auth),
          ChangeNotifierProvider.value(value: model),
        ],
        child: const App(),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'John Doe');
    await tester.enterText(find.byType(TextFormField).at(1), 'johndoe');
    await tester.enterText(
      find.byType(TextFormField).at(2),
      'john@example.com',
    );

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('John Doe'), findsOneWidget);
  });
}
