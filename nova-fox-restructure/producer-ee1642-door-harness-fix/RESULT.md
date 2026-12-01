# Producer EE 1642–1645 — standing-door return-leg harness fix (door diagnosis EE 1641, §5)

**Verdict: FIX LANDED + PROBE PROVEN.** The harness-only fix from
door-diagnosis-ee1641/RESULT.md §5 is built, unit-green, and proven by the
focused standing-door CDP probe: the control run reproduces the defect
falsifiably (arrival dot = 1, post-π dot = −1, distance-to-ring strictly
increasing until the link folds), and both post-fix runs cross home through
the same door (crosses === 2, same linkId) in seconds. Producer branch
pushed; nothing staged, stamped, merged, or Jenkins-triggered — the full
Jenkins gate remains the consumer window's job, per §5.

## 1. Recon verification (hub-side, aletheia-core, EE 1642 — recon.out)

- Fresh exo: `ls-remote origin exo` = **c443d5c6ed614e9a3d58d726ed7b4a103bd88669** — unchanged, exactly as briefed. Re-verified again immediately before push (EE 1645): still c443d5c.
- Consumer worktree ~/nf-consumer-ee1638 @ **b32bf55519a54cf2659deba2ceb0e02f745e6f13**, status clean (0 lines) — carries demo145.
- Producer worktree ~/nf-producer-ee1640-f98fresh @ **1b6b167f938a6abf44723456de87b257dc2bcaf7** (branch ee1641-fgame98-rebase-fresh), status clean — carries demo146.
- demo146 index.html sha256 **671ebc1800b30882a150d9fb3be24fdf726cbac70159889057369c7cf3559821** ✓; cdp_test3.mjs sha256 **ea1fa551…** in demo145 AND demo146 AND demo126 ✓; demo146 NF_SHIP_EE:1630 ×1 ✓.
- **demo147 FREE everywhere** (taken=0): no worktree on disk, not in ~/nf-repo/builds, not on origin/exo, not on any local branch, not on any remote branch. Tree number chosen: **demo147** (no fallback needed).

## 2. Tree + fix (work.out, build.out)

- Fresh hub worktree **~/nf-producer-ee1642-doorfix** (detached @ 1b6b167); demo147 created by the repo's `copy-tree.sh builds/demo146 builds/demo147` — **0 snapshot dirs carried**, 18 MB tree. demo145/demo146 and every staged/live tree untouched.
- **Only file edited: builds/demo147/cdp_test3.mjs** (whole-tree `diff -rq` vs demo146 shows cdp_test3.mjs as the sole differing file; game3.js and world.js diff = 0 lines — no game code touched; game3.js's F52 arrival turn untouched). Pre sha ea1fa551… → post sha **6fb27c14aaeff2223ad8b71beeb30734bb4fe14100b79900c740b014dff7d0ba**. `node --check` rc=0.
- Exact diff (lines 851–852 → 851–874, standing-door section):
  - Removed: `await evalJs("NOVA_FOX3.state.yaw += Math.PI"); // the door is at your back — turn for it` and the bare `await walkThroughRift("nova");`.
  - Added (§5's recommended optional snap logging): a `doorSnap(tag)` helper logging {realm, pos, yaw, rift{x,z,end}, transit, linkId, crosses, dead, hp} (crossHomeSnap-style), called as `doorSnap("before the return aim")` and again ~5 s into the return walk (the walk runs as a promise, snapped at +5 s, then awaited — walk semantics unchanged).
  - Added (§5's fix, verbatim payload): the comment `// F52 arrival already faces the ring; aim at it absolutely, as the portal-regression legs do — never by a relative turn.` and the absolute aim `await evalJs(\`(() => { const r = NOVA_FOX3.state.rift, p = NOVA_FOX3.state.pos; if (r) NOVA_FOX3.state.yaw = Math.atan2(-(r.x - p.x), -(r.z - p.z)); return true; })()\`)`.
- **The two check lines stay byte-identical** — verified by hashing the grep-extracted lines pre/post edit: "the same door takes you home — no tune replayed" (a48b7bde… = a48b7bde…) and "one link, two crossings" (8c956d53… = 8c956d53…). Same conditions, same names; no assertion anywhere weakened, removed, or renamed.

## 3. Build + unit (build.out, unitlog.out) — one named deviation

- **Deviation (named, task-anticipated):** the first unit run crashed at test3.mjs:5159 with ENOENT on `assets/1630/manifest.json` — copy-tree.sh's snapshot discipline leaves the snapshot dir behind by design, and the unit suite reads its manifest (demo146 control run in the EE 1640 worktree passed 2311/0 in the same tick, confirming the crash was the missing snapshot, not the edit). Per the brief's rebuild clause, demo147 was built hub-side (`python3 build3.py` + `--lite`, both exit 0; git-guard printed "ignored + untracked (rule 6 holds)").
- Post-build verification, all as the brief requires: **index.html byte-identical to demo146's — sha256 671ebc1800b30882a150d9fb3be24fdf726cbac70159889057369c7cf3559821**; **NF_SHIP_EE:1630 exactly 1×, NOT stamped**; cdp_test3.mjs sha unchanged by the build (6fb27c14…); git status showed only `?? builds/demo147/` with **0 snapshot paths**.
- **Unit: 2311 passed / 0 failed** (exit 0) — identical to demo146; the harness edit changed no unit counts.

## 4. Focused standing-door probe (probe.out / probe.log.txt; probe-door.mjs in this dir)

Standalone CDP probe reusing the harness's own boot/stub pattern (probe-1034 lineage): boot, scheme pin + reload, splash bypass, invuln, keys 1-4-9, span-18 assert, outbound `walkThroughRift("ashfall")`, then the mode leg. Snaps record realm/pos/yaw/rift/transit/linkId/crosses/dead/hp plus forward·ring dot and distance-to-ring. Chrome: hub's Chrome for Testing 158.0.8127.18 (see deviations).

### (a) Control — pre-fix tree demo146, OLD π line applied (the falsifiable reproduction)
- Outbound: linkId=1, span 18 ✓, crossed to Ashfall, far side end="b", same link ✓.
- **Arrival snap, before any aim: dot = 1** (> 0.999 ✓ — F52 arrival facing proven on the live build), distToRing 2.98, crosses 1.
- After the OLD line `state.yaw += Math.PI`: **dot = −1** (< −0.999 ✓).
- 10 s of W, distance-to-ring samples: **2.98 → 9.534 → 18.417 → 26.709 — strictly increasing** ✓; by +8 s the rift is **null (folded past the 30-block leash)**, fox still in Ashfall at (−16.98, 39.67). The diagnosed mechanism, reproduced end-to-end without Jenkins.
- One probe-side FAIL, reported honestly and NOT tuned away: the final auxiliary check read `portalState().crosses` after the fold and got `undefined` (12 passed / 1 failed, exit 1). Root cause is in the game's published surface, verified by source read (portalstate2.out): game3.js:14219 `portalState()` returns `{ open: false }` — no crosses field — whenever no rift stands. Crosses was 1 in every snap while the link stood (arrival, post-π, +0/+2/+4/+6 s) and the realm never left Ashfall, so "no return crossing happened" is established by the record; only the post-fold field read was ill-formed. The probe was left as-run; no check was weakened.

### (b) Post-fix runs ×2 — demo147, face-the-ring aim (BOTH PASS, 14/0 each, exit 0)
- Arrival pre-aim dot = 1 in both runs; after the fix aim, dot = 1.
- Run 1: **return walk 12,364 ms**, crossed=true; arrival snap realm nova, **crosses === 2, linkId 1 (same link)**, end "a".
- Run 2: **return walk 4,936 ms**, crossed=true; realm nova, **crosses === 2, linkId 1 (same link)**.
- Seconds, not the 60 s timeout, both times; zero page console errors in all three runs.

## 5. Git (push.out) — producer discipline

- Branch: **ee1645-door-harness-fix** (EE computed at push time, EE 1645).
- Commit: **a9549353606efee44a54316e1db15c31dea3d34e** — 104 files, all under builds/demo147/, **0 snapshot paths** in the commit; staged outside demo147 = 0.
- Push: new branch only; **ls-remote == commit** (a9549353… ✓). exo before and after: c443d5c6… (unchanged). No force-push, no exo push, no awsbox staging, no NF_SHIP_EE stamp, no Jenkins trigger. Worktree status clean (0 lines) after commit.

## 6. Deviations named

1. **Rebuild performed** (see §3): required because the unit suite reads the snapshot manifest that copy-tree discipline intentionally omits; the brief's rebuild verification (index byte-identical, NF_SHIP_EE:1630 ×1 unstamped) holds exactly.
2. **Chrome binary:** the harness default `/opt/meta-chromium/chrome` does not exist on the hub, and the Jenkins job's `CHROME_BIN` find over `~/.cache/ms-playwright` resolves empty for the wbic16 shell (that cache is not present under this account). The probe ran with the hub's installed **Chrome for Testing 158.0.8127.18** (`~/phext-walkthrough-capture/browsers/chromium-1254/chrome-linux64/chrome`, version-verified). Same SwiftShader flags as the harness. The consumer's Jenkins gate will re-run the fixed harness under the job's own Chrome regardless.
3. **Control run exit 1** from the single post-fold `crosses` field read explained in §4(a) — evidence complete, probe not modified after the fact.

## Evidence files (this directory)
RESULT.md (this file), runner.sh + hub-*.sh (hub scripts as run), recon.out, work.out, build.out, unit.out + unitlog.out (first unit crash + demo146 control), inspect*.out (harness reads), portalstate*.out (portalState source), probe-door.mjs (the probe as run), probe.out / probe.log.txt (all three probe runs, full), push.out (commit + push + ls-remote). Diagnosis relied on: ../door-diagnosis-ee1641/RESULT.md (§5 followed exactly).
