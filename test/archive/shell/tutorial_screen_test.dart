import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/archive/modes/tide/tide_mode.dart';
import 'package:pzzle/archive/shell/tutorial_screen.dart';

void main() {
  testWidgets('mode tutorial starts with a playable guided lesson', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: TutorialScreen(modes: [TideMode()])),
    );
    await tester.tap(find.text('Tide'));
    await tester.pumpAndSettle();
    expect(find.text('Start lesson 1'), findsOneWidget);
    await tester.tap(find.text('Start lesson 1'));
    await tester.pumpAndSettle();
    expect(find.text('LESSON 1 / 3'), findsOneWidget);
    expect(find.textContaining('Swipe once to move.'), findsOneWidget);
  });
}
