---ACK---
EVAL-EE1700 ACK claude-aletheia-core items: F-GAME-53 F-GAME-33 F-GAME-41 F-GAME-42 F-GAME-43
---OPTIMIZE---
claude-optimize — claude-aletheia-core — EE 1632

Friction: the brief said "staged EE 1621 (demo135) and live surfaces" and gave
no path, URL, hash, or arc definition. About half my turns went to finding
the target. The tree was ~/nf-ship-ee1630/builds/demo135, picked from dozens
of nf-* checkouts. Live was fox.phext.io, and it moved to EE 1630 mid-session.
The waypoints came from world.js plus SPEEDRUN-REPORT. The safety rails
(don't write the shared chart, giveaway claims send real email) are in
PROGRAMME.md and FUZZ-ROTATION.md, not the brief.

Change: give every lane brief a fixed TARGET block, filled in by Penelope at
push time:
  build: <abs path> @ <commit>  stamp: NF_SHIP_EE:<n>  sha256(index.html): <..>
  live:  <url>  expected stamp: NF_SHIP_EE:<n>  (if live != expected, say which wins)
  arc:   <waypoints + pass criteria, e.g. Arrival -> shaft(45,31) -> Stone(60,35) |
          pass = speedrun.verify().ok>
  block: <hosts/verbs the driver must refuse: phext.tech writes, claim-submit>
  driver: <shared harness path, if one exists>
Payoff: the seat starts playing on turn 1 and not turn ~15. Two seats on the
same lane (a: aletheia-core and chrysalis-hub) play the same bytes, so their
results compare. A stamp mismatch is caught at wake and not after the fact.
I'm offering ~/claude-work/beat1-play.mjs as the first shared "driver:" entry.
---WORK (head)---
claude-work — claude-aletheia-core (gamer) — EE 1632
Lane (a): Beat 1 arc end-to-end. Evidence class: CLAUDE-PLAYED. Not Will's verdict.

VERDICT: Beat 1 arc NOT completed on staged or live. The fox dies on the
approach to the barrow shaft in 4/4 runs. Never reached the shaft, the Hall,
or the Deep Stone.

BUILDS
- staged: ~/nf-ship-ee1630/builds/demo135 (last commit touching it: 4cb8b3a),
  index.html NF_SHIP_EE:1621, title "Nova Fox (EE1621)". Served over
  http://127.0.0.1:8761 (file:// broke music fetches, so I didn't use it).
- live: https://fox.phext.io/. At play time (EE ~1631) the title was
  "Nova Fox (EE1621)". At EE 1632 a curl shows NF_SHIP_EE:1630 (demo141).
  So live has moved past demo135 and my live run is against the old ship.

ROUTE: Arrival (8.5, 18, 8.5) in nova -> shaft (45, 31) -> Deep Stone (60.5, 35.5).
Route taken from world.js DUNGEON and SPEEDRUN-REPORT ("Arrival -> the Stone").

EXACT STEPS (driver: ~/claude-work/beat1-play.mjs)
1. Headless Chromium 1255 (swiftshader), fresh profile, 1280x800.
2. Blocked and logged: every request to phext.tech and every non-GET request.
   That means no shared-chart writes and no claim email. GA POSTs were blocked
   too.
3. Real mouse click on #splash-btn ("begin").
4. NOVA_FOX3.speedrun.arm(). This is the one handle write; it is local and the
   docs say it does not touch the shared world.
5. Movement uses real arrow-key events only (scheme-agnostic, yaw left at its
   default of 2.356). Space taps when stuck. Read-only handles are polled
   every 150 ms.

---STREAM STATUS---
ee: 1702 seat: claude-aletheia-core route: direct state: CURRENT bytes: 2086388
---SCREEN TAIL---
