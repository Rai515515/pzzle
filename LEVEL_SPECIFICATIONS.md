# PZZLE Level Specifications

This file contains the formal first campaign, authored before its engine. “Par” is the accepted reference action count, not an optimality claim. Every witness will be replayed by the gameplay engine and a separate verifier before the campaign is exposed in the app.

## 01 — Switchyard

### Common rules

- Board is an orthogonal miniature rail map. Track ports are N/E/S/W. Straight/curve track rotation turns ports clockwise. A dispatch advances all unheld trains one connected edge simultaneously.
- A train entering a junction follows its current route plan keyed by its entry side. A crossing continues straight. A route with no reciprocal rail, wrong station, same-cell collision, or edge swap loses with a specific explanation.
- Trains remain stopped at their matching station. A held train does not move on dispatch. Undo reverses any valid action. Reset restores all orientations, plans and trains.
- Controls: tap a rotatable track to rotate; tap a junction to change plan; tap a train to hold/release; tap Dispatch to advance one tick. Buttons show accessible labels and keyboard shortcuts.
- Reference par counts each rotation, plan change, hold/release and dispatch as one action. It is a verified authored witness length; the UI does not claim minimum possible par.

### Level 1 — First Departure (difficulty 1)

- Initial state: three cells in a row at `(0,1)`–`(2,1)`. Red starts at the west rail facing east. Middle tile is a vertical straight (N/S), rotatable. Red platform is east of it.
- Objective: deliver red to the red platform.
- Constraints/actions: rotate middle track; dispatch. No switch, second train, or hazard.
- Strategy: rotate middle once clockwise to connect W/E, then dispatch twice.
- Verified witness target: `rotate:middle, dispatch, dispatch` (par 3).
- Expected failure: dispatch while unaligned derails at middle.
- Coverage: rotation, movement, matching station.
- Hints: “The middle piece connects north and south…”; then explicit rotate-and-dispatch instruction.

### Level 2 — Two Destinations (difficulty 2)

- Initial state: red travels east along row 2 from `(0,2)` to red station `(4,2)`. Blue travels south from `(2,1)` through a four-way straight crossing at `(2,2)` to blue station `(2,4)`. Blue is one edge closer to the crossing.
- Objective: park both trains at their matching stations.
- Constraints/actions: synchronized dispatch only; both trains move in the same tick.
- Strategy: allow blue to clear the crossing before red arrives; the offset start distances create a safe crossing schedule.
- Verified witness target: four dispatches (par 4).
- Expected failure: if both trains enter the crossing on the same tick, same-cell collision.
- Coverage: multiple trains, crossings, synchronized movement, collision rules.
- Hints: count edges to the crossing; blue starts closer and clears first.

### Level 3 — Junction Problem (difficulty 3)

- Initial state: red approaches a three-way fork from west. Fork has east and south exits. East exit leads to red station; south exit leads to a blue station and is wrong for red. Initial route plan sends west-entry trains south.
- Objective: set the fork to send red east and deliver it.
- Constraints/actions: one junction plan change and dispatches.
- Strategy: dispatch twice to the fork, change plan 1 to plan 0, then dispatch twice.
- Verified witness target: two dispatches, one switch action, two dispatches (par 5).
- Expected failure: unchanged plan reaches a wrong-color station and ends the attempt.
- Coverage: junction switching, branch selection, wrong destination feedback.
- Hints: count two edges to fork; plan 0 maps west entry to east.

### Level 4 — Timed Crossing (difficulty 4)

- Initial state: red approaches a central fork from the west and must turn north to its platform. Blue approaches from the south and must turn east. The fork plan is already correct. Both trains are two edges away and would enter the same junction on the same tick.
- Objective: stagger the arrivals so each train can use the fork safely.
- Constraints/actions: hold/release a train; synchronized dispatch.
- Strategy: hold blue, dispatch once, release it, then dispatch four times. Red enters first; blue follows one tick behind.
- Verified witness target: par 7. Alternate witness holds red instead for the first tick.
- Expected failure: both trains reaching the fork on one dispatch causes a same-cell collision.
- Coverage: timing, signal control, turn routing, collision prevention.
- Hints: both trains are equally far from the fork; hold one for the first tick.

### Level 5 — Central Station (difficulty 5)

- Initial state: red starts west of a west fork, blue starts east of an east fork. Forks are connected by a shared central track. Red exits north from east fork to the north platform; blue exits south from west fork to the south platform. Both forks begin on plan 1; plan 0 contains the intended entry-to-exit routes.
- Objective: deliver both trains through the shared corridor to separate platforms.
- Constraints/actions: two plan changes; hold/release; dispatch. Trains approach from opposite ends, so they cannot use the shared center segment simultaneously.
- Strategy: hold blue, change both junctions to plan 0, dispatch red through the shared section and out of east fork, release blue, then dispatch blue through the cleared section and out of west fork.
- Verified witness target: par 16, with symmetric alternate witness holding red instead.
- Expected failure: both trains active into the common center causes a collision; a plan left on 1 sends traffic to a non-goal branch.
- Coverage: two switches, opposing routes, signals, shared-track scheduling, collision prevention.
- Hints: set both plans first; reserve the shared corridor for one train at a time.

## Other game types

The remaining 95 specifications will be added by milestone before their engines or levels are implemented. `GAME_MECHANICS_REFERENCE.md` contains their current deterministic rule proposals; each proposal must be refined with concrete board data and a verified witness before its campaign is coded.
