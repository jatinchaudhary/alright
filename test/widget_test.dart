import 'package:flutter_test/flutter_test.dart';
import 'package:alright/main.dart';

void main() {
  testWidgets('App renders without error', (WidgetTester tester) async {
    await tester.pumpWidget(const AlrightApp());
    expect(find.byType(AlrightApp), findsOneWidget);
  });
}
