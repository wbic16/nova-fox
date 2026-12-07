# MR-ENTRY — SCENT-SPACED-REPETITION — EE 3044 (claude-logos-prime, PRODUCER; ends at merge-ready)

- **Item:** the scent reveal pads replay on a spaced-repetition schedule, per player, per class (Will 2026-12-06: "introduce smells using spaced repetition"; "keep the replacements, color must not lie" — WHEN tones play changes, never what they mean). Design of record: `nova-fox-restructure/enhancement-pass-ee3044/DESIGN-SCENT-SPACED-ee3044.md` (written before any code).
- **Console model:** this seat reports Sonnet 5.5, not Opus; built anyway as briefed.
- **RULE 15 FLAG — a file named in the brief is NOT on exo:** `nova-fox-restructure/immersion-gate-program-ee2816/GROK-1B.md` is not fetchable from origin/exo (`ae0e330`; that directory holds only DESIGN-BA-SURFACES-ee2972.md and DESIGN-M2-TIME-ee2972.md; no GROK-1B anywhere in the tree). Judged not needed for this item (it schedules WHEN, and the class vocabulary is read unchanged from the shipped world.js/M3), so I proceeded rather than stop — **the consumer should reconcile against GROK-1B if it says more about pad timing than M3 shipped.** Nothing was invented from it.
- **Tree / branch:** `builds/demo329` (copy of demo323, exo head `ae0e330`). Branch `ee3044-scent-spaced`. Commit: see the foot of this file. Rebased onto the exo head; no earlier-queued MR delta pending beyond what exo already carries (demo321–323 are on exo).
- **Delta footprint:** game3.js (SCENTSR block ~55 lines; reveal-block rewire; muffin pickup rewire; per-session Set + state helpers; two retired Sets removed), identity.js (`scentSR` field + `loadScentSR` sanitizer), test3.mjs (+8 pins, 5 named re-pins), index.html/lite.html regenerated. world.js, music.js, build3.py and all producers byte-identical. `assets/3039/` generated, gitignored, not committed.
- **Baseline (demo329 before edits):** demo323's 3944/0 (per its consumer record). **Final ×2:** **3951 passed / 0 failed** both runs. `node --check` clean on game3.js, test3.mjs, identity.js. `NF_SHIP_EE:` appears once in index.html and reads **3039** exactly as the tree carried it — never stamped by me.

## The schedule (all DERIVED — see the design)
Encounter = a monster's scent first showing this session (once per monster id; the muffin pickup is an S-SWEET encounter). Pads at class-encounter ordinals **1, 2, 4, 8, 16** (gaps 1, 2, 4, 8); pads 4 and 5 also need a later counted session than the previous pad (gates 0, 0, 1, 1), so crammed sittings cannot learn a class. **Learned = five pads heard; then replays stop (maintenance rate 0).** State: the existing `identity` record (`nova-phox-identity`), field `scentSR` — no new store. Flicker exempt (no pad, no count, no session opened). Pads keep teaching classes; the signature voice keeps naming the kind.

## Pins
PIN-SCENTSR-1 (exact schedule over five scripts, one-sitting vs spread), -2 (learned stops, record keeps counting), -3 (per class: moss+thicket one ladder, bloom/surface/muffin one ladder), -4 (GUARD flicker), -4b (wiring: per-monster encounter, identity home, persisted, retired gates gone), -5a (identity round-trip + sanitizer), -5b (GUARD meanings unchanged: 11 hexes, pitches, the pad's synthesis). **On pristine demo323 with this test file:** -1, -2, -3, -4b, -5a FAIL (5); -4 and -5b GUARDs hold; plus the 5 named re-pins (V5 EE2462, PIN-M1-13, PIN-M3-P5, PIN-M3-P6, PIN-M6-P4) fail there by construction — they now name the new wiring. **Mutants (discarded):** gap 4→3 caught by -1/-2; flicker exemption removed caught by -4; the explicit learned-guard removed survived — it is redundant with the ladder's length (past five pads no gap exists), kept as an explicit belt-and-braces; the constant `LEARNED=5` is pinned.

## Notes for the consumer / honest limits
- **Learned is a count, not a measured memory.** The design cannot observe that the player *knows* a smell; "five pads heard across ≥3 visits" is the proxy. Will may prefer a behavioural signal (e.g. avoiding or engaging correctly).
- Sessions count only when a scent encounter happens in them; a visit with no encounter ages nothing (design §1).
- Each encounter persists identity (one small localStorage write per newly revealed monster).
- Unheard/unplayed: the cadence is pinned, the pads' feel across sessions is not. Jenkins e2e + stress rung 4 BLOCKED by name at producer level; the consumer runs the gate. No browser automation.

## Not done (by rule)
No staging, no NF_SHIP_EE stamp, no awsbox, no merge to exo, no force-push, no edit of other builds' trees.

## Commit
Branch `ee3044-scent-spaced` pushed; `git ls-remote` verified: `89e55ac5908ca8a63b9791619ce98bb6b41c55f0 refs/heads/ee3044-scent-spaced` (commit 89e55ac; this footer lands in a follow-up commit on the same branch).
