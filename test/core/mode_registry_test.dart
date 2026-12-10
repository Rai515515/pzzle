import 'package:flutter_test/flutter_test.dart';
import 'package:pzzle/core/mode_registry.dart';
import 'package:pzzle/modes/crease/crease_mode.dart';
import 'package:pzzle/modes/echo_steps/echo_steps_mode.dart';
import 'package:pzzle/modes/inkblot/inkblot_mode.dart';
import 'package:pzzle/modes/lag/lag_mode.dart';
import 'package:pzzle/modes/migration/migration_mode.dart';
import 'package:pzzle/modes/reverse_domino/reverse_domino_mode.dart';
import 'package:pzzle/modes/tide/tide_mode.dart';
import 'package:pzzle/modes/weight_of_words/weight_of_words_mode.dart';

void main() {
  test('all eight documented modes have a playable implementation', () {
    final entries = ModeRegistry.entries([
      TideMode(),
      EchoStepsMode(),
      CreaseMode(),
      InkblotMode(),
      WeightOfWordsMode(),
      MigrationMode(),
      LagMode(),
      ReverseDominoMode(),
    ]);
    expect(entries, hasLength(8));
    expect(entries.every((entry) => entry.mode != null), isTrue);
  });
}
