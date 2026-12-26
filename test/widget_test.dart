import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kotatsu_flutter/app/kotatsu_app.dart';

void main() {
  testWidgets('app starts and shows the home destination', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: KotatsuApp()));
    await tester.pumpAndSettle();
    expect(find.text('Kotatsu'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
  });
}
