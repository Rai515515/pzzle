import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/archive/modes/tide/tide_board.dart';
import 'package:pzzle/archive/modes/tide/tide_mode.dart';
import 'package:pzzle/archive/shell/game_screen.dart';

void main() {
  testWidgets('undo and reset restore the initial puzzle state', (
    tester,
  ) async {
    final mode = TideMode();
    await tester.pumpWidget(
      MaterialApp(
        home: GameScreen(
          mode: mode,
          level: 1,
          json: {
            'id': 1,
            'w': 3,
            'h': 1,
            'grid': ['P.E'],
            'heights': ['000'],
            'riseEvery': 2,
            'par': 2,
          },
          onSolved: (_) {},
          onNext: () {},
          onExit: () {},
        ),
      ),
    );
    await tester.drag(find.byType(TideBoard), const Offset(300, 0));
    await tester.pump();
    expect(find.text('MOVES 1'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pump();
    expect(find.text('MOVES 0'), findsOneWidget);

    await tester.drag(find.byType(TideBoard), const Offset(300, 0));
    await tester.pump();
    await tester.tap(find.text('Reset'));
    await tester.pump();
    expect(find.text('MOVES 0'), findsOneWidget);
  });
}
