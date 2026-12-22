import 'package:flutter_test/flutter_test.dart';

import 'package:globe_radio_news/main.dart';

void main() {
  testWidgets('App shows launch splash for 2.5s then loads home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const GlobeRadioNewsApp());

    expect(find.text('created by DAMIORA'), findsOneWidget);
    expect(find.text('Globe Radio News'), findsNothing);

    await tester.pump(const Duration(milliseconds: 2499));
    expect(find.text('created by DAMIORA'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('created by DAMIORA'), findsNothing);
    expect(find.text('Globe Radio News'), findsOneWidget);
    expect(find.text('Politics'), findsOneWidget);
    expect(find.text('Sports'), findsOneWidget);
  });
}
