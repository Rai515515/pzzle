import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/archive/legacy_app.dart';

void main() {
  testWidgets('home screen shows Play and Settings', (tester) async {
    await tester.pumpWidget(const PzzleApp());
    expect(find.text('PZZLE'), findsOneWidget);
    expect(find.text('Play'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Tutorials'), findsOneWidget);
  });
}
