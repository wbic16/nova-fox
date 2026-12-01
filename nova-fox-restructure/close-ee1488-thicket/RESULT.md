# CLOSE verification — THE THICKET (monster stream, demo94) — EE 1488

- Verified: 2026-11-29 05:29 CST (2026-11-29T11:29:23Z), EE 1488
  (EE = floor((1795951763 − 1795327200)/420)+1 = 1488)
- Mode: READ-ONLY only. No edit, commit, push, stage, or install performed.
- Route: `fleet-ssh.sh` per ~/TOOLS.md — aletheia-core (100.88.154.1, wbic16)
  direct via Tailscale proxy; awsbox (100.78.221.38) nested via the hub.
- Claims checked are from DEV-LOOP-LOG.md EE 1487 consumer entry:
  THE THICKET SHIPPED + STAGED at EE 1487, stamp commit
  b658c761656a4a56e5546e9dc10b6938c31a7686 pushed to exo,
  full staged sha256 bc62c63f8b46d439ad236004e1afb58e30051faf44dafa50dc5b46baa4eb688b,
  site/index.html sha256 364f0e8b82b5c67de172cc3fd0469ba37c15dafa9788c4a2a3b4ef7853a39de9,
  unit 1683/0, Jenkins nova-fox-e2e #95 265/0 (unit/Jenkins counts are log
  claims — not re-run in this read-only verification).

## Hub — aletheia-core, ~/nf-repo

- HEAD: `b658c761656a4a56e5546e9dc10b6938c31a7686` — MATCHES the EE 1487 stamp commit.
- Branch: `exo`
- git log --oneline -5 head lines:
  - `b658c76 demo94: stamp NF_SHIP_EE:1487`
  - `07965ff demo94: remove build/unit logs swept into the build commit (precedent trees carry no logs)`
  - `1593c00 demo94: THE THICKET (monster stream) — build, unit 1683/0`
- Remotes: only `origin` = `git@github.com:wbic16/nova-fox.git` (fetch/push).
- ls-remote exo branch: `git ls-remote origin exo` →
  `b658c761656a4a56e5546e9dc10b6938c31a7686	refs/heads/exo` — MATCHES HEAD.
  - Clarification, not a mismatch: `git ls-remote exo HEAD` fails (exit 128,
    "fatal: 'exo' does not appear to be a git repository") because there is
    no remote *named* `exo`; `exo` is the branch on remote `origin`.
- Tracked dirty count: **0** (`git status --porcelain --untracked-files=no` empty).
  - For completeness, full status shows 5 untracked entries (not tracked-dirty):
    `builds/demo28/`, `builds/demo74/`, `builds/demo75/`, `builds/demo76/`,
    `hub-verify-ee1080-readonly.sh`.
- `builds/demo94/index.html`:
  - sha256: `bc62c63f8b46d439ad236004e1afb58e30051faf44dafa50dc5b46baa4eb688b` — MATCHES the claimed full staged sha256.
  - size 6,262,406 bytes.
  - `NF_SHIP_EE:1487` count: **1** (only ship token present, exactly once).
- `builds/demo94/lite.html`:
  - sha256: `cdaa08af1f41e9df23543a51f9499bd5b12b3739b5bbb8a583dd92fbf5154b62`
    — matches the hub lite hash cited in the EE 1487 log entry (`cdaa08af…`).
  - `NF_SHIP_EE:1487` exactly once.
- `builds/demo94/assets/1487`: present; **53 files** recursively
  (41 top-level entries — the log's "53 files" is the recursive count).
- REBASE-NEEDED in top-level `~/nf-repo/*.md`: **0 total**
  (BUILD-QUEUE.md 0, JOY-BANTER-DRAFT-EMISE.md 0, JOY-BANTER.md 0,
  MR-ENTRY.md 0, README.md 0; grep exit 1 = no matches).

## awsbox — via hub route, staging slot ~/fox-phext-launch/site/

- Host: ip-172-30-1-197, user wbic16.
- `site/nova-fox-full.html` sha256:
  `bc62c63f8b46d439ad236004e1afb58e30051faf44dafa50dc5b46baa4eb688b` — MATCHES hub demo94/index.html and the claimed full staged hash.
- `site/index.html` sha256:
  `364f0e8b82b5c67de172cc3fd0469ba37c15dafa9788c4a2a3b4ef7853a39de9` — MATCHES the claimed site/index.html hash.
- Ship tokens in staging: both files contain exactly 1 × `NF_SHIP_EE:1487`.
- `site/assets/1487`: **present**, **53 files** recursively (41 top-level entries).
- Staging assets tree also contains earlier EE dirs (1037…1477) and cover.jpg, as expected.

## awsbox — webroot (NOT installed check)

- Webroot per `~/fox-phext-launch/install.sh`: `/sites/web/fox.phext.io`
- `index.html` sha256: `bccecf3ebd14eeabe1ba46c6b810f86056dfea80486e10293d3f5495d8e2bde4`
- `nova-fox-full.html` sha256: `10bb5078493db367a87332b7456c2f287b51ffe0df519333defb71a67ba0f735`
- Both webroot files contain exactly 1 × `NF_SHIP_EE:1440` — webroot still serves the EE 1440 build.
- `assets/1487` in webroot: **NO** (absent). `assets/1440`: YES (present).

## Verdict

**MATCH — no ship-state mismatch found.** THE THICKET / demo94 is at the
EE 1487 stamp commit on exo (hub HEAD = ls-remote origin/exo =
b658c761656a4a56e5546e9dc10b6938c31a7686, tracked-dirty 0), the staged
awsbox slot hashes match the log exactly at both ends, assets/1487 is
present in staging with 53 files, no REBASE-NEEDED flags in top-level
repo *.md, and the webroot was not installed over — it still serves
EE 1440 with no assets/1487. Install remains Will's sudo step.
