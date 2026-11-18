import 'package:flutter_test/flutter_test.dart';
import 'package:users_api/main.dart';

void main() {
  testWidgets('App renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const App());
    expect(find.text('Users API'), findsOneWidget);
  });
}
