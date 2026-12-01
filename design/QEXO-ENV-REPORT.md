# Nova Fox — qexo-Based Builder Environment: Setup Report

Directed by Will, 2026-11-26 22:24 CST. Refinement (Will, 22:25 CST, verbatim):
"you can dispatch setup to qexo, then wait until it turns green on the environment before you run the builder."

This report is written incrementally, leg by leg. The environment's status line lives
in the manifest on the hub (`~/nf-env/ENVIRONMENT.md`); builders may only start inside
the environment once that line reads GREEN.

---

## 1. What qexo actually is on aletheia-core (recon, EE 1016)

Three distinct layers carry the qexo name on the hub. They are not interchangeable.

### 1a. qexo CLI v1.8.7 (the product binary, /usr/local/bin/qexo)
- `qexo-serve.service` runs `qexo serve 8484` (the phext HTTP API) as root; active.
- System state: `/var/lib/qexo/state.phext` (root-owned). `qexo status` reads it fine.
- Dispatch core verbs exist: `enqueue / queue / dispatch / heartbeat / checkpoint / fail`.
- **Empirical probe (EE 1016):** as user wbic16, `qexo enqueue <brief>` fails —
  `qexo: /home/wbic16/.qexo/state.phext is not born yet — run qexo config to birth this node` (rc=1).
  The write path resolves to a per-user node state that does not exist; the system state
  is not writable from a user shell.
- `qexo doctor` on the system state reports one problem: the dispatch & queue index
  (11.11.11/11.11.11/11.11.11) is **missing** (doctor offers `--fix`).
- Even once enqueued, the CLI dispatch core only *assigns* work (signed bundle + placement
  receipt); execution requires an executor on the target calling heartbeat/checkpoint.
  **No autonomous executor is bound to the CLI queue on this node.**
- Verdict: the CLI layer, as it stands on the hub tonight, **cannot accept and execute
  setup work**. Birthing a parallel per-user node would fragment state away from the
  system node, and repairing the system dispatch index would still leave no executor.
  This is a finding, recorded here precisely; the CLI state was NOT mutated.

### 1b. qexo-dispatch stage-1 spool (~/qexo-dispatch) — THE hub executor
- `dispatchd.py` (service `qexo-dispatchd.service`, pid 282632, alive since 2026-11-21)
  polls `~/qexo-dispatch/queued/` every 2 s, claims a job by atomic rename, runs its
  stages as shell commands **on the hub**, writes a checkpoint after every stage,
  regenerates `dispatch.phext`, moves the record to `done/` or `failed/`, and drops a
  completion note into the Choir mailbox (`/chat/emise/inbox`).
- Submission interface: `~/qexo-dispatch/qexo-dispatch.py submit --title T --by B
  --ram-gb N --bin-gb N --stage name::command [--stage ...] [--task <coordinate>]`.
  The record is fsynced into `queued/` before submit returns (write-before-ack).
- RAM rule: a job whose ram_estimate_gb exceeds host RAM (30.6 GB) is HELD, not run.
- Health: `qexo-health.py` — at recon: queued=0 running=0 done=1 held=1 (a deliberate
  2026-11-21 RAM-hold test), failed=0. Idle but alive.
- **Empirical probe (EE 1016):** job `20261126-222640-60cd68` ("probe: qexo-env recon
  ping", 1 stage) submitted 22:26:40 CST, checkpoint exit 0 at 22:26:41, state done,
  result "all stages exited 0", marker file written. **qexo executes on the hub,
  checkpointed, within ~1 s of submission.**
- This is the submission interface the setup is dispatched through.

### 1c. qexo-dispatch2 stage-2 (~/qexo-dispatch2)
- `coordinator_live.py` — bookkeeping only ("coordinator: ledger-only — executes
  nothing"). Workers are remote nodes (only ni-knight registered). Not a hub executor;
  not used for this environment.

## 2. Ground truth the design must respect (recon, EE 1016)

- Clone of record `~/nf-repo`: branch exo, local HEAD **630cf54**, origin/exo
  **0b2222f** (behind by 1, ahead by 0). Working tree carries in-flight work:
  ` M builds/demo21/cdp_test3.mjs` (dev loop) and `?? builds/demo28/` (demo28 build).
  → The sync discipline is fetch + report; fast-forward only when the tree is fully
  clean. In-flight trees are never touched, reset, or rebased by the environment.
- Unit suite: `test3.mjs` per tree; `engine/integration/test3.mjs` exists at origin/exo.
  Node on hub: v24.22.1. Hub disk: 1.2 T free; repo 639 M.
- Jenkins: `/var/lib/jenkins/jobs` is NOT writable by wbic16 (sudo required; sudo -n OK).
  REST trigger is down estate-wide (LDAP realm `dc=mirrorborn,dc=us` has no `admin`;
  token auth 500s — verified EE 980 by the dev loop: file user, admin, CLI http and ssh
  modes all 401 / no SSH endpoint). The estate's working pattern is disk-install +
  one-shot TimerTrigger + Jenkins restart; Jenkins has restarted repeatedly tonight
  for exactly this (e.g. 22:14, 22:27 CST) and was idle at recon (no build running).
  The parameterized job `nova-fox-e2e` (TREE param) already exists, installed by
  `init.groovy.d/11-nova-fox-e2e.groovy` at EE 980.
- awsbox staging: hub→awsbox SSH works (wbic16@100.78.221.38); staging dir
  `/home/wbic16/fox-phext-launch/site/` exists and currently holds a staged index.html
  (7,098,474 B, from the in-flight demo30 work — NOT touched by this setup).

## 3. Environment design (Nova Fox first, generalizable)

Hub home: `~/nf-env/` with `bin/`, `areas/`, `registry/`, `jenkins/`, `ENVIRONMENT.md`.

1. **Clone of record:** `~/nf-repo`, disciplined by `nf-sync.sh` (fetch always;
   ff-only when clean; report-only otherwise; status written to
   `registry/sync-status.txt`).
2. **Builder isolation:** `nf-area.sh create <name>` exports origin/exo into
   `~/nf-env/areas/<name>` via `git archive` (read-only on the repo; never touches any
   working tree) and registers a private CDP port. Port scheme: env range starts at
   **9411**, +1 per area, recorded in `registry/ports.tsv`. Legacy estate allocations
   9381 / 9393 (dev-loop/demo trees) sit outside the env range and are not reused.
3. **Jenkins:** one parameterized template job `nova-fox-e2e-template`
   (params TREE, COMMIT, MODE=full|smoke) disk-installed once. Invocation while REST is
   down is encapsulated in `nf-jenkins.sh`: copy template → one-shot TimerTrigger
   (~4 min out) → restart Jenkins **only if no build is running** (refuses otherwise).
   When the LDAP realm is fixed, REST triggering replaces this script; the template
   job itself stays.
4. **Staging:** `nf-stage.sh` is the only staging route: hub → awsbox
   `/home/wbic16/fox-phext-launch/site/index.html`, sha256 printed and compared at both
   ends. `--check` mode round-trips a probe file and deletes it — ships nothing.
5. **Manifest:** `~/nf-env/ENVIRONMENT.md` (hub) — standing authorization, toolchain,
   port allocation, template job, staging path, GREEN definition, per-leg evidence,
   and the computed status line. The in-repo copy (docs/ENVIRONMENT.md) is the one
   deferred step: committing to exo mid-flight under demo28/29/30 is avoided by
   design; follow-up commands are recorded in the manifest itself.
6. **Briefs:** `~/workspace/nova-fox/BUILD-QUEUE.md` gains an environment section so
   future briefs reference the clone of record, manifest, template job, and staging
   script instead of ad-hoc steps.

## 4. GREEN — the definition

The environment is GREEN only when one full verification cycle passes end to end,
computed by `assemble-manifest.sh` from leg evidence (never asserted by hand):

- **Leg 1 — sync:** `nf-sync.sh` ran; fetch_rc = 0; verdict ∈ {SYNCED, FF-UPDATED,
  REPORT-ONLY} (REPORT-ONLY is a pass: it is the correct state while in-flight
  builder work occupies the clone).
- **Leg 2 — unit:** `test3.mjs` green (exit 0) inside isolated area `verify1`,
  exported fresh from origin/exo.
- **Leg 3 — Jenkins:** one run of the template job (one-shot copy, TREE=demo26,
  MODE=smoke) finished with result SUCCESS.
- **Leg 4 — staging:** `nf-stage.sh --check` round-tripped its probe with matching
  sha256 at both ends (verdict STAGE-ROUTE-OK) and removed the probe.

Status line format in the manifest: `ENVIRONMENT: GREEN|RED — EE <n> — <timestamp>`,
with failed legs named when RED. No builder run starts inside the environment
before GREEN.

## 5. Dispatch log (qexo stage-1 spool jobs)

All setup work ran as qexo stage-1 spool jobs (submitted via
`~/qexo-dispatch/qexo-dispatch.py submit`, executed by dispatchd on the hub,
checkpointed per stage). My own SSH use was limited to recon, submission, and
read-back verification. Job payloads (scripts + template XML) are kept at
`~/workspace/nova-fox/qexo-env/` with the generator `gen_submit.py`.

| Job | ID | Title | Result |
| --- | --- | --- | --- |
| probe | 20261126-222640-60cd68 | probe: qexo-env recon ping | done, exit 0 (~1 s) |
| A | 20261126-223200-46acdd | scaffold environment scripts + template source (10 stages) | done, all stages exit 0 |
| B | 20261126-223223-c83afb | clone-of-record sync check | done, exit 0 |
| F | 20261126-223225-06c6b6 | staging dry check (probe round-trip) | done, exit 0 |
| C | 20261126-223257-122be3 | isolated area verify1 + unit suite | done, all stages exit 0 |
| D | 20261126-223417-80c3db | jenkins template install + one-shot verify run (demo26 smoke) | done, all stages exit 0 |
| E | 20261126-223515-88909f | collect jenkins verify build result | done, exit 0 |
| H | 20261126-223517-8feb17 | refresh unit result summary (nf-unit grep fix + rerun) | done, all stages exit 0 |
| I | 20261126-223931-4ea20e | jenkins-user git safe.directory for clone of record | done, exit 0 |
| G | 20261126-223943-39f356 | assemble manifest + environment status | done, exit 0 |

Job I exists because of a wart found during leg 3: the template's first run
printed an empty repo HEAD — Jenkins runs as user `jenkins`, and git refused
to read the wbic16-owned clone ("dubious ownership"). Job I added
`safe.directory /home/wbic16/nf-repo` to the jenkins user's git config and
verified `git rev-parse HEAD` works as that user, so the template's COMMIT
check is real for future runs.

## 6. Verification evidence (the GREEN cycle)

- **Leg 1 — sync (Job B, EE 1017):** `registry/sync-status.txt` — fetch_rc: 0;
  head 630cf54f…, origin_exo 0b2222f2…, behind 1 / ahead 0; worktree DIRTY with
  exactly the two in-flight items found in recon (`M builds/demo21/cdp_test3.mjs`,
  `?? builds/demo28/`); verdict REPORT-ONLY. Cross-checked against independent
  recon: identical. The clone was not moved an inch.
- **Leg 2 — unit (Jobs C + H):** area `verify1` exported fresh from origin/exo
  0b2222f2… and registered at CDP port **9411** (`registry/ports.tsv`).
  `registry/unit-verify1.result`: `exit:0` / **"435 passed, 0 failed"**
  (engine/integration/test3.mjs inside the isolated area).
- **Leg 3 — Jenkins (Jobs D + E):** template job `nova-fox-e2e-template`
  disk-installed; one-shot copy `nova-fox-e2e-run-demo26-223418` created by
  nf-jenkins.sh (TimerTrigger ~4 min out, Jenkins restarted while idle);
  build 1 log shows the template header (TREE=demo26 MODE=smoke), Playwright
  Chromium resolved, **"435 passed, 0 failed"**, **Finished: SUCCESS**.
  `registry/jenkins-verify.result`: result: SUCCESS.
- **Leg 4 — staging (Job F):** probe `nf-stage-probe-1795753946.txt`
  round-tripped hub → awsbox; sha256 identical at both ends
  (0498937db240f418e1a1ee971215680aef20d92224cfacbff5a9fbbf3093a22b);
  probe removed from awsbox afterwards; verdict STAGE-ROUTE-OK. The staged
  index.html from the in-flight demo30 work was not touched.
- **Status (Job G):** `~/nf-env/ENVIRONMENT.md` first line —
  **ENVIRONMENT: GREEN — EE 1018 — 2026-11-26T22:39:44-06:00** — computed by
  assemble-manifest.sh from the four legs' evidence files.

**The environment turned GREEN at EE 1018 (2026-11-26 22:39:44 CST).**
That is the signal: new Nova Fox builder work may now be dispatched into this
environment. The three in-flight builds (demo28 in ~/nf-repo, demo29 — its
untracked tree appeared in ~/nf-repo during this setup, also untouched —
demo30 in ~/nf30-repo) continue outside it and were not disturbed: post-setup
integrity check shows ~/nf-repo still at 630cf54 with only the builders' own
changes present, and ~/nf30-repo untouched (mtime predates this setup).

## 7. What remains / deferred

1. **In-repo manifest copy** (docs/ENVIRONMENT.md in wbic16/nova-fox): the one
   deferred step, by design, while demo28/29/30 are in flight. Exact follow-up
   commands are recorded in the manifest's Deferred section.
2. **Jenkins LDAP realm fix** (separate, unassigned): until the directory gains
   an `admin` entry (or the realm changes), nf-jenkins.sh's disk-install +
   restart pattern is the invocation path. The template job itself is
   trigger-agnostic and survives the fix.
3. **qexo CLI dispatch core**: enqueue is unusable from a user shell (per-user
   state unborn) and the system state's dispatch index is missing
   (doctor-fixable), with no autonomous executor bound to it. If the estate
   later wants CLI-dispatched builders, the work is: birth/repair the CLI
   dispatch state deliberately, then bind an executor. The stage-1 spool used
   here is the hub's working qexo executor today.
4. **Generalization:** the env scripts are Nova Fox-shaped only in their
   constants (repo path, staging target, job names, port base). A second repo
   adopts the frame by copying ~/nf-env, changing those constants, and running
   the same four-leg cycle to its own GREEN.
