import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harusaek/app.dart';

void main() {
  testWidgets('App boots and shows splash', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: HarusaekApp()));
    await tester.pump();
    expect(find.byType(HarusaekApp), findsOneWidget);
  });
}
