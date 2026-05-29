import 'package:flutter_test/flutter_test.dart';

import 'package:selfmark/app.dart';

void main() {
  testWidgets('SelfMark app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SelfMarkApp());

    expect(find.text('SelfMark'), findsOneWidget);
    expect(find.text('从当前设备上传'), findsOneWidget);
    expect(find.text('从 NAS 中选取'), findsOneWidget);
  });
}
