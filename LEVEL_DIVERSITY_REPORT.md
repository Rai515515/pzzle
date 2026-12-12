# PZZLE Level Diversity Report — Current Reconstruction

**Scope:** Implemented Switchyard campaign only.  
**Automated structural check:** Each level’s complete configuration differs; direct verifier replays every authored primary and alternate witness.  
**Human playtest:** Not performed; the sandbox cannot run the app in a browser or emulator.

| Level | Main reasoning | Distinguishing structure | Mechanic coverage | Risk |
|---|---|---|---|---|
| First Departure | Correct a misoriented rail before dispatch | Three-cell straight route, one vertical track | rotation, movement, destination | Deliberately simple tutorial. |
| Two Destinations | Notice offset arrival times | Orthogonal straight crossing, one train starts closer | multiple trains, collision rule | One correct action type; teaches synchronous advancement. |
| Junction Problem | Change a route plan at the fork | One three-way branch with a wrong-color terminal branch | junction plan, route selection | One switch action; deliberate mechanic introduction. |
| Timed Crossing | Stagger two turning routes with a signal | Perpendicular approaches feed routes through a planned fork; both start equally far | holds, junction turns, timing | Two symmetric 7-action witnesses, explicitly preserved. |
| Central Station | Reserve shared track for opposing trains | Two configurable junctions linked by a common segment and separate vertical destinations | multiple switches, opposing flows, holds, scheduling | Primary witness 16 actions; symmetric alternative holds the other train. |

Level 2 and 4 both teach collision avoidance, but their configurations and strategies differ: level 2 is a straight crossing cleared by a start-distance offset; level 4 is a turn-routing fork where explicit holding creates the offset. Level 5 adds opposing routes through two switches and a longer shared corridor, rather than scaling board size alone.

**Counts:** 5/5 distinct full configurations; 5/5 primary witnesses verified; 2 known alternate witnesses verified; 0 symmetry/near-duplicate claims beyond this small authored family. The independent verifier confirms validity and completion but par is the accepted witness length, not an optimality proof.

A diversity report for all 100 levels is incomplete. Rows for the other 19 game types remain planned, not assessed. Final human difficulty and fairness judgment requires playtesting once a browser/device runtime is available.
