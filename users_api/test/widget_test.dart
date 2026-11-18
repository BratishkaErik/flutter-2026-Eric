import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:users_api/core/api/api_client.dart';
import 'package:users_api/features/users/user_repository.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/main.dart';

void main() {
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

    final model = UsersModel(UserRepository(ApiClient(client)))..load();

    await tester.pumpWidget(
      ChangeNotifierProvider.value(value: model, child: const App()),
    );

    await tester.pumpAndSettle();

    expect(find.text('Leanne Graham'), findsOneWidget);
    expect(find.text('Sincere@april.biz • Gwenborough'), findsOneWidget);
  });
}
