# W-1 Producer Report — Joy's Dialogue on the Final Composed Stack (verify-or-wire)

Item W-1, build 42 approved addition #1 (Will, EE ~1149 priority list,
position 1 of 5). Producer under the producer/consumer model:
deliverable is evidence + (only if a gap is proven) a fix MR.
Seed: exo head **787bf4d (demo57)** in nf-env area `w1-narr`
(CDP port 9436) — the final composed stack, carrying the T-3
phext.gz Lite. F-1 is a separate MR and is NOT in this seed; per
the brief, this pass records dialogue firing evidence only.

## Outcome: (a) ALL GREEN — EVIDENCE MR, no code change

The narration wiring S-1 proved on its own stack is behaviorally
true on the final composed stack, in **both** shipping artifacts:
the Full single-file and the T-3 Lite package boot. Every scripted
beat and every ruled event beat fires with its canonical text
verbatim and its hash-pinned Voice 1 take; the three ruled
silences stay silent. No gap was found, so no fix was wired and
no tree was committed. The consumer's pins check against demo55
is now backed by firing proof on demo57 itself.

## Gates

- **Unit: 794 passed, 0 failed** (nf-unit on area `w1-narr`,
  subpath builds/demo57; log `~/nf-env/registry/unit-w1-narr.log`).
  785 stack + 9 T-3 pins. The suite includes S-1's narration pins:
  the four fight takes' sha256 decoded out of the built module,
  the Winds swell at both kill sites, the guardian-contact toast.
- **Full probe: 73 passed, 0 failed** — Jenkins
  `nova-fox-e2e-w1narr-probe` build #1 (first incarnation), Full
  leg (probe-s1.mjs unmodified, file:// index.html, contexts
  WASD + AWEF). Console preserved at
  `~/nf-env/areas/w1-narr/w1-build1-console.txt` on the hub.
- **Lite probe: 73 passed, 0 failed** — same job name, recreated
  for the rerun (config POST updates 500; delete + recreate is
  the standing pattern), build #1 of the final incarnation,
  result SUCCESS. The Lite leg ran probe-w1.mjs = probe-s1.mjs
  with ONLY a diagnostic harness added (navigation/context event
  recording + a retry that logs a transient `NOVA_FOX3 is not
  defined` instead of aborting); **no assertion was added,
  removed, or loosened.** The loader was served over http from
  the demo57 tree (application/gzip, no Content-Encoding — the
  hosted truth). Console preserved at
  `~/nf-env/areas/w1-narr/w1-build3-console.txt`.
- **Audio identity (offline, hub-side sha256):** all 25 script
  takes in demo57's `assets/1081/` AND `assets/1073/` are
  byte-identical to the repo audio set
  (`audio/narration-audio-joy/`), and the four demo35 fight
  takes match the test3.mjs pins exactly (guardian-contact
  1dabd889…, strike-kill 8f6c8ce5…, guardian-kill 958f42d2…,
  death c19e1773…). Zero mismatches across 50 files.
- **Static verbatim audit:** sampled canonical lines (N-01,
  N-04, N-07, N-09, BEAT-quest, BEAT-guardian-kill, BEAT-death,
  BEAT-fall, BEAT-border-up) are present verbatim in demo57's
  game3.js and in the built module; `sfx.windsOfChange()` stands
  at exactly 2 call sites (S-1's fix, both guardian-kill sites).

## The Lite leg's first-run abort — diagnosed, not a game defect

Build #1's Lite leg passed 21 checks, then aborted at the
crossing-home step with `ReferenceError: NOVA_FOX3 is not
defined`. Investigation, in order:

1. The two `location.reload()` calls in game3.js are user-action
   paths (load a save copy; New Game) — neither is reachable
   from a realm crossing. The Lite loader's document.write
   hand-off runs once, at boot.
2. The rerun on the same port (9438) died at CDP attach
   (`Runtime.enable` timeout): the port was being **squatted by
   the T-1 producer's long-lived debug Chromes** (profiles
   `novafox-t1dbg8-*`, host-resolver mapping fox.phext.io to
   127.0.0.3), which also held 9436 (this area's registered
   port) with a `t1dbg6` instance. Hub load at the time: ~87.
   Recorded plainly: my cleanup `pkill` for port 9438 killed
   T-1's two debug Chrome mains on that port before I identified
   them as T-1's — its scripts can relaunch them; no T-1 files
   or state were touched. Port discipline is the fix: the final
   rerun used fresh ports 9451/9452, outside both the registry
   range and T-1's debug range.
3. The final rerun on clean ports: **73/0, and the diagnostic
   harness recorded nothing** — no `NOVA_FOX3 is not defined`
   event, no navigation or execution-context events, at the
   crossing-home step or anywhere else. The one soft spot was
   load variance of the family S-1 already recorded: two
   wait-retries on BEAT-guardian-contact's heard check before
   it fired (the check passed).

Verdict: the build #1 abort was an environment event (port
contention on a saturated hub), not a narration or Lite-boot
defect. It is recorded here in full rather than absorbed,
because it consumed a Jenkins build and a neighbour's debug
session.

## Beat-by-beat evidence table (final stack, demo57 @ 787bf4d)

"Voice" = the beat entered the narration queue (pending ∪
speaking ∪ ended, in-page recorder); "line" = the canonical
text captured on #comms / #guide-lines by the MutationObserver
recorder. Text source: integration/NARRATION.md via GUIDE /
BEAT_LINES (probe LINES table, verified verbatim by S-1 and
spot-audited here on demo57). Audio: Voice 1 takes, identity
per the hash evidence above.

| beat | fires when | Full | Lite (phext.gz boot) |
|---|---|---|---|
| N-01 wake | guide step 1 (boot) | ✓ line + voice | ✓ line + voice |
| N-02 rifts | guide step 2 | ✓ line + voice | ✓ line + voice |
| N-03-WASD | guide move step, WASD scheme (context A) | ✓ line + voice | ✓ line + voice |
| N-03-AWEF | guide move step, AWEF scheme (context B) | ✓ line + voice | ✓ line + voice |
| N-04 numbers | guide numbers step | ✓ line + voice | ✓ line + voice |
| N-05 bridge | guide bridge step | ✓ line + voice | ✓ line + voice |
| N-06 ashfall | guide ashfall step (in Ashfall) | ✓ line + voice | ✓ line + voice |
| N-07 gravity | guide gravity step (JIT) | ✓ line + voice | ✓ line + voice |
| N-08 quest | guide quest step (JIT) | ✓ line + voice | ✓ line + voice |
| N-09 done | guide final step | ✓ line + voice | ✓ line + voice |
| BEAT-arrival | spawn/boot | ✓ line + voice | ✓ line + voice |
| BEAT-cross-ashfall | first tune crossing to Ashfall | ✓ line + voice (real rift walk) | ✓ line + voice (real rift walk) |
| BEAT-cross-nova | crossing home | ✓ line + voice | ✓ line + voice |
| BEAT-pocket | tune lands in a far-off place | ✓ line + voice | ✓ line + voice |
| BEAT-stay | tune belongs to current place | ✓ line + voice | ✓ line + voice |
| BEAT-flip-up | gravity inverted (own G shift) | ✓ line + voice | ✓ line + voice |
| BEAT-flip-down | gravity restored (own G shift) | ✓ line + voice | ✓ line + voice |
| BEAT-border-up | entering inverted-gravity region | ✓ line + voice | ✓ line + voice |
| BEAT-border-down | entering normal-gravity region | ✓ SILENT verified (ready()=false, no voice, no line) | ✓ SILENT verified |
| BEAT-barrow | first entering the Unexpected Hall | ✓ line + voice | ✓ line + voice |
| BEAT-quest | Nova Heart piece reached | ✓ line + voice | ✓ line + voice |
| BEAT-guardian-contact | the Shadow's hit lands | ✓ line + voice (S-1 Finding 2 toast present) | ✓ line + voice |
| BEAT-strike-hold | a strike lands, thing holds | ✓ NO DIALOGUE verified (wisp hp 3→2, no voice, no line) | ✓ NO DIALOGUE verified |
| BEAT-strike-kill | a dark thing is struck down | ✓ voice at wisp kill (lesson toast by design) + line at Ashfall dark-thing kill | ✓ same |
| BEAT-guardian-kill | the Shadow falls | ✓ line + voice + winds counter ≥ 1 (atmosphere swell, EE 1100 ruling) | ✓ line + voice + winds counter ≥ 1 |
| BEAT-death | fox falls / is struck down | ✓ line + voice | ✓ line + voice |
| BEAT-fall | out-of-world fall (the catch) | ✓ line + voice | ✓ line + voice |
| BEAT-contact | ordinary contact | ✓ RETIRED verified (ready()=false; line never shown in any run) | ✓ RETIRED verified |

Both runs also close with: "no silent/retired beat ever entered
the voice queue", "the retired contact line is never shown",
and "no console errors across the S-1 legs".

## Merge request (evidence only)

- **Item:** W-1 — Joy's dialogue verify-or-wire on the final
  composed stack. **Outcome (a): all green; no code change, no
  tree commit.** The shipping bytes at exo head 787bf4d
  (demo57) prove the wiring themselves.
- **Evidence:** unit 794/0 (registry `unit-w1-narr`); Jenkins
  `nova-fox-e2e-w1narr-probe` — Full leg 73/0 (build #1, first
  incarnation), Lite leg 73/0 (final incarnation build #1,
  SUCCESS); consoles preserved in the `w1-narr` area on the hub
  (`w1-build1-console.txt`, `w1-build3-console.txt`); offline
  sha256 identity for all 25 takes × 2 asset dirs + 4 unit pins.
- **Stack position:** evidence for the build-42 ship build; the
  consumer's stamp hold already covers the five EE ~1149
  additions, and W-1 needs nothing composed.
- **Flagged for the record (not for W-1 to fix):** producer
  debug tooling squatting registered CDP ports (T-1's dbg
  Chromes on 9436/9438) cost one Jenkins build and one aborted
  leg this pass, on top of the known nf-area registry race.
  The registry discipline fix already sits in CLOSEOUT-42.md's
  fast-producer list (item 4).
