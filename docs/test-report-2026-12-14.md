# Pzzle smoke test, 2026-12-14

Target: https://rai515515.github.io/pzzle/ (app code of commit 9fce75c). Headless Chromium 400x800, mouse input.

**Result: 120 of 120 entries passed (20 tutorials, 100 levels). No page crash or console error was captured. 1 confirmed bug, 2 minor observations.**

## Games x levels
PASS = loaded, solved on the live page, and the saved progress shows the expected stars. Level 5 expects 2★ because one hint was used there.
L2 to L5 were each opened from the level map after solving the level before, which shows the unlock works.

| Game | Tutorial | L1 | L2 | L3 | L4 | L5 | Notes |
|---|---|---|---|---|---|---|---|
| sudoku | PASS | PASS 3★ | PASS 3★ | PASS 3★ | PASS 3★ | PASS 2★ | locked L2 stayed shut; hint used on L5 and counted; no errors |
| nonogram | PASS | PASS 3★ | PASS 3★ | PASS 3★ | PASS 3★ | PASS 2★ | locked L2 stayed shut; hint used on L5 and counted; no errors |
| mines | PASS | PASS 3★ | PASS 3★ | PASS 3★ | PASS 3★ | PASS 2★ | locked L2 stayed shut; hint used on L5 and counted; no errors |
| flow | PASS | PASS 3★ | PASS 3★ | PASS 3★ | PASS 3★ | PASS 2★ | locked L2 stayed shut; hint used on L5 and counted; no errors |
| watersort | PASS | PASS 3★ | PASS 3★ | PASS 3★ | PASS 3★ | PASS 2★ | locked L2 stayed shut; hint used on L5 and counted; no errors |
| parking | PASS | PASS 3★ | PASS 3★ | PASS 3★ | PASS 3★ | PASS 2★ | locked L2 stayed shut; hint used on L5 and counted; no errors |
| sokoban | PASS | PASS 3★ | PASS 3★ | PASS 3★ | PASS 3★ | PASS 2★ | locked L2 stayed shut; hint used on L5 and counted; no errors |
| arrows | PASS | PASS 3★ | PASS 3★ | PASS 3★ | PASS 3★ | PASS 2★ | locked L2 stayed shut; hint used on L5 and counted; no errors |
| queens | PASS | PASS 3★ | PASS 3★ | PASS 3★ | PASS 3★ | PASS 2★ | locked L2 stayed shut; hint used on L5 and counted; no errors |
| tango | PASS | PASS 3★ | PASS 3★ | PASS 3★ | PASS 3★ | PASS 2★ | locked L2 stayed shut; hint used on L5 and counted; no errors; see bug 1 |
| kakuro | PASS | PASS 3★ | PASS 3★ | PASS 3★ | PASS 3★ | PASS 2★ | locked L2 stayed shut; hint used on L5 and counted; no errors |
| bridges | PASS | PASS 3★ | PASS 3★ | PASS 3★ | PASS 3★ | PASS 2★ | locked L2 stayed shut; hint used on L5 and counted; no errors; see bug 2 |
| lightup | PASS | PASS 3★ | PASS 3★ | PASS 3★ | PASS 3★ | PASS 2★ | locked L2 stayed shut; hint used on L5 and counted; no errors |
| lightsout | PASS | PASS 3★ | PASS 3★ | PASS 3★ | PASS 3★ | PASS 2★ | locked L2 stayed shut; hint used on L5 and counted; no errors |
| pipes | PASS | PASS 3★ | PASS 3★ | PASS 3★ | PASS 3★ | PASS 2★ | locked L2 stayed shut; hint used on L5 and counted; no errors |
| codebreaker | PASS | PASS 3★ | PASS 3★ | PASS 3★ | PASS 3★ | PASS 2★ | locked L2 stayed shut; hint used on L5 and counted; no errors |
| untangle | PASS | PASS 3★ | PASS 3★ | PASS 3★ | PASS 3★ | PASS 2★ | locked L2 stayed shut; hint used on L5 and counted; no errors |
| pegs | PASS | PASS 3★ | PASS 3★ | PASS 3★ | PASS 3★ | PASS 2★ | locked L2 stayed shut; hint used on L5 and counted; no errors |
| blockfit | PASS | PASS 3★ | PASS 3★ | PASS 3★ | PASS 3★ | PASS 2★ | locked L2 stayed shut; hint used on L5 and counted; no errors |
| laser | PASS | PASS 3★ | PASS 3★ | PASS 3★ | PASS 3★ | PASS 2★ | locked L2 stayed shut; hint used on L5 and counted; no errors |

## Other checks
| Check | Result | Evidence |
|---|---|---|
| Stats after the full run | PASS: 100 of 100, 280 of 300 stars (20 x 14), streak 1, 43 min | shots/x-stats-before.png |
| Daily puzzle (Tango 4 on this date) | PASS: opens and solves; streak 0 to 1 after a reset | shots/x-daily2-start.png, x-daily2-end.png, x-home-daily2.png |
| Reset, "Keep them" | PASS: progress unchanged | saved data read before and after |
| Reset, "Erase" | PASS: stars, tutorials, streak, time all zero, also after reload | shots/x-reset-dialog.png, x-stats-reset.png |

## Bugs, most severe first
1. **Medium, confirmed: the daily puzzle lets you skip locked levels.** After a reset, solve the daily (Tango 4) and press "Next level": Tango 5 opens and is playable, while the Tango map shows levels 2, 3 and 5 locked. The next-level button does not check the lock (lib/app/play_screen.dart:350). Evidence: shots/x-next-after-daily.png, x-tango-map.png.
2. **Low, not confirmed on the live page: Bridges, a tap in the middle of a gap may not draw the intended bridge.** The tutorial and hint hand point at that middle spot. In the Flutter recording test, such taps did not register the intended move on levels 3 and 5; tapping the two islands worked every time. The likely cause is two possible bridges crossing there, which I have not checked.
3. **Low, may be intended: hints refill after a level is cleared.** Replaying a cleared level gives 3 new hints (lib/core/progress.dart:129).

## How this was tested, and limits
- The taps for each level were recorded from the levels' stored solutions by a test run on GitHub (branch `qa/smoke`, test files only), then replayed on the live page. This shows each stored solution works by touch; it is not a blind solve.
- Stars and tutorial completion were read from the page's saved data. Screenshots are in build/smoke/shots/, raw results in build/smoke/results.json.
- Memory: the 1.5 GB rule was relaxed on request to a 350 MB floor. One browser per game, closed afterwards.
- Early attempts clicked into wrong screens because of the test script (scrolling and slow loading). Those results were discarded and the games rerun.
- Not covered: sound, vibration, animation smoothness, real touch input, a real phone, the Poster screen, and the streak across two days.
