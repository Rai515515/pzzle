# Orchestrator state (read on restart; never redo passed work)

Branch: build/20-classics (from rebuild/20-distinct-games @ 4adf235). Contract: docs/CONTRACT.md

Phase: 0 (recovery)
Next action: WAITING for owner to approve re-running `flutter build apk --debug` (killed: low RAM). Nothing else starts until Gate 0 passes.

## Gates
- Gate 0: 4/5 pass; debug APK stopped by low-memory guard (not a code error)
- Gate 1: pending

## Games
| wave | games | status |
|---|---|---|
| W1 | sudoku flow watersort sokoban | todo |
| W2 | nonogram parking queens lightsout | todo |
| W3 | mines arrows tango bridges | todo |
| W4 | kakuro pipes codebreaker pegs | todo |
| W5 | lightup untangle blockfit laser | todo |
