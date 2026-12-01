# BACKING REGISTER — first pass (EE 1844)

Standing rule (Will, EE ~1844): **"work must always be backed by a github repo, or flagged for purge — do not collect content like this without a plan."**

Scope: the 15 git repos under `~/workspace/` with **no git remote**, found by the EE 1844 audit. For each: canonical-home check (a) wbic16 GitHub via the custom.github connector (repo probes + commit-hash lookups, read-only), (b) hub-side clones on aletheia-core (targeted name check). History containment tested by asking GitHub whether the hatch HEAD (and sampled ancestors) exist in the candidate repo: HTTP 200 = present, 422 = absent. No remotes were set, nothing was pushed, fetched into, moved, or deleted.

Verdicts: **BACKED-ELSEWHERE** (canonical home named; hatch history contained; hatch copy is a stale duplicate) · **DIVERGED** (canonical home exists but hatch holds commits it lacks) · **UNBACKED** (no canonical home; local-only — needs a repo minted by Will or a purge flag) · **MIGRATION-IN-FLIGHT**.

| Repo | Local commits | Local HEAD | Canonical home | Verdict | Evidence |
|---|---|---|---|---|---|
| research-tracker | 456 | `af1da9a3100c` | none | **UNBACKED** | `GET /repos/wbic16/research-tracker` → 404; repo search `research-tracker user:wbic16` → total_count 0. No hub clone (hub holds only `research-tracker-epistemic-*` work dirs, not a clone of this repo). Newest local: 2026-11-30 "Paper 111 phextura absorption…". 456 commits exist only on hatch. |
| thirst-quest | 64 | `d05ba93eb13b` | none | **UNBACKED** | `GET /repos/wbic16/thirst-quest` → 404; search → total_count 0. No hub clone. Newest local: 2026-11-30 "Paper 111 filing complete…". |
| cw-wishnode | 40 | `f3ef2f814c9c` | none | **UNBACKED** | `GET /repos/wbic16/cw-wishnode` → 404. `wbic16/wishnode` exists but is a **different project** (its HEAD `9dcd7ae` "Update README.md — Dropped microk8s, added ollama"; hatch HEAD absent, 422) — ruled out by content. Hub `~/cw-wishnode` exists but is a plain directory, **not a git repository**; `~/cw-wishnode-staging` likewise. Wavelet-5 goal #2 (ship cw.wishnode.net) rests on this local-only history. |
| bickford-llama-ranch | 23 | `83f40bca2a91` | wbic16/ranch (candidate) | **DIVERGED** | `wbic16/ranch` exists (HEAD `49d09ddb` "stream consciousness EE 1840"). Hatch commits sampled at HEAD, HEAD~1, ~5, ~10, ~20 — **0 of 5 present** in wbic16/ranch (all 422). No shared history found; the hatch 23 commits (deploy tooling, newest 2026-11-22 "deploy-all: parallel step pool…") appear nowhere in the canonical candidate. If wbic16/ranch is the intended home, all 23 hatch commits are unlanded work. |
| nova-fox | 21 | `db13ae21546b` | wbic16/nova-fox | **MIGRATION-IN-FLIGHT** | Migration of this tree into `wbic16/nova-fox` (`design/` + `nova-fox-restructure/`) already dispatched separately (EE 1843 ruling). Skipped here per instructions. |
| console-phext-io | 7 | `59b55d885eef` | wbic16/console-phext-io | **BACKED-ELSEWHERE** | Repo exists; hatch HEAD `59b55d8…` **present** in it (commit lookup → 200). Canonical HEAD `10ee1a0b` "Merge repo-creation commit into exo — histories unified, staged tree content kept". Hatch copy is an ancestor — a stale duplicate; canonical home is ahead. |
| mac-mini | 6 | `dea1ed84f21d` | none | **UNBACKED** | `GET /repos/wbic16/mac-mini` → 404; `wbic16/little-mac` → 404. No hub clone under either name. Newest local: 2026-11-27 "Part 5: Android -> Mac mini…" (little-mac programme record). |
| emise-tools | 5 | `214ee9b3a44e` | wbic16/penelope-tools (renamed successor) | **DIVERGED** | `wbic16/emise-tools` does not exist (probe fails); repo search `emise-tools user:wbic16` returns exactly one repo: **wbic16/penelope-tools** (the renamed tools repo; its HEAD `1618327b` "emise.phext hourly journal 2026-11-30"). Hatch commits sampled at HEAD, HEAD~1, and root (`d940c789` "emise-tools: archive of tools built 2026-10-30") — **0 of 3 present** in penelope-tools (all 422). The pre-rename lineage (5 commits, Oct 2026) was never carried into the successor. |
| phext-portal | 5 | `5b9e5b99a71e` | none | **UNBACKED** | `GET /repos/wbic16/phext-portal` → 404. No hub clone. Newest local: 2026-11-29 "deploy.sh provenance guard: refuse anything but an annotated deploy-* tag on exo…". |
| pem | 4 | `17b5f394d753` | none | **UNBACKED** | `GET /repos/wbic16/pem` → 404. No hub clone. Newest local: 2026-11-27 "RENAME.md: the rename runbook…" (Penelope rename record). |
| echolocation | 3 | `7552684d19c9` | wbic16/echolocation | **DIVERGED** | Repo exists (HEAD `45ad857a` "README: provider connection instructions — SSO identity, approval, ping pipeline…"). **All 3 hatch commits absent** (HEAD, HEAD~1, root `4af640f3` "Echolocation synthesis: Claude PR #1…" — all 422). Two separate lineages under one name: GitHub holds the provider-service line; hatch holds the theory/synthesis line (newest 2026-11-28 "Recursive transfer theory…"). |
| provider-mailboxes | 3 | `37b9a1700af3` | none | **UNBACKED** | `GET /repos/wbic16/provider-mailboxes` → 404. No hub clone. Newest local: 2026-11-28 "Fast loops: poller + manifest services + rollout…". |
| enki-promo | 2 | `72fd458eec2d` | none | **UNBACKED** | `GET /repos/wbic16/enki-promo` → 404. No hub clone. Newest local: 2026-11-28 "Inscription record for the Enki welcome post". |
| little-mac-voice | 1 | `2cf546e19095` | none | **UNBACKED** | `GET /repos/wbic16/little-mac-voice` → 404. No hub clone. Single local commit 2026-11-28 "little-mac-voice: lilly mic -> little-mac MLX Whisper route…". |
| echolocation-build | 0 (see note) | — (no HEAD) | none | **UNBACKED — EMPTY REPO** | Diagnosis: `git init` was done (branch `master`) but **no commit was ever made** — `rev-parse HEAD` fails with "unknown revision" and `git log` reports "your current branch 'master' does not have any commits yet". All content is untracked: a Rust project (`Cargo.toml`, `Cargo.lock`, `SPEC.md` 19 KB, `README.md`, `DEMO.md`, `src/`, `tests/`, `demo.sh`, dated 2026-11-22). Not corrupt — simply never committed, so there is no history to back up until a first commit exists. `wbic16/echolocation-build` not probed as a home; the related `wbic16/echolocation` holds a different lineage (see echolocation row). |

## Summary counts

- BACKED-ELSEWHERE: 1 (console-phext-io)
- DIVERGED: 3 (bickford-llama-ranch → wbic16/ranch, emise-tools → wbic16/penelope-tools, echolocation → wbic16/echolocation) — hatch holds **31 commits** (23 + 5 + 3) that no canonical home contains.
- MIGRATION-IN-FLIGHT: 1 (nova-fox)
- UNBACKED: 10 (research-tracker 456, thirst-quest 64, cw-wishnode 40, mac-mini 6, phext-portal 5, pem 4, provider-mailboxes 3, enki-promo 2, little-mac-voice 1, echolocation-build 0/never committed) — **581 local commits** (plus one uncommitted tree) exist only on this VM, which is replaced roughly every 2 hours. Under the rule each needs a GitHub repo minted by Will or an explicit purge flag.

Hub-side check (aletheia-core, targeted names only): of the 15 names, only `~/cw-wishnode` exists as a directory and it is **not** a git clone; no hub clone backs any other row. (The hub's many `nf-*` dirs are nova-fox worktrees; `research-tracker-epistemic-*` are per-paper work dirs, not a clone of research-tracker.)

## Non-git top-level directories — FLAGGED-FOR-PURGE (class)

The EE 1844 audit counted **809 non-git top-level directories** under `~/workspace/`. Under the standing rule the whole class is **FLAGGED-FOR-PURGE**: each directory must either gain a GitHub backing (or a named canonical home) or be purged on Will's keep/purge decision. Nothing in this class was deleted or moved by this pass.

Standing exceptions (not work product awaiting backing — held out of the purge class):

- `phext/` — Will's phexts and the Python parser; the phexts are SQ/ranch-hosted, which is their backing.
- `goals/` + `objectives/` — runtime goal state, maintained by the runtime.
- `custom-skills/` + `custom-connectors/` — inscribed in skills.phext / the connector registry respectively; that inscription is their record of backing.
- `memory/` + `user/` + `profile-images/` — runtime state (memory tree, user-supplied files, profile media), not work product.

First-pass register compiled EE 1844 (computed EE 1841) from live checks: local `git rev-list`/`rev-parse` per repo, GitHub API probes and commit lookups via the custom.github connector, and a targeted hub directory check. Read-only throughout.
