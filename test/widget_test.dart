
import 'package:flutter_test/flutter_test.dart';
import 'package:forex_journal/app.dart';

void main() {
  testWidgets('Forex Journal app can be launched', (WidgetTester tester) async {
    await tester.pumpWidget(const ForexJournalApp());

    expect(find.byType(ForexJournalApp), findsOneWidget);
  });
}
