#!/usr/bin/env bash
# Usage: tool/new_game_tests.sh <id> <UiClass>  — writes the standard tests.
set -eu
cd "$(dirname "$0")/.."
mkdir -p "test/games/$1"
cat > "test/games/$1/crosscheck_test.dart" <<EOT
import 'package:pzzle/games/$1/ui.dart';

import '../../support/crosscheck.dart';

void main() => crossCheck(const $2(), '$1');
EOT
cat > "test/games/$1/shots_test.dart" <<EOT
import 'package:pzzle/games/$1/ui.dart';

import '../../support/shots.dart';

void main() => gameShots(const $2());
EOT
