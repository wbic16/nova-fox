# BUILD EE 1608 — THE MOSS (monster stream) — demo127 — DONE, unit green, producer branch pushed

Evidence class: hub-side execution on aletheia-core (worktree `~/nf-moss-ee1608`), read-back verified. Scripts + outputs in this dir: verify.sh/.out, freecheck.sh/.out, recon.sh/recon-world.out, recon2.sh/recon-game3.out, recon3.out, recon5.out, setup.sh/.out, edit.py, moss-test-fragment.js, apply.sh/.out, build.sh/.out, commit.sh/.out. Hub logs: /tmp/probe127.log, /tmp/base127.log, /tmp/edit-ee1608.out, /tmp/build127.log, /tmp/unit127.log, /tmp/commit127.log, /tmp/push127.log (all on aletheia-core).

## Hub verification (step 1)
- `git fetch origin` exit 0. HEAD == origin/exo == ls-remote == `e0d4a6702e30dc715cc02b3fa868ee9129982868` ("demo126: stamp NF_SHIP_EE:1603") — head unmoved from the design's expectation, no re-grounding needed; all demo126 line numbers in the design held exactly.
- Branch exo; tracked-dirty **0** (untracked pre-existing only: builds/demo28/, demo74/, demo75/, demo76/, hub-verify-ee1080-readonly.sh).
- REBASE-NEEDED in top-level *.md: **0** in every file.
- Highest committed tree: **demo126**; demo126 index.html sha256 `fb663f85301f0ab593546279e68c04ca966962eb33b674a4abbc372f1fd77ecb`, 6,485,549 B, exactly 1 × NF_SHIP_EE:1603 — byte-identical to the EE 1607 design recon.

## Tree choice (step 2)
- Free check across ALL hub worktrees (`~/nf-repo/builds` + every `~/nf-*/builds`): global max demo number = **126** → new tree **demo127**.
- Producer worktree `~/nf-moss-ee1608` created on new branch `ee1608-moss` at exo head; `cp -a builds/demo126 builds/demo127` inside it. demo126 never edited (verified after: main-repo demo126 index still fb663f…, world.js untouched, ~/nf-repo HEAD e0d4a67, tracked-dirty 0).
- Pre-edit probe: full `python3 build3.py` in demo127 reproduced demo126's index **byte-identically** (fb663f…, narration 38 beats embedded) — full build is this lineage's mode (the mesa/demo116 mode), so no `--lite` and no degradation. Baseline unit (pre-edit demo127): **2121 passed, 0 failed**.

## Implementation (step 3) — 23 asserted edits, all counts matched
- **world.js** (5271 → 5284 lines): FIGHT_STAGE_TICKS moss **[9,20]**; FIGHT_STAGE_NAMES **[Creeping, Spreading, Smothering]**; MONSTER_ACTIONS moss **[lunge, guard, spit]** (withe reuse, commented as such); FIGHT_ACTION_BASE_TICKS moss **6**; **no MONSTER_ACCEL entry** (line verified unchanged); `mossRises` (`hash(`${seed}|moss|${sx},${sy}`) %4===0`) after mesaRises; riseKind — new `elven`/`mossRises` branch placed **before** the thicket branch (comment states the consequence: thicket effective 3/16 in Elven, surface fallback 9/16, other realms untouched); moss added to all shared kind lists — the replacement hit exactly **7** sites (tick hysteresis / engage / disengage lists, reaper list, armLoginGuard list, `_realmSurfaceCount`, strikeMonster scar outer list); spawnMonster hp chain **moss 3** beside thicket; role chain **moss stalker-only**; guard/strike/morph log-name ternaries and the scar inner name ternary gain moss (scar line names **Elven Path**). **Untouched, verified:** monsterVisible (no `moss` branch — grep count 0; phase-0 default), `_fightTick` spit ternary (line byte-identical — spit stays **11**), pack lists / `_noteSeen` (solitary by omission).
- **game3.js** (14045 → 14071 lines): monsterHurt branch after mesa — tone **122** / noise **640 highpass**; monsterMorph ternaries — tone **124** / noise **440** (lowpass at the call site, as the whole chain); eye ternary — moss **0x7fae5a at 1.25**; new mesh branch after mesa — body **0x0d150b**, scale **(1.15, 0.5, 1.15)**, y **0.5**, broken cap of 4 moss slabs **0.34×0.1×0.34** in shades [0x4a6a34, 0x5a7a3e, 0x3c5a2a, 0x6a8a48], **no PointLight**; MONSTER_INTROS moss entry with the design §4 epithet verbatim (worded against [lunge, guard, spit]: strike on the spit beat, never the guard); introKindKey returns "moss"; both rift-carry view lists (2 sites) gain moss.
- **test3.mjs** (12827 → 13078 lines): import gains `mossRises`; new **43-check** `moss:` section patterned on the mesa section, including the Elven rise-chain ordering pin (moss before thicket in source + live-chain placement + thicket effective 3/16 grid pin), hp 3 / stalker-only, sword ×3 / Lance ×2, tables [9,20] + cycle + base 6, no-accel pin, spit-ternary-NOT-extended pin (spit reaches 11, not 12), no-monsterVisible-branch pin, first action lunge, Smothering morph at 20, solitary in both directions (incl. against the thicket, Elven's own pack kind), guard glance shared rule, stalker pace + standard snare factor (stratum lane), flute not deaf, phase-0-only visibility, rift carry + scar naming Elven Path, intro/mesh/sound source pins.
- **build3.py untouched** — byte-identical to demo126 (sha256 `874cfcc8457768e470e3afff7019ff78d8953c1bc849db2757b028850952ff3c` both).

## Build (step 4)
- `python3 build3.py` exit 0: narration **38 beats embedded** (28 in manifest, 10 banter takes hooked — NOT degraded; "intro film: NOT EMBEDDED" is the designed Play 1 EE 1232 state, identical in the pre-edit probe).
- index.html: **6,488,951 bytes**, sha256 `69ffeeb7e6e27aec1cc11a5f554853d1eaa355f29a7eb83e56bf55dcd9aa57cc`.
- NF_SHIP_EE token: exactly **1** occurrence, value **1603** inherited — NOT stamped (producer tree).

## Tests (step 5)
- `node --check` clean on world.js / game3.js / test3.mjs.
- Unit hub-side in demo127: **2164 passed, 0 failed**, exit 0 — baseline 2121 + 43 new moss checks, all 43 `moss:` checks ok. E2E not run (TEST stage runs it via Jenkins only, per standing rule).

## Commit + push (step 6)
- Commit `58215d2bea0c8df92a6dcf014c529081948ba3db` — "demo127: THE MOSS (monster stream) — build, unit 2164/0"; **1564 files, all under builds/demo127/, 0 outside**. Diff vs demo126: world.js, game3.js, test3.mjs, index.html, _built_module3.mjs only.
- Pushed ONLY branch `ee1608-moss` (new branch, never forced). ls-remote read-back: `ee1608-moss` == `58215d2bea0c8df92a6dcf014c529081948ba3db` == local HEAD ✔. **exo NOT pushed**: ls-remote exo still `e0d4a6702e30dc715cc02b3fa868ee9129982868` ✔. No stamp, no staging, no awsbox contact.

## Deviations
- None against the design numbers. Two pattern-level notes: (1) the shared eye pair keeps its shared position (y 1.05) — no kind branch in the cast repositions the eyes (the mesa branch's "sits low" is comment-only), so the moss branch follows that precedent and carries the design's "eyes low at the mat's front edge" as its comment, with the design's color/intensity applied exactly; (2) the monsterHurt envelope values around the designed tone/noise (peak 0.18/0.22, decay 0.2, slide −48) mirror the mesa branch's envelope, the design fixing only tone 122 / noise 640 highpass.
