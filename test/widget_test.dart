import 'package:flutter_test/flutter_test.dart';
import 'package:hifaz_tracker/main.dart';

void main() {
  testWidgets('application starts without feature screens', (tester) async {
    await tester.pumpWidget(const MainApp());

    expect(find.byType(MainApp), findsOneWidget);
  });
}
