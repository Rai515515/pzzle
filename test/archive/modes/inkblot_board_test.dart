import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/archive/modes/inkblot/inkblot_board.dart';
import 'package:pzzle/archive/modes/inkblot/inkblot_engine.dart';

void main() {
  testWidgets(
    'drop action uses the visible selection after inventory shrinks',
    (tester) async {
      final engine = InkblotEngine({
        'id': 1,
        'w': 5,
        'h': 5,
        'grid': ['#####', '#ss##', '#####', '##ss#', '#####'],
        'drops': [1, 2, 3],
      });
      var state = engine.initial();
      String? lastInput;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 500,
              child: StatefulBuilder(
                builder: (context, setState) => InkblotBoard(
                  engine: engine,
                  state: state,
                  onInput: (input) {
                    lastInput = input as String;
                    final next = engine.input(state, lastInput!);
                    if (next != null) setState(() => state = next);
                  },
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(DropdownButton<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('3').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(InkWell).at(7));
      await tester.pumpAndSettle();

      expect(state.remaining, [1, 2]);
      expect(find.text('1').first, findsOneWidget);
      await tester.tap(find.byType(InkWell).at(18));
      await tester.pumpAndSettle();

      expect(lastInput, 'drop:17:0');
      expect(state.remaining, [2]);
    },
  );
}
