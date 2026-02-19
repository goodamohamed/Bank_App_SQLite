import 'package:flutter_test/flutter_test.dart';

import 'package:bank_task/main.dart';

void main() {
  testWidgets('App loads Home screen', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp());
    expect(find.text('Pro Bank'), findsOneWidget);
    expect(find.text('View All Customers'), findsOneWidget);
  });
}
