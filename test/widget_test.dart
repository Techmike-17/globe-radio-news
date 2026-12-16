import 'package:flutter_test/flutter_test.dart';

import 'package:globe_radio_news/main.dart';

void main() {
  testWidgets('App loads home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const GlobeRadioNewsApp());

    expect(find.text('Globe Radio News'), findsOneWidget);
    expect(find.text('Politics'), findsOneWidget);
    expect(find.text('Sports'), findsOneWidget);
  });
}
