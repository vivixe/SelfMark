import 'package:flutter_test/flutter_test.dart';

import 'package:selfmark/app.dart';

void main() {
  testWidgets('SelfMark app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SelfMarkApp());

    expect(find.text('SelfMark'), findsOneWidget);
    expect(find.text('样式工坊'), findsNothing);
  });
}
