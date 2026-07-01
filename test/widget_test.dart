import 'package:flutter_test/flutter_test.dart';
import 'package:untitled/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const MoMoApp());
    expect(find.text('MoMo Simulation'), findsOneWidget);
  });
}
