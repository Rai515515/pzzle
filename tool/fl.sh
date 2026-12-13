#!/usr/bin/env bash
# Serialised flutter/dart runner. This machine has 5.6 GB RAM and runs other
# long-lived jobs, so only ONE flutter process may run at a time.
# Usage: tool/fl.sh test test/games/sudoku | tool/fl.sh analyze lib/games/sudoku
exec flock /tmp/pzzle-flutter.lock bash -c '"$0" || exit 75; exec flutter "$@"' "$(dirname "$0")/../tools/ramgate.sh" "$@"
