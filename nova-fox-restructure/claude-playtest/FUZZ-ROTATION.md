# Nova Fox — Fuzz Rotation for the Claude Tester Seats

**Design stamp: EE 1624** (2026-11-29, CST)
**Programme:** Claude playtest programme — fuzzing runs **between** playtest assignments, never instead of them.
**Target build at design time:** staged build **EE 1621 = demo135**, `wbic16/nova-fox@exo` (demo tree).
**Audience:** the four Claude tester seats on ranch nodes, reached via `/chat` mailboxes on aletheia-core. A seat must be able to execute a run from this document alone, with no further questions.
**Companion rules:** fixture-first is governed by `~/workspace/nova-fox-restructure/ACCEPTANCE-FIXTURES.md` (EE 1239 rule: every reported failure becomes an executable fixture **before** its fix is dispatched). This document applies that rule to fuzz hits.

> Terminology rule: the word banned by Will at EE 1360 does not appear in this document and must not appear in any run log, hit report, or mailbox message produced under it. An intermittent failure is a failure whose **cause has not yet been found**. The seed discipline in §4 exists to find it.

---

## 1. Purpose and scope

Playtests exercise the paths a player would plausibly take. Fuzzing exercises the paths nobody would plausibly take — in volume, deterministically, and replayably — so that crashes, hangs, softlocks, and state corruption are found by a tester seat on a staged build, not by a player on the live site.

In scope, four families only:

| ID | Family | One-line definition |
|---|---|---|
| F1 | Randomized input sequences | Movement keys, mouse, action keys, random durations |
| F2 | Portal-tune fuzzing | Random tunes and near-miss tunes around the ruled codes, typed into the portal dial |
| F3 | Dialog-interaction fuzzing | Open every dialog, click into fields, type random strings, dismiss / re-open rapidly |
| F4 | Realm-crossing fuzz | Repeated portal crossings, crossing during combat / movement, crossing at realm boundaries |

Out of scope: performance benchmarking, visual / screenshot diffing, multiplayer / shared-world behaviour, account creation, and anything listed in §8 (Safety rails).

---

## 2. Seats, families, and ownership

There are four tester seats, referred to in logs only as `T1`, `T2`, `T3`, `T4` (the seat's mailbox identity on aletheia-core is recorded in the run header, §5.3 — never a personal name in the log line itself).

- Each seat owns **one family per rotation cycle** (§6). Ownership means: that seat runs that family's runs that cycle, triages that family's hits that cycle, and files that family's hit reports that cycle.
- Ownership **rotates** every cycle (§6.2), so over four cycles every seat has run every family. No family is ever left without an owner, and no seat runs two families in the same cycle.
- A seat never fuzzes a build it also produced in the same cycle. If a seat's other work touched the staged tree, that seat says so in its cycle report and the coordinator reassigns its family for that cycle.

---

## 3. How a run is driven

### 3.1 Target: served build tree only

A run is driven against **a served copy of the staged build tree**, exactly one of:

1. **Preferred — hub-served copy:** a byte-identical copy of the staged demo tree served from aletheia-core over the tailnet by a plain static server (the pattern already used for playtest previews: `python3 -m http.server <port>` on the hub, directory = the copied staged tree). Record the served URL in the run header.
2. **Fallback — awsbox staged tree:** the staged build on awsbox at `~/fox-phext-launch/site/`, served (not opened as `file://`) by a static server on awsbox and reached over the tailnet.

Rules that apply to both:

- **Serve, never `file://`.** The game must load over HTTP exactly as a player loads it. A result obtained from a `file://` load is not a run result.
- **Verify the bytes before the first run of a cycle.** Compute SHA-256 of the served `index.html` (fetch the served body and hash it) and compare it against the SHA-256 of the staged tree's `index.html`. Mismatch = do not run; report the mismatch to the coordinator as a staging defect. Record both hashes in the cycle report.
- **Record the build stamp before any input is sent.** Read `NF_SHIP_EE` from the loaded page (the build stamp carried on the served build) and record it verbatim. If the stamp cannot be read, the run does not start: outcome is not recorded, the seat reports `BUILD-STAMP-UNREADABLE` with the served URL and the served-body hash. Never substitute the expected stamp (1621 at design time) for a read stamp — expected and read are both recorded in the run header, and a difference between them is itself a finding.
- **One build per cycle.** All runs in a cycle target the same served tree and the same read `NF_SHIP_EE`. If a new build is staged mid-cycle, the cycle finishes on the old build; the new build starts a new cycle. Seeds are never carried across builds as if they were comparable — a seed replayed on a different build is a **new** run with a new log line that names the old seed in its header notes.

### 3.2 Driver: headless Chromium + scripted input injection

- Browser: **headless Chromium**, one fresh browser profile per run (no carried cookies, no carried `localStorage`, no carried save). Profile directory is per-run scratch on the seat's ranch node and is deleted after the run's artifacts are collected, except on a hit (§7.2).
- Driving interface: **CDP** (Chrome DevTools Protocol), the same class of harness as the game's own shipped CDP e2e. The seat's driver script:
  - loads the served URL;
  - waits for boot to settle (first frame rendered **and** the heartbeat probe of §3.4 advancing) before sending any fuzz input;
  - injects all input as **synthetic trusted-path events** through CDP (`Input.dispatchKeyEvent`, `Input.dispatchMouseEvent`, and text insertion through the same path a keyboard takes) — never by calling game functions, never by editing game state, never by dispatching hand-made DOM events that bypass the input path the game actually listens to. Fuzzing the input *surface* is the point; reaching under it invalidates the run.
  - captures, from t=0 of page load: console messages, page errors (`Runtime.exceptionThrown`), failed network requests, and the observer stream of §3.4.
- **No human in the loop during a run.** A seat supervises between runs, not inside one. If a seat intervenes mid-run for any reason other than a safety stop (§8), the run is void: log it with outcome omitted, note `VOID-INTERVENED`, and start a new run with a new seed.
- Rendering: use the node's normal headless Chromium configuration. Record in the run header whether rendering was GPU or software (SwiftShader). A frame-rate observation from software rendering is a property of the rig, never a finding about the game.

### 3.3 Action model

Everything a driver sends is an **action**. The action stream — not wall-clock time — is the unit a seed determines (§4).

- An action is one of: `key-down`, `key-up`, `key-tap` (down+up as one action), `mouse-move`, `mouse-down`, `mouse-up`, `mouse-click`, `wheel`, `text-insert` (one string, however long, is one action), `wait` (a duration drawn from the PRNG, §4.2), `observe` (a forced observer sample, §3.4 — costs an action so sampling points are seed-determined too).
- Every action carries its **step index** (0-based, sequential, no gaps). Step index is what `first-divergence step` (§5) refers to.
- Between actions the driver waits the PRNG-drawn inter-action delay for that step (§4.2). The driver never "speeds up" a replay by dropping delays on timing-sensitive families (F2, F4); a shortened replay is a different run.
- Action budget is a hard stop, not a target to exceed: when the budget is spent, the driver stops injecting, takes a final observer sample, closes the page, and writes the log line.

### 3.4 Observing game state

The observer samples state **every 500 ms of wall time** and on every `observe` action, whichever comes first, from page load to page close. Each sample records, as far as the build exposes them:

| Field | Source / meaning |
|---|---|
| `t_ms` | Milliseconds since page load (driver clock) |
| `step` | Step index of the most recently injected action |
| `frame` | `requestAnimationFrame` counter installed by the driver before page scripts run; must be monotonically non-decreasing |
| `tick` | Game tick / heartbeat value if the build exposes one; otherwise the `frame` counter is the heartbeat |
| `realm` | Current realm identifier as displayed / exposed by the game |
| `pos` | Player position (x, y, and z if the build uses it) |
| `score` | Score / progress counters as displayed / exposed |
| `inventory` | Inventory contents summary (item ids + counts) as displayed / exposed |
| `dialog` | Identifier of the currently open dialog, or `none` |
| `console_err_count` | Cumulative console error count at sample time |
| `page_err_count` | Cumulative page error count at sample time |

If a field is not exposed by the build, the sample records it as `UNEXPOSED` — never as a guessed or default value. A field that is `UNEXPOSED` for a whole cycle is reported in the cycle report as an observability gap; it is not silently dropped from the sample format.

Anomaly and failure detection, evaluated on every sample:

1. **Crash** — the page process dies, the target closes unexpectedly, or a page error leaves the page unable to advance frames for the remainder of the run. Console errors alone are **not** a crash (see outcome `console-error`, §5.2).
2. **Hang** — heartbeat stops: `frame` (and `tick`, if exposed) does not advance across **10 consecutive samples (5 s)** while the driver is still injecting or waiting. On detection: stop injecting, wait one further 5 s window, sample again. Still no advance = hang confirmed; capture a final sample, a screenshot, and the full console / page-error capture, then close.
3. **Softlock** — the game is alive (heartbeat advancing, frames rendering) but the **observable game state does not change**: across a **30 s window** (60 samples) in which at least 20 actions were injected, `realm`, `pos`, `score`, `inventory`, and `dialog` are all bit-identical in every sample, **and** a directed escape probe at the end of the window (the family's documented escape actions — for F1: each movement key tapped once; for F3: the dismiss control; for F2/F4: a known ruled tune) also produces no state change. Alive-but-unresponsive without the escape probe is recorded as `suspected-softlock` in the notes, not as outcome `softlock`.
4. **State anomalies** — any of, at any sample:
   - `pos` contains `NaN`, `Infinity`, or `-Infinity`, in any component;
   - `pos` is outside the current realm's world bounds (where bounds are known from the build; where bounds are not known, a position more than 10× the realm's spawn-to-farthest-landmark distance from spawn is recorded as `pos-far`, an anomaly candidate for triage, not an asserted out-of-world);
   - `score` decreases without a family action that can spend it, goes negative, becomes `NaN`, or changes by more between two samples than the maximum the injected actions in that interval could produce;
   - `inventory` contains an unknown item id, a negative or non-integer count, a duplicated unique item, or an item the run's action stream could not have obtained;
   - `realm` is an identifier not in the build's realm table, or changes without a portal action in the preceding interval;
   - a dialog is open that no action opened, or two dialogs report open at once.
   An anomaly ends the run at the sample where it is first observed (stop injecting; preserve artifacts, §7.2). The first sample exhibiting the anomaly defines the first-divergence step: the step index of the most recent action before that sample.
5. **Console-error run** — the run completes its action budget with no crash / hang / softlock / anomaly, but `console_err_count + page_err_count > 0` at the final sample. The errors are attached to the log; the run is not `clean`.

### 3.5 Run length

Standard run, all families unless the family table below says otherwise:

- **Action budget: 2,000 actions**, or **21 minutes wall time (3 EE)**, whichever comes first. Hitting the wall-time cap before the action budget is recorded in the log notes (`TIME-CAPPED`); it does not change the outcome class.
- Shakedown run (first run of a cycle, and the first run ever, §9): **250 actions / 7 minutes (1 EE)**.

Per-family parameters:

| Family | Action budget | Wall cap | Family-specific parameters |
|---|---|---|---|
| F1 Input sequences | 2,000 | 21 min (3 EE) | Key set: movement (W/A/S/D + arrows), jump (Space), action keys as documented for the staged build (number row, G, F, B, M, V, Esc, Enter), mouse move / click / drag / wheel. Key hold durations drawn from 40–2,400 ms. Mouse targets drawn uniformly over the viewport, with 20% of mouse actions targeted at the canvas centre region. |
| F2 Portal-tune | 1,200 | 21 min (3 EE) | Tune generation in §3.6. Between tunes, the driver returns to a neutral state (close the dial / step away from the portal as the build requires) as PRNG-chosen actions that count against the budget. |
| F3 Dialog | 1,500 | 21 min (3 EE) | String generation in §3.7. **Hard stop at any claim submit button — see §8.3.** Dismiss / re-open bursts: bursts of 2–12 open/dismiss cycles with inter-action delays drawn from 0–150 ms are in-budget and expected. |
| F4 Realm-crossing | 800 crossings max | 28 min (4 EE) | A "crossing" is one completed portal traversal. Crossing attempts are interleaved per §3.8. The run also ends when the action budget implied by its attempts (4,000 actions) is spent, whichever comes first. |

### 3.6 F2 — tune generation

The ruled codes at design time are: **666, 867, 539, 314, 168, 1-4-9**. (If the staged build's ruled set differs, the build's set governs and the difference is a cycle-report finding.)

Each tune in the stream is drawn from the PRNG into exactly one class, with these class weights:

| Class | Weight | Generation |
|---|---|---|
| Near-miss, edit distance 1 | 35% | Pick a ruled code uniformly; mutate exactly one digit (substitute, insert, or delete) |
| Near-miss, prefix / suffix | 15% | A proper prefix of a ruled code, a ruled code plus one extra digit, or a ruled code entered with one digit repeated |
| Ruled code, exact | 15% | A ruled code verbatim — the control class; a crossing is the expected result |
| Random, same length | 20% | Uniform random digits, length drawn from the lengths present in the ruled set |
| Random, other length | 10% | Uniform random digits, length 1–8 |
| Degenerate | 5% | Empty tune (submit with nothing entered), a single digit repeated 1–12 times, or entry interrupted mid-tune by a movement key then resumed |

Entry speed is PRNG-drawn per tune (inter-digit delay 0–900 ms). After each tune the observer records: tune entered, class, whether a portal opened, whether a crossing occurred, and the resulting `realm`. An **exact ruled code that does not open / cross**, and a **non-ruled tune that does open / cross**, are both anomalies (§3.4.4) and end the run.

### 3.7 F3 — string generation

Strings typed into dialog fields are drawn from the PRNG into these classes:

| Class | Generation |
|---|---|
| Empty | Zero-length string (submit / confirm with the field empty is attempted where the dialog offers it — **except** claim submit, §8.3) |
| Short ASCII | 1–16 chars, printable ASCII |
| Long | 256 chars, 4,096 chars, and 65,536 chars (one class, length drawn from those three) — typed via a single `text-insert` action so length, not typing time, is the variable |
| Delimiters & structure | Strings built from `, ; : \| / \ " ' ` `, tab, newline (where the field accepts it), `=`, and phext-relevant separators, in PRNG-drawn combinations |
| Control characters | C0 controls (U+0000–U+001F, excluding the ones the OS / browser reserves and CDP refuses), DEL, and unpaired / boundary Unicode: lone combining marks, RTL marks, zero-width characters, emoji sequences, and digits from non-Latin scripts |
| Format-shaped | Strings shaped like an email address, a URL, a negative number, a very large number (`1e999`), a date, and a ruled portal code — each malformed in one PRNG-chosen position |
| Field-shaped prose | 1–3 sentences of ordinary words (drawn from a fixed 200-word list carried in the driver, so the stream stays seed-determined) |

Every typed string is recorded **in full** in the run's action trace (§4.3) — escaped, length-prefixed — so a hit replays byte-for-byte. Strings are typed only into dialog fields of the staged build. No string is ever an address, credential, or real personal data: the generator's alphabets above contain none, and the driver carries no such data.

### 3.8 F4 — crossing patterns

Each crossing attempt is drawn into one pattern:

| Pattern | Weight | Definition |
|---|---|---|
| Plain repeated crossing | 30% | Cross, then cross back, repeatedly; PRNG-drawn dwell in each realm (0–20 s) |
| Crossing under movement | 25% | Movement key held through the portal plane; direction PRNG-drawn |
| Crossing during combat | 20% | Initiate the build's available combat (at design time: the wisp fight), then cross while combat state is active; if combat cannot be initiated in the current realm, record `PATTERN-INFEASIBLE` for that attempt and draw again — infeasibility is data, not a hit |
| Boundary crossing | 15% | Approach and cross at the portal's edge: entry position offset toward the rim in PRNG-drawn increments, including entries that only partially overlap the portal |
| Rapid re-crossing | 10% | Cross and re-cross with the minimum achievable delay; bursts of 3–15 crossings |

After every crossing the observer records `realm`, `pos`, `score`, `inventory`. Expected invariant: a completed crossing changes `realm` to the portal's destination and places `pos` inside the destination realm's entry region. Anything else is an anomaly (§3.4.4).

---

## 4. Seed discipline

This section is the contract that makes every hit replayable. It is not advisory.

### 4.1 The rule

- **Every run has exactly one seed**: a non-negative integer, recorded in the run header **before** the run starts and in the log line when it ends.
- **The seed fully determines the input sequence.** Given the same seed, the same driver version, and the same build (`NF_SHIP_EE` + served-body SHA-256), the driver must produce the identical action stream: same actions, same order, same parameters, same inter-action delays, same observe points. Wall-clock timing of the *machine* may vary; the *decisions* may not.
- **A hit must be replayable from its seed alone.** "Alone" means: seed + named build + named driver version. No other run artifact (profile, save, network capture) may be necessary to reproduce it. If reproduction needs something else, the seed discipline has been broken and that breakage is reported as a harness defect alongside the hit.
- There is **no unseeded fuzzing**. Exploratory poking around by hand is playtesting, not fuzzing, and is never reported as a fuzz result.

### 4.2 PRNG and stream discipline

- PRNG: **mulberry32** (32-bit state, seeded from the run seed modulo 2^32), implemented identically in the driver wherever it runs. The driver file carries a version string (`FUZZ-DRIVER v<n>`); the version is recorded in every run header. Changing the PRNG, any class weight in §3.6–§3.8, any alphabet in §3.7, or the draw order increments the driver version — old seeds are then replayed only under their recorded version.
- **Single stream, fixed draw order.** All random choices in a run draw from the one PRNG stream, in action order. Per action, draws happen in this order and no other: (1) action kind, (2) action parameters (key / target / string class then string / tune class then tune / pattern), (3) inter-action delay after the action. Skipping a draw because a parameter "didn't matter" is forbidden — the stream position is part of the determinism.
- **Forbidden entropy sources** inside the decision path: `Math.random`, `Date.now`, `performance.now`, OS randomness, network responses, frame timing, and iteration order of unordered collections. Any of these found influencing an action voids the driver's version until fixed and re-versioned.
- Seed derivation for ordinary runs: `seed = EE_start × 10000 + family_number × 100 + run_index`, where `EE_start` is the Exocortical Epoch in which the run starts, `family_number` is 1–4, and `run_index` is 00–99, counted per family per EE in start order. Example: the third F2 run started in EE 1700 has seed `17000202`… written without padding ambiguity as `1700×10000 + 2×100 + 2 = 17000202`. The formula, the EE, and the run_index are all recorded in the run header so the seed can be re-derived, not just copied.
- Collisions (same seed drawn twice for the same family and build) are resolved by incrementing `run_index`; a seed is never re-used for a *different* action stream on the same build. Re-running the **same** seed deliberately is a **replay** (§4.4), not a new run.

### 4.3 Action trace

Every run writes an action trace: one line per step — `step`, action kind, full parameters (typed strings escaped and length-prefixed; tunes as digit strings), drawn delay after the action, and the observer summary at that step if a sample coincided. The trace is the evidence that the stream was seed-determined: replaying the seed must regenerate a trace identical except for wall-clock sample timestamps and the rig-dependent rendering fields.

### 4.4 Replay

- Replay = start a fresh run with the hit's seed, driver version, and build, and let it run to at least the first-divergence step + 100 actions (or to the same outcome, if it comes sooner).
- A hit is **confirmed** when a replay reaches the same outcome class with the same first-divergence step, or reaches the same outcome class at a later step with the trace identical up to the original first-divergence step (timing-sensitive families F2 / F4 only — and the difference in step is recorded, not smoothed over).
- Every hit gets **three replay attempts** before its report is finalised (§7). Three outcomes are possible, all reportable:
  - *Reproduces (3/3 or 2/3 with identical traces to divergence)* — report as confirmed.
  - *Reproduces with variation* — same outcome class, differing divergence step or downstream trace: report all traces; the variation is part of the hit.
  - *Does not reproduce in 3 attempts* — report exactly that, with all four traces (original + 3 replays). This is a hit whose cause has not yet been found, and it stays **open** in the register until a replay reproduces it or a later build's cycle re-runs its seed (§6.4). It is never closed as transient, never downgraded, and never discarded.
- On a new build, the first cycle re-runs every open hit's seed as a replay before any new-seed runs for that family (§6.4).

---

## 5. Run records: the log line

### 5.1 Format (one line per run, exactly this shape)

```
NF-FUZZ | ee=<EE at run end> | build=NF_SHIP_EE=<read stamp> | demo=<demo id> | family=<F1-INPUT|F2-PORTAL|F3-DIALOG|F4-CROSSING> | tester=<T1|T2|T3|T4> | driver=<FUZZ-DRIVER v<n>> | seed=<integer> | actions=<count injected> | outcome=<clean|crash|hang|softlock|console-error|anomaly> | first_divergence_step=<step index, or -1> | console_errors=<n> | page_errors=<n> | duration_s=<integer>
```

Field rules:

- `build` is the **read** stamp (§3.1), never the expected one.
- `actions` is the count actually injected (≤ budget), not the budget.
- `first_divergence_step` is `-1` if and only if `outcome=clean` or `outcome=console-error` with errors present from page load (in which case the notes name step 0 as the error step — see §5.3). For `crash / hang / softlock / anomaly` it is the step index of the most recent action before the first sample / event exhibiting the failure.
- `outcome` is exactly one of the six classes. If two classes apply, precedence is: `crash` > `hang` > `softlock` > `anomaly` > `console-error` > `clean` — and the second applicable class is named in the notes.
- A void run (§3.2) gets **no** log line; it gets a notes entry in the cycle report. Log lines are for runs whose streams were seed-determined end to end.

### 5.2 Outcome classes

| Class | Meaning |
|---|---|
| `clean` | Budget or wall cap reached; no crash, hang, softlock, or anomaly; zero console errors and zero page errors |
| `crash` | §3.4.1 |
| `hang` | §3.4.2, confirmed by the second 5 s window |
| `softlock` | §3.4.3, including the failed escape probe |
| `console-error` | Run completed; console and/or page errors > 0; no higher class applies |
| `anomaly` | §3.4.4 state anomaly; run stopped at first anomalous sample |

### 5.3 Run header and notes

The log line is the index, not the whole record. Each run also has a header block in the seat's cycle file (`reports/<cycle-id>/<tester>-<family>.md` under this directory), written **before** the run starts (seed, formula inputs, build URL, expected stamp, driver version, budget) and completed after it (read stamp, served-body SHA-256, rendering mode, outcome, first-divergence step, artifact paths, and free-text notes: second outcome class if any, `TIME-CAPPED`, `PATTERN-INFEASIBLE` counts for F4, observability gaps encountered, and for `console-error` runs the first error's text and step).

Example log lines (illustrative values, real format):

```
NF-FUZZ | ee=1626 | build=NF_SHIP_EE=1621 | demo=demo135 | family=F1-INPUT | tester=T1 | driver=FUZZ-DRIVER v1 | seed=16240100 | actions=2000 | outcome=clean | first_divergence_step=-1 | console_errors=0 | page_errors=0 | duration_s=1094
NF-FUZZ | ee=1627 | build=NF_SHIP_EE=1621 | demo=demo135 | family=F2-PORTAL | tester=T2 | driver=FUZZ-DRIVER v1 | seed=16240200 | actions=843 | outcome=anomaly | first_divergence_step=841 | console_errors=1 | page_errors=0 | duration_s=902
```

---

## 6. Cadence and rotation

EE definition (standing): `EE = floor((unix − 1795327200) / 420) + 1`; 1 EE = 7 minutes.

### 6.1 The standing rule: between, not instead

- **Playtest assignments preempt fuzzing, always.** When a playtest assignment arrives for a seat — at any point, including mid-run — the seat stops at the next action boundary, writes the partial run's header notes marked `PREEMPTED-BY-PLAYTEST` (no log line; a preempted stream is not a completed run), and takes the playtest. The preempted seed is **not** resumed later; when fuzzing resumes, a new run starts with a new seed derived from the then-current EE. This wastes some streams by design: a clean preemption rule is worth more than a saved seed.
- Fuzzing is scheduled only into EE where the seat has no playtest assignment and no playtest report outstanding. A seat with a report outstanding writes the report first.
- A cycle never delays a build's playtest, a fixture verification, or a hit replay (§6.4). Those outrank new-seed runs.

### 6.2 Rotation cycle: 16 EE (≈ 112 minutes)

One rotation cycle = **16 EE**, divided into four 4-EE slots. In each slot, every seat runs its currently-owned family **in parallel** (four families, four seats, no shared browser, no shared profile — hub load is four static file serves, which the hub absorbs trivially).

| Slot | Length | Content per seat |
|---|---|---|
| Slot 1 | 4 EE (28 min) | Shakedown run (250 actions) on the cycle's build + first full run if the shakedown is `clean` or `console-error`-only |
| Slot 2 | 4 EE (28 min) | Full runs (standard budgets, §3.5) |
| Slot 3 | 4 EE (28 min) | Full runs; replays of any hits from Slots 1–2 run **first** in this slot |
| Slot 4 | 4 EE (28 min) | Final full run or hit replays, then cycle report (§6.5) written and sent to the coordinator mailbox before the slot ends |

Per-family cadence inside a cycle is therefore uniform by design — each family gets: 1 shakedown + 2–3 full runs + its replays, per cycle. The families differ in budget (§3.5), not in slot count, because their costs differ in actions, not in supervision.

**Family-to-seat rotation:** at the end of each cycle, ownership shifts by one: the seat that owned F1 takes F2, F2 → F3, F3 → F4, F4 → F1. Cycle *k* (k = 0, 1, 2, 3, …) assignment is therefore:

| Seat | Cycle 0 | Cycle 1 | Cycle 2 | Cycle 3 | Cycle 4 = Cycle 0 |
|---|---|---|---|---|---|
| T1 | F1 | F2 | F3 | F4 | F1 |
| T2 | F2 | F3 | F4 | F1 | F2 |
| T3 | F3 | F4 | F1 | F2 | F3 |
| T4 | F4 | F1 | F2 | F3 | F4 |

(Formally: in cycle *k*, seat `T<i>` owns family `F<((i + k − 1) mod 4) + 1>`.)

### 6.3 When cycles run

- Cycles are **not** wall-clock-continuous. A cycle starts when the coordinator's mailbox message opens it (naming the build, the served URL, and the cycle id `C<start-EE>`) and seats are free under §6.1. Between cycles, seats do playtest work or stand idle from fuzzing — idle is correct; fuzzing to fill time on an unverified or stale build is not.
- At most **two cycles per seat per day** without the coordinator explicitly opening more. This caps total fuzz volume at roughly 8 full runs per family per day at design budgets — enough to accumulate evidence, small enough that every hit gets its three replays the same day.
- If a new build is staged, the coordinator opens a new cycle on it; the old cycle's remaining slots are abandoned (not finished on the old build for completeness' sake — completeness on a superseded build is waste).

### 6.4 Replay priority across cycles

The first slot of every cycle on a **new build** is spent, before any new-seed run, replaying — on the new build, under §4.4 — every still-open hit seed for that seat's newly-owned family, in the order the hits were filed (oldest first). A hit whose seed now runs `clean` through its full original action count is reported as *not reproducing on build `<stamp>`* and stays open until it has run clean on **two consecutive builds** or Will retires its fixture. A hit that reproduces on the new build is re-filed against the new stamp (new hit report, cross-referencing the original).

### 6.5 Cycle report

One message per seat per cycle to the coordinator mailbox, containing: cycle id, seat, family owned, build read stamp + served-body SHA-256, every log line for the cycle verbatim, hit report ids filed (§7), open-hit replay results, observability gaps, and any `VOID` / `PREEMPTED` notes. The coordinator's roll-up is the only summary Will needs; raw traces stay in the seats' cycle files.

---

## 7. Hit handling — fixture-first

### 7.1 The rule

**A hit is reported with its seed and trace before any fix is attempted, requested, or speculated about in the report.** No seat fixes fuzz findings (seats are testers), and no fix is dispatched by anyone until the hit exists as a fixture: an entry in `ACCEPTANCE-FIXTURES.md` (or a fixture file it points to) carrying the hit's seed, build stamp, and an executable replay check, per the EE 1239 standing rule. A hit described only in prose in a mailbox message is **not yet a hit** — it is a rumour of one, and it does not stop a build; the fixture is what stops the build.

### 7.2 Immediate steps on a hit (in order, same run session)

1. Stop injecting (the detection rules in §3.4 already do this for crash / hang / anomaly; for softlock the escape probe completes first).
2. Preserve artifacts **before** closing the page where the state still exists: full action trace, full observer stream, complete console + page-error capture, a screenshot at the failure state, and the browser profile directory (zipped) if the failure plausibly involves saved state. Name everything with `<family>-<seed>-<first_divergence_step>`.
3. Close the page. Write the log line (§5.1).
4. Run the three replays (§4.4) — in Slot 3 if the hit occurred in Slot 1–2 and the slot structure allows, otherwise as the seat's next fuzz work, before any new-seed run.
5. Attempt **bisection** if time in the cycle allows: replay the seed with the action stream truncated at successively earlier steps (binary search on step index, re-running from the start each time — never by restoring mid-run state, which the harness does not have) to find the **shortest prefix that still produces the outcome**. The result is the *minimal reproduction*: seed + prefix length. If the outcome disappears under every truncation below the original divergence step, the full seed is the minimal reproduction and the report says so.
6. File the hit report (§7.3) to the coordinator mailbox and as a file at `reports/<cycle-id>/HIT-<family>-<seed>.md` under this directory.
7. The coordinator (not the seat) creates the fixture entry from the hit report. The seat's job is done when the report is filed and its replays are recorded; the seat does not chase the fix.

### 7.3 Hit report format (exactly these fields, in this order)

```
HIT REPORT — Nova Fox fuzz
build: NF_SHIP_EE=<read stamp> | demo=<demo id> | served-body sha256=<hash>
family: <F1-INPUT|F2-PORTAL|F3-DIALOG|F4-CROSSING>
seat / driver: <T1..T4> / <FUZZ-DRIVER v<n>>
seed: <integer>  (derivation: <formula inputs, §4.2>)
cycle / slot: <cycle id> / <slot>
outcome: <crash|hang|softlock|console-error|anomaly>
first_divergence_step: <step index>
actions injected: <n> of <budget>
observed: <what the observer stream / page actually did, in concrete terms —
  values, realm ids, error texts verbatim, sample timestamps>
expected: <what should have happened under the build's own rules for the
  actions up to the divergence step>
minimal reproduction: <seed + prefix length, or "full seed — no shorter
  prefix reproduces" , or "bisection not yet run">
replays: <result of each of the 3 replays: outcome class + divergence step,
  or "not yet run">
artifacts: <paths to trace, observer stream, console capture, screenshot,
  profile zip if taken>
notes: <second outcome class if any; pattern / tune / string class at
  divergence; anything UNEXPOSED that limited observation>
```

Rules for the report text:

- **Observed is evidence, expected is the build's own rules** — not the seat's opinion of what the game should be. If the build's rules genuinely do not say what should happen for that action stream, `expected:` reads `UNRULED — no build rule covers this stream` and the hit is filed as a rules question for Will alongside the fixture, not as a defect.
- Error texts are quoted **verbatim**, truncated at 500 characters with the full text in the artifacts.
- No fix proposal appears in a hit report. A seat that believes it knows the cause writes that belief in a **separate** mailbox message, clearly after and apart from the report, so the evidence record stays clean.

---

## 8. Safety rails (hard rules — a violation voids the cycle and is reported to Will)

### 8.1 Staged builds only

Fuzzing runs **only** against the staged / hub-served build tree of §3.1. Never against the live player-facing site (fox.phext.io or its production webroot), never against any URL a real player could be using, and never with a real player account, a real phext.tech sign-in, or any credential. Runs are signed-out, fresh-profile, offline-save-only by construction (§3.2). If the staged tree cannot be served, fuzzing waits — it does not "just this once" move to the live site.

### 8.2 No purchase or payment paths

No run may enter, click through, or submit any purchase, payment, unlock, tip, or checkout flow — including typing generated strings into payment-shaped fields. If a dialog under F3 turns out to be a purchase dialog, the seat's driver must treat its confirm / pay control as a claim-class control under §8.3: interaction stops at that control. The staged build at design time contains no token, credit, or unlock logic (see PLAYTEST.md); if a later staged build adds any, this rail applies from that build onward without needing this document revised first.

### 8.3 Giveaway claims are forbidden — dialog fuzz stops at submit

**No fuzz run may submit a giveaway claim.** A claim generates real email to a real address; a generated claim is a real-world side effect, not a test result. Therefore, for F3 (and any family that reaches a claim dialog):

- The driver carries a **claim-control blocklist** for the staged build: the claim dialog's submit / claim / enter control is identified by the coordinator before the cycle opens (by inspecting the staged build's dialog), recorded in the cycle-opening message, and the driver is configured to **never activate it** — clicks, Enter keys, and text-insert submissions that would trigger it are replaced in the action stream by an `observe` action, and the replacement is recorded in the trace as `BLOCKED-CLAIM-CONTROL` (the stream stays seed-determined: the block is a deterministic function of page state, applied identically on replay).
- Everything short of submit **is** in scope: opening the claim dialog, typing any §3.7 string class into its fields (including the email-shaped class — typing is not sending), dismissing it, re-opening it rapidly.
- If a build's claim dialog can be submitted by a path the blocklist does not cover (a new control, a keyboard shortcut, auto-submit on field completion), the first run that discovers the path stops, the seat files it immediately as a **safety finding** (not an ordinary hit — straight to the coordinator and into the cycle report's first line), and F3 does not run on that build again until the coordinator confirms the blocklist covers the path. Whether a claim was actually generated is checked and stated explicitly in the safety finding: `claim generated: yes/no/unknown`, with `unknown` treated as `yes` for reporting purposes.

### 8.4 Containment

- All fuzz traffic stays on the tailnet / hub / awsbox staging surfaces. The driver makes no requests to third-party origins; a page that attempts one is recorded in the notes (and the request is allowed to fail — the driver does not provide it a route).
- Resource caps per run: the wall caps of §3.5, one browser instance per seat at a time, and the §3.7 long-string ceiling (65,536 chars) are also load limits — they are not to be raised by a seat on its own authority.
- A seat that observes the staged build attempting anything with real-world side effects beyond §8.3 (sending mail, posting externally, writing outside its own local save) stops the run, preserves artifacts, and files a safety finding the same way.

---

## 9. First-run plan

### 9.1 First seeds — the stated rule

**Starter-seed rule:** for the first rotation only, seeds are pinned to the design epoch so all four seats share one known baseline, instead of deriving from each run's start EE (§4.2):

```
starter_seed = 1624 × 10000 + family_number × 100 + 0
             = 16240000 + family_number × 100
```

(1624 = EE of this design; family_number 1–4 as in §1; run_index 0 = the first run of that family.)

### 9.2 First seeds (one per family)

| Family | Starter seed | First owner (Cycle 0) |
|---|---|---|
| F1 — Randomized input sequences | **16240100** | T1 |
| F2 — Portal-tune fuzzing | **16240200** | T2 |
| F3 — Dialog-interaction fuzzing | **16240300** | T3 |
| F4 — Realm-crossing fuzz | **16240400** | T4 |

These four seeds are the first four runs of the programme. Each is run first as a **shakedown** (250 actions, §3.5) and then, in the same cycle, **re-run as a replay at full budget from the same seed** — the shakedown/full pair on one seed is the programme's first determinism check: the first 250 actions of the full run's trace must be identical to the shakedown's trace. Any difference is a harness defect (§4.1), reported before any game finding from those runs is filed.

### 9.3 The first rotation cycle (Cycle 0, id `C<start-EE>` when opened)

Preconditions, all confirmed by the coordinator **before** the cycle opens:

1. demo135 (staged EE 1621) is staged at awsbox `~/fox-phext-launch/site/` and a hub-served copy is live; served-body SHA-256 recorded in the opening message.
2. `NF_SHIP_EE` read from the served page matches 1621; if it does not, the opening message names the read stamp and Cycle 0 runs against the read stamp — the starter seeds do not change.
3. The F3 claim-control blocklist (§8.3) for this build is in the opening message. **Cycle 0 does not open without it.**
4. Each seat confirms its driver reports `FUZZ-DRIVER v1`, mulberry32 per §4.2, and a clean forbidden-entropy check (the driver contains no `Math.random` / `Date.now` in its decision path).

Cycle shape (16 EE, §6.2, compressed here to the first cycle's specifics):

| Slot | EE within cycle | What happens |
|---|---|---|
| 1 | 1–4 | Each seat runs its starter seed (§9.2) as a shakedown, verifies served bytes (§3.1), then re-runs the same seed at full budget (determinism pair, §9.2). Log lines for both runs. |
| 2 | 5–8 | First new-seed full runs, seeds derived by the ordinary §4.2 formula from each run's start EE. Expected volume: 1–2 full runs per seat. |
| 3 | 9–12 | Full runs continue; any hit from Slots 1–2 gets its three replays at the head of this slot, and its hit report is filed before the slot ends. |
| 4 | 13–16 | One final full run per seat if no replays are outstanding; cycle reports (§6.5) written and sent. Ownership rotates (§6.2) at the cycle boundary: Cycle 1 opens with T1→F2, T2→F3, T3→F4, T4→F1 whenever the coordinator opens it. |

Success criteria for Cycle 0 (the cycle is a harness validation as much as a fuzz pass):

- 8 starter-seed log lines (4 shakedown + 4 full) with identical trace prefixes per seed pair;
- every run's log line parses against §5.1 and its header was written before its run started;
- zero safety-rail violations, and an explicit `claim generated: no` statement in T3's cycle report;
- any hit — including a harness determinism hit — filed in §7.3 format with its fixture created by the coordinator.

If Cycle 0 produces **no** game hits, that is a clean first cycle, not a failed one: the deliverable of Cycle 0 is proof that the rotation itself is sound (deterministic, observable, contained), on which every later cycle's hits can be trusted.

---

## 10. Standing prohibitions and notes

- No seat raises budgets, string ceilings, or crossing counts on its own authority; changes to §3.5 / §3.7 are design changes, made by revising this document with a new EE stamp.
- No seat suppresses a `console-error` run because the errors "look harmless". Harmlessness is a triage conclusion recorded in the cycle report, never a reason to omit a log line.
- No run's artifacts are deleted in the cycle they were produced. Traces and observer streams for hit runs are kept until Will retires the corresponding fixture.
- This document governs fuzzing only. Playtest conduct, fixture format, and build staging are governed by their own documents; where they conflict with this one on fuzzing matters, this one governs for fuzz runs and theirs govern for everything else.

---

*Designed EE 1624. Target build at design: demo135, staged EE 1621 (`NF_SHIP_EE` to be read and recorded at Cycle 0 open, §9.3). Next revision due at the first build change that alters the ruled portal codes, the dialog set, or the claim flow — whichever comes first.*
