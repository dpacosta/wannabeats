import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:wannabeats_mobile/app.dart';

void main() {
  testWidgets('WannaBeats app renders splash during bootstrap', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: WannaBeatsApp(),
      ),
    );

    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('wannabeats'), findsOneWidget);
  });
}
