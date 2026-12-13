import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/archive/shell/level_select_screen.dart';

void main() {
  testWidgets('only solved predecessors unlock the next level', (tester) async {
    final selected = <int>[];
    Widget screen(Map<int, int> solved) => MaterialApp(
      home: LevelSelectScreen(
        title: 'Test',
        accent: const Color(0xff54c7c0),
        pars: const [2, 2, 2],
        solved: solved,
        onSelect: selected.add,
      ),
    );
    await tester.pumpWidget(screen(const {}));
    await tester.tap(find.text('2'));
    await tester.pump();
    expect(selected, isEmpty);

    await tester.pumpWidget(screen(const {1: 2}));
    await tester.tap(find.text('2'));
    await tester.pump();
    expect(selected, [2]);
  });
}
