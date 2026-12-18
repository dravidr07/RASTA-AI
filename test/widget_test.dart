import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';

void main() {
  testWidgets('RASTA AI dashboard loads', (WidgetTester tester) async {
    await tester.pumpWidget(const RastaAI());

    expect(find.text('RASTA AI'), findsOneWidget);
    expect(find.text('Dashboard Overview'), findsOneWidget);
  });
}