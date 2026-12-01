# Diagnosis EE 1550 — Jenkins #111 sole failure (`fox vision: out of phase, the Keeper is not seen the ordinary way`, detail `engaged=true bossState=stalk monsterVisible=true familiarSeen=true`) on THE PILLAR (demo102) — RESULT

## Verdict (summary)
**ESTABLISHED — candidate (a) pin-to-check gap, made fatal by a (c)/(d) pin defect: the pin and the check are two separate CDP evaluates, and the pin resets `m.boss.state` to `"guard"` — the one boss state whose very next `_guardianTick` transition re-engages.** The demo102 pin (cdp_test3.mjs L1797) and the reading evaluate (L1798) are consecutive `await evalJs(...)` calls with **nothing between them in harness code** — no sleep, no waitFor — so the gap is exactly one CDP `Runtime.evaluate` round-trip. In that window the page's independent 650 ms subspace interval (game3.js L12043–12062) fired once: at pin exit the boss state was deterministically `"guard"` (the pin set it, or `_guardianTick` creates it as `"guard"`), the fox stands at Chebyshev distance 2 from the Keeper's post (≤ wake radius 6), and the guard branch (world.js L2620–2623) is the **only** transition in the code that sets `boss.state="stalk"` and `m.engaged=true` together — exactly the FAIL-line detail. The check evaluate itself is synchronous (pin of `phase` + reads in one IIFE), so no tick could interleave inside it; `engaged=true` at read time therefore proves the tick landed in the pin→check gap, after the pin had taken effect. Instance identity (b) is **excluded** and the pin's field paths are **correct** (§3). This also explains why the glimpses sibling leg passes with the same two-evaluate shape: its pin does **not** reset the boss state, and the `stalk` branch never re-sets `engaged` — a gap tick there is harmless (§4).

**Recommended next tick: harness pin BUILD (demo103, harness-only)** — fold the pin into the check evaluate itself (one synchronous evaluate: find → pin → read → detail) and drop the `boss.state="guard"` reset (§6). No blind re-test: re-running demo102 unchanged re-rolls the same one-round-trip race.

Evidence class: read-back (hub files + Jenkins #111 console read hub-side via builders-token REST; token read hub-side only, never printed/recorded — length 34 only). No code edited, no Jenkins triggered, no tests re-run, nothing committed/pushed/stamped/staged, no awsbox contact. Hub work via scripts in this directory (hub-diag1–5.sh / run-diag1–5.sh; outputs diag1–5.out). Diagnosis executed EE 1549–1550 (hub clock 2026-11-29T12:40:32-06:00, EE_NOW 1549; completed EE 1550).

## 1. Recon (hub-side, aletheia-core, diag1.out) — ALL MATCH
- Fetch exit 0; branch `exo`; ~/nf-repo HEAD == origin/exo == ls-remote == `f3aaf6dd530ab4ba20d0cbd69ab45a40de526813` ("demo102: THE PILLAR — harness pin/instrumentation build") — exo did not move.
- Tracked dirty: **0** (untracked only the pre-existing set: builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh).
- REBASE-NEEDED grep across top-level *.md in ~/nf-repo: **0 total** (BUILD-QUEUE.md, JOY-BANTER-DRAFT-EMISE.md, JOY-BANTER.md, MR-ENTRY.md, README.md — each 0).
- builds/demo102/index.html: **6,280,784 bytes**, sha256 `8941428b72735f8a70f60e0b1bb8883dd82da827eed3dc50f9fb48fa7cac7fe5` — MATCH to expected. demo102 cdp_test3.mjs sha256 `cf05b16a4e770d78db4657a9a5441cfee85aea5dde7812e4192be852c4406df1` (demo101's: `9b091818…`).
- Jenkins #111 read-back (diag1.out): **FAILURE**, duration **381,954 ms**, params TREE=builds/demo102, HARNESS=cdp_test3.mjs, PORT=9596. Console L205–214 (fox-vision section): every sibling passes; sole FAIL at L208, verbatim: `FAIL  fox vision: out of phase, the Keeper is not seen the ordinary way engaged=true bossState=stalk monsterVisible=true familiarSeen=true`. Summary L307–308: `264 passed, 1 failed`. (TEST facts from EE 1548–1549: unit 1896/0 green.)

## 2. The pin code verbatim (demo102 cdp_test3.mjs, diag2.out)
The demo101→demo102 harness diff is confined to the strike instrumentation (L1119–1145 region) and this leg (L1784–1801 region); `diff -rq` shows cdp_test3.mjs is the **only** differing file between the trees. The leg, absolute line numbers:

```js
1782  const guardianId = await evalJs(`(() => {
1783    let g = NOVA_FOX3.sub.monsters.find((m) => m.alive && m.kind === "guardian");
1784    if (!g) g = NOVA_FOX3.sub.spawnMonster("nova", 27, 19, "guardian");
1785    return g.id;
1786  })()`);
1787  // EE1547 pin (EE1546 diagnosis S7; EE1502 S6 second failure of
1788  // this name, Jenkins #99/#110): … Put the Keeper back into the leg's premise
1789  // state first, exactly as the glimpses leg below does (clear
1790  // engaged/aggro, glimpse phase), and reset the boss record to
1791  // "guard" when one exists.
1797  await evalJs(`(() => { const m = NOVA_FOX3.sub.monsters.find((x) => x.id === ${guardianId}); if (m) { m.engaged = false; m.aggro = false; m.phase = 1; if (m.boss) m.boss.state = "guard"; } return !!m; })()`);
1798  const oopDiag = await evalJs(`(() => { const m = NOVA_FOX3.sub.monsters.find((x) => x.id === ${guardianId}); if (!m) return { missing: true, pass: false }; m.phase = 1; const vis = NOVA_FOX3.sub.monsterVisible(m); const fam = NOVA_FOX3.familiarSeen(${guardianId}); return { engaged: m.engaged, bossState: m.boss ? m.boss.state : null, vis, fam, pass: !vis && !fam }; })()`);
1799  check("fox vision: out of phase, the Keeper is not seen the ordinary way",
1800    oopDiag.pass === true,
1801    `engaged=${oopDiag.engaged} bossState=${oopDiag.bossState} monsterVisible=${oopDiag.vis} familiarSeen=${oopDiag.fam}`);
```

Pin fields as intended: `m.engaged=false, m.aggro=false, m.phase=1`, and boss state to `"guard"` — all present and syntactically on the real object (§3c).

## 3. Candidate discrimination
### (a) Pin-to-check gap — ESTABLISHED as the window
- L1797 and L1798 are **separate** `evalJs` calls. `evalJs` (cdp_test3.mjs L111–126) is one CDP `Runtime.evaluate` over the websocket per call (`send`, L79–110). Between the pin's return and the check's dispatch the harness executes **nothing else** — no `sleep`, no `waitFor`, no key event (diag2.out, L1797→L1798 adjacent). The measured gap is therefore exactly **one CDP round-trip** (pin response → Node continuation → check request → page execution). Its wall-clock length is not in the transcript, but it is nonzero by construction, and #111 was a slow run (381,954 ms vs the 321,7xx ms #107–#109 cluster), which inflates round-trips.
- The page does not pause for CDP: subspace ticks run on `setInterval(..., 650)` (game3.js L12043–12062, diag5.out) calling `sub.tick(...)`, independent of the harness.
- Inside the check evaluate (L1798) everything is one synchronous IIFE: `m.phase = 1`, then `monsterVisible`, `familiarSeen`, and the `engaged`/`bossState` reads. A `setInterval` callback cannot run during synchronous JS execution, so the state the check read was the state **on entry** to that evaluate — i.e. the pin had already been overwritten before the check began. The race window is strictly pin-return → check-entry.

### (b) Instance identity — EXCLUDED
- Pin (L1797), check (L1798), and the id source (L1782–1786) all resolve the monster the same way: `sub.monsters.find((x) => x.id === guardianId)`, with `guardianId` captured once. No spawn, respawn, or re-find-by-kind occurs between pin and check (no code at all runs between them harness-side; page-side, the tick's reaper/spawner does not remove a living guardian or reassign ids). The check did not report `missing: true` — it found the monster and read a coherent boss record. Same instance.

### (c) Pin defect — fields/placement CORRECT; one substantive defect: the `"guard"` reset (see (d))
- Field paths are the real ones: `m.boss.state` is the boss state field (world.js L2616–2617: `if (!m.boss) m.boss = { state: "guard", … }; const b = m.boss;`; guardian strike gate reads `m.boss.state === "exposed"`, world.js L590), and `m.engaged` is the field `monsterVisible` reads (world.js L2431). The check reads the **same** fields the pin wrote and reported `bossState=stalk` — a value the pin never wrote — proving pin and check address the same record.
- No silent error: `evalJs` throws on `exceptionDetails` (L121–124); a throwing pin evaluate would have aborted the section and no check line would print. The check printed, with detail. The pin's `return !!m` is discarded by the harness (a minor robustness gap — the pin's success is unasserted — but not the failure mechanism: had the pin's find returned null, the check's identical find would have reported `missing`).
- Placement is as intended: pin immediately before the check evaluate, in the intended leg. The defect is architectural, not clerical: the premise is asserted in a **different evaluate** from the reading, and the boss reset chooses the re-arming state.

### (d) State machine — ESTABLISHED as the mechanism that fired in the gap
- `_guardianTick` (world.js L2615–2631, diag4.out): called for every guardian on every subspace tick (world.js L1762, unconditional — `_fightTick` is gated on `engaged || aggro`, `_guardianTick` is not). Guard branch verbatim:
```js
2620    if (b.state === "guard") {
2621      if (distC <= 6) {
2622        b.state = "stalk"; b.t = 0;
2623        m.engaged = true; m.phase = 0;
```
- Geometry: fox placed at blocks (52.5, 5.01, 35.5) → Life cell (26,17); Keeper post (27,19); `distC = max(|26−27|, |17−19|) = 2 ≤ 6`. The transition fires on the **first** tick after the pin, regardless of how short the gap is, provided a tick boundary falls inside it.
- Signature uniqueness: transitions into `"stalk"` exist at L2622 (guard→stalk, **sets `engaged=true`, `phase=0`**) and L2675 (exposed→stalk, does **not** touch `engaged`). The detail pair `engaged=true + bossState=stalk` matches only the guard→stalk transition. At pin exit the boss state was `"guard"` by construction (pin wrote it if a boss record existed; if none existed, L2616 creates it as `"guard"` on that same tick, which then takes the same branch). So the firing tick necessarily took guard→stalk in the gap.
- Consequences in the check: `monsterVisible` (world.js L2428–2444): `if (m.engaged) return true;` (L2431) precedes the generic `return m.phase === 0;` — hence `monsterVisible=true` despite the check's own `phase=1`. `familiarSeen` (game3.js L6951–6952) is `sub.monsterVisible(m) || visionReveals(m)`; Fox Vision was not yet on in this leg (the N-inside-Hall check follows), so `familiarSeen=true` follows from `monsterVisible=true` alone — no second mystery. The `NOVA_FOX3.familiarSeen(id)` wrapper (game3.js L13235–13237) finds by the same id.

## 4. Why the glimpses sibling survives the same shape
The glimpses pin (L1825) is also a separate evaluate from its check (L1826–1828), but it sets only `engaged=false; aggro=false; phase=1` — **no boss reset**. By that point in the section the Keeper's boss is already in `"stalk"` (it engaged during the section's own waits), and the stalk branch (L2637–2654) never sets `engaged` — so a tick in its pin→check gap leaves the premise intact, and its check evaluate re-pins `phase=1` before reading. The out-of-phase pin's `"guard"` reset is precisely what converted a harmless gap tick into a fatal one. (The glimpses leg's shape is still latently racy in principle; §6 hardens it opportunistically, but it is not this failure.)

## 5. PILLAR on-path — NO (unchanged; nothing in this reading contradicts EE 1546 §5)
The leg's subjects are kind `guardian` (Keeper) only; the transitions and reads above (`_guardianTick` guard branch, `monsterVisible` L2431 engaged branch / L2444 generic phase rule) are pre-existing guardian paths. The PILLAR delta's visibility line (world.js L2439, `if (m.kind === "pillar") …`) is kind-gated and never executes for a guardian. **THE PILLAR delta is not on this leg's path.**

## 6. Classification + recommended next tick
- **Classification: ESTABLISHED.** (a) is the window (two evaluates, one CDP round-trip, independent 650 ms tick), (d) is the firing mechanism (guard→stalk at distC 2), and the pin's `boss.state="guard"` reset is the (c)-class defect that armed it. (b) excluded; pin fields/placement verified correct. No further instrumentation is needed to resolve this question — the #111 detail string plus the code uniquely identify the transition.
- **Recommended next tick: producer harness pin BUILD** (fresh tree demo103, harness-only, no game-code change, no PILLAR delta change), scoped precisely:
  1. **Out-of-phase leg: delete the separate pin evaluate (L1797) and fold the full pin into the check evaluate (L1798)** — one synchronous evaluate that finds the monster by `guardianId`, sets `m.engaged = false; m.aggro = false; m.phase = 1;`, then reads `monsterVisible` / `familiarSeen` / detail fields in the same IIFE. A subspace tick cannot interleave inside one evaluate, so the premise holds by construction.
  2. **Drop the `m.boss.state = "guard"` reset entirely** — it re-arms the wake transition and serves no premise purpose once pin and read share an evaluate. Keep the detail string (`engaged`, `bossState`, `monsterVisible`, `familiarSeen`) as-is; under the single evaluate it reports the pinned state.
  3. **Opportunistic, same-pattern hardening of the glimpses leg:** fold its L1825 pin into its first check evaluate (L1827) the same way. (Its second conjunct, the `monsterLit` waitFor, is frame-driven and out of scope.)
  4. Then THE PILLAR returns to TEST (unit + ONE Jenkins trigger) in the tick after the BUILD. No MERGE-READY until a full TEST completes green vs the #107 baseline (265/0).
- Reporting note for the coordinator: this is the same fox-vision name failing a third time in the lineage (#99, #110, #111), now with its mechanism established at the transition level; the EE 1547 pin narrowed the race from the placement→check span to a single CDP round-trip but, via the `"guard"` reset, kept it fatal. This diagnosis itself sends no message.
- Rulings preserved: the Lance stays unruled/dormant, token parameters (n)/(o) keep draft behavior, price is $6 via Gumroad only — nothing in this diagnosis touches them.
