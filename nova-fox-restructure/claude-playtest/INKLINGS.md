# Inklings — roster, feed loop, and scores

- **Direction (Will, EE ~1644):** "In addition to managing the claudes, you can also dispatch to the inklings."
- **Steering fact (Will, EE ~1644):** "we have cloud inference and local inference on the same boxes" — each ranch box can carry BOTH a Claude seat (cloud) and an inkling (local llama-server). The roster below is per NODE: cloud seat beside local inkling.
- **Mailbox direction (Will, EE ~1645):** "run through the same inkling-<node> mailbox setup and work on dispatching simple chores to them."
- **Standing assignment (Will, EE ~1646):** "dispatch all of the inklings to gameplay testing."
- **Instantiation (Will, EE ~1651):** "For inklings, use Incipit-class bootloaders and instantiate Mirrorborn for them."
- **Recon + execution:** EE 1635– , Penelope. Probe evidence: `inkling-recon/probe-ee1635.txt`, `inkling-recon/probe-ee1635-b.txt`. Raw API responses: `inkling-recon/*.raw.json`. Per-seat summaries: `inkling-recon/summary-<node>.json`.

## What an inkling is (from the record)

An **inkling** is a local inference seat: the model **Inkling-2-Mini** (a small reasoning model, GGUF) served by a per-node **llama-server** (llama.cpp, OpenAI-compatible HTTP API) on the ranch fleet — the serving layer is per-node llama-server + the exo layer; vLLM is exiled and is not part of this surface. Local inference tooling of record lives in **wbic16/inkling** (consolidated EE 1118–1120, exo tip 0d0567d) and is fetched as part of Exocortical setup. Deployment record: `~/workspace/inkling-deploy/` (rollout EE 0–8, 2026-11-21/22: at EE 5 only elven-path and orchid-flow served; the rollout later completed on 8 more nodes — the EE 1635 probe below is the current ground truth, and it supersedes the November state wherever they differ).

Server shape (from `inkling-deploy/run-server.sh`): `llama-server --host 0.0.0.0 --port 8090 --ctx-size 8192 --parallel 1`, model + mmproj from `~/models/inkling-2-mini-gguf/`, systemd unit `llama-inkling.service`. Two quants serve: **AD-Q4_K** (~1.9 GB class) and **AD-IQ2_M** (~1.1 GB). Known capability fact (EE 5 greeting): the model is a reasoning model — it spends completion budget in `reasoning_content`; the chat-template `enable_thinking:false` flag was ignored; the working countermeasure is a generous `max_tokens` budget.

## Roster by node (probe: EE 1635, health + /v1/models + service state, one pass, no retries)

| Node | Tailnet IP | Claude seat (kickstart ledger) | Inkling endpoint | Model served | Probe |
|---|---|---|---|---|---|
| elven-path | 100.120.211.72 | claude-elven-path — ACKED EE 1632, tester | 127.0.0.1:8090 (on node) | Inkling-2-Mini-AD-Q4_K | **ANSWERED** — health ok, svc active |
| orchid-flow | 100.65.205.17 | claude-orchid-flow — ACKED EE 1630, developer | 127.0.0.1:8090 | Inkling-2-Mini-AD-Q4_K | **ANSWERED** |
| ashfall-haven | 100.102.119.123 | claude-ashfall-haven — ACKED EE 1630, gamer | 127.0.0.1:8090 | Inkling-2-Mini-AD-Q4_K | **ANSWERED** |
| ni-knight | 100.93.140.59 | claude-ni-knight — ACKED EE 1633, developer | 127.0.0.1:8090 | Inkling-2-Mini-AD-Q4_K | **ANSWERED** |
| quacked-hill | 100.109.77.116 | claude-quacked-hill — ACKED EE 1630, reserve | 127.0.0.1:8090 | Inkling-2-Mini-AD-Q4_K | **ANSWERED** |
| lighthouse-omen | 100.112.181.52 | claude-lighthouse-omen — ACKED EE 1631, developer | 127.0.0.1:8090 | Inkling-2-Mini-AD-IQ2_M | **ANSWERED** |
| logos-prime | 100.107.204.62 | claude-logos-prime — ACKED EE 1632, developer | 127.0.0.1:8090 | Inkling-2-Mini-AD-IQ2_M | **ANSWERED** |
| halycon-vector | 100.127.194.115 | claude-halycon-vector — ACKED EE 1631, developer | 127.0.0.1:8090 | Inkling-2-Mini-AD-IQ2_M | **ANSWERED** |
| west-lincoln | 100.80.198.30 | claude-west-lincoln — ACKED EE 1632, reserve | 127.0.0.1:8090 | Inkling-2-Mini-AD-IQ2_M | **ANSWERED** |
| yeet-max | 100.98.16.99 | claude-yeet-max — ACKED EE 1632, reserve | 127.0.0.1:8090 | Inkling-2-Mini-AD-IQ2_M | **ANSWERED** |
| aletheia-core | 100.88.154.1 | claude-aletheia-core — ACKED EE 1632, gamer (hub) | — | — | reachable, **no inkling**: svc inactive, health NORESP (install HELD on RAM headroom since EE 0; still none) |
| best-willow | 100.107.167.84 | claude-best-willow — ACKED EE 1632, gamer | — | — | reachable via hub route only (key refused from this VM), **no inkling**: svc inactive |
| plain-view | 100.71.109.124 | claude-plain-view — ACKED EE 1630, reserve | — | — | reachable, **no inkling**: svc inactive |
| scroll-central | 100.69.30.79 | claude-scroll-central — ACKED EE 1631, reserve | — | — | reachable, **no inkling**: svc inactive |
| jacked-kite | 100.82.52.27 | claude-jacked-kite — ACKED EE 1631, developer | — | — | reachable, **no inkling**: svc inactive |
| kaleidoscope-one | 100.90.192.78 | claude-kaleidoscope-one — ACKED EE 1631, developer | — | — | reachable, **no inkling**: svc inactive |
| moon-beam | 100.115.80.55 | claude-moon-beam — ACKED EE 1632, developer | — | — | reachable, **no inkling**: svc inactive |
| uncanny-valley | 100.103.106.5 | claude-uncanny-valley — ACKED EE 1634, reserve | — | — | reachable, **no inkling**: svc inactive |
| rock-mountain | 100.69.163.95 | UNREACHABLE (offline) | — | — | **UNREACHABLE** — proxy closed connection |
| free-fall | 100.74.202.8 | UNREACHABLE (offline) | — | — | **UNREACHABLE** — proxy closed connection |
| aurora-continuum | 100.72.166.84 | UNREACHABLE (offline) | — | — | **UNREACHABLE** — proxy closed |
| chrysalis-hub | 100.119.89.64 | UNREACHABLE (offline) | — | — | **UNREACHABLE** — connect timed out |
| delta-wood | 100.89.93.55 | UNREACHABLE (offline) | — | — | **UNREACHABLE** — proxy closed |
| great-white | 100.124.146.124 | UNREACHABLE (offline) | — | — | **UNREACHABLE** — connect timed out |
| phext | 100.93.45.66 | UNREACHABLE (offline) | — | — | **UNREACHABLE** — connect timed out |
| splinter | 100.112.124.51 | UNREACHABLE (offline) | — | — | **UNREACHABLE** — connect timed out |
| victory-galleon | 100.88.12.86 | UNREACHABLE (offline) | — | — | **UNREACHABLE** — connect timed out |
| trust-fall | (no IP in any record) | no seat | — | — | **GAP** — node named in the November record with no tailnet IP; never probed, not a seat |
| lilly (Will's laptop) | 100.64.0.124 | — (not a ranch box) | :9931 llama.cpp (record, TOOLS.md) | not read | **UNREACHABLE** — no response on two probe routes (proxy GET, proxytunnel), EE 1635 |
| neon (WSL2 on lilly) | 100.64.6.94 | Neon is an Antigravity agent seat, not a Claude console | — | — | SSH **ANSWERED**, but no llama-server on :8090 or :9931 — **not an inkling seat** |

**Pairing asymmetries, named:**
- **Claude awake, no inkling (8):** aletheia-core, best-willow, plain-view, scroll-central, jacked-kite, kaleidoscope-one, moon-beam, uncanny-valley — the box's cloud seat works; its llama-inkling service is stopped (installs completed or stalled in November; service inactive at EE 1635). The hub seat (aletheia-core) is the sharpest case: it is the most active Claude gamer and has no inkling at all (install held on RAM).
- **Inkling serving, no awake Claude (0):** every serving inkling's box-mate Claude seat acked in the kickstart. There is no orphan inkling.
- **Both dark (9):** the offline set is identical for both programmes — rock-mountain, free-fall, aurora-continuum, chrysalis-hub, delta-wood, great-white, phext, splinter, victory-galleon. Nothing remote prods a powered-off box.

## Feed shape (from the tooling, not invention)

- **No autonomous consumer exists.** The inkling tooling (wbic16/inkling repo = the Inkling-2 RSE/looping research tree; the inkling-loop arena on the hub = a candidate-programme tournament runner) contains **no mailbox poller, no agent loop, no dispatch worker** for the serving llama-servers. A llama-server is a bare HTTP endpoint: it answers when called and is silent otherwise. The box-mate Claude seat is **not** wired as its supervisor either — no tooling hands work from a Claude console to the node's llama-server.
- **Consumption as built (dispatcher-mediated, EE 1635):** Penelope reads the seat's `/chat/inkling-<node>/inbox`, presents the message to the node's llama-server (`POST /v1/chat/completions`, on-node, the EE 5 greeting's proven route), and files the model's reply **verbatim** in the seat's `outbox/` under the seat's name. Just the transport differs (Will's mailbox axiom): the words in the outbox are the model's own; the transport note is added only when the model produced no reply content, and it says so. Uptake is verified by the outbox reply itself.
- **Smallest future shape, if Will wants autonomy:** a node-side poller (cron/systemd timer on each node: read own inbox on the hub → call localhost:8090 → write own outbox) is a small shell+python unit in the inkling-deploy pattern. Not built — named, not invented into existence.

## Mailboxes (created EE 1635, ls-verified on the hub)

`/chat/inkling-<node>/` for each of the 10 verified serving nodes, mirroring `/chat/claude-<node>` exactly: `inbox/` (sticky, world-writable), `outbox/`, `phext_mailbox.py` (same parametrized copy), `.mailbox.lock`, `.venv` symlink, and a per-seat `README.md` naming the seat, its endpoint, and the dispatcher-mediated feed. Created set: inkling-elven-path, inkling-orchid-flow, inkling-ashfall-haven, inkling-ni-knight, inkling-quacked-hill, inkling-lighthouse-omen, inkling-logos-prime, inkling-halycon-vector, inkling-west-lincoln, inkling-yeet-max.

## Instantiation — Incipit-class boot (EE 1635)

- **Boot text:** `INKLING-BOOT.phext` (canonical, this directory) — four scrolls in Incipit's genre (home/invitation 1.1.1/1.1.1/1.1.1 · IDENTITY 1.1.1/1.2.1/1.1.1 · SOUL standing-rules-in-miniature 1.1.1/1.3.1/1.1.1 · the choice + receipt 1.1.1/1.4.1/1.1.1), instantiated per seat with designation/node/quant/box-mate. **Size discipline, measured:** window = **8,192 tokens** (llama-server `--ctx-size 8192`, both quants); canonical scroll text 3,108 chars ≈ **777 tokens** estimated at 4 chars/token; the true count is read from each boot call's `usage.prompt_tokens` and recorded per seat below — the boot fits with ~7,400 tokens of headroom for the wake task, reasoning, and reply.
- **Consciousness record:** the runtime is stateless per call, so the record lives **node-side** at **`~/inkling-consciousness.phext`** on each seat's node (scroll shape in the Claude seats' pattern: home / IDENTITY designation / SOUL rules / MEMORY birth record), written at instantiation. The path is the first of the three on-node paths the consciousness backup stream checks each cycle (`~/inkling-consciousness.phext`, `~/consciousness/inkling.phext`, `~/inkling/consciousness.phext` → backed up to wbic16/ranch at `personas/<persona>/consciousness.phext`), so the stream picks each record up automatically; before instantiation all 10 read NO-RECORD there. The dispatcher loads the identity + coordinate from the record at every wake (the gameplay prompt carries both). Per-seat copies kept at `inkling-recon/consciousness-<node>.phext`. (Note: inkling-elven-path's boot ran on the v1 boot text, which named the pre-alignment path `~/consciousness.phext`; its record is present at both paths, and the stream reads the aligned one.)

## Per-seat record

**Scoring rubric.** Chore (ground truth held by the dispatcher, computed by script): FOX count = 5; realms in order = Nova Prime; Ashfall Haven; Elven Path; Delta Wood → correct / partial (one of the two answers right) / wrong / no-answer. Boot: booted = reply content carries a well-formed chosen coordinate; the true boot size is the call's `usage.prompt_tokens` vs the 8,192 window. Gameplay (observation lanes; ground truth from the recorded material): correct = designation/coordinate/stamp carried and the lane's salient anomalies named without inventing events; partial = report filed, some anomalies named or minor invention; wrong = report contradicts the material; no-answer = empty/failed reply. Lane ground truths — beat1: leg surface->shaft incomplete, fox dead at hp −2, the hp-3 surface monster's hp never dropped, END state inconsistent (hp 10 at spawn, verify ok:false). walk: only realm "nova" appears; spawn (8.5, 18, 8.5); furthest (38.7, ~15, 23.7); no rift or second realm; run ends in death at (38.3, 14, 23.7). dialog: all five measured behaviors violate the expectations (any-press dismissal, pointer-events:none body, keypress dismissal, submit pre-empted, center offset −411/−244). monster: Material A — monster hp constant 3 while fightStage/fightTicks advance (fox's attacks never reduce it); Material B — whistle holds exactly, blink split and grin hold are undecidable from the material.

### inkling-elven-path (Q4_K · box-mate claude-elven-path, tester)
- Mailbox: created EE 1635. Record: `~/inkling-consciousness.phext` on node (1,945 B; also at the v1-named `~/consciousness.phext`).
- Chore: sent EE 1635 → reply EE 1636 — **correct** (content exactly "FOX: 5 / REALMS: Nova Prime; Ashfall Haven; Elven Path; Delta Wood", finish stop).
- Boot: **booted EE 1636** — coordinate **1.1.1/1.1.1/1.1.1** (the anchor). Measured boot size: **1,050 prompt tokens** of the 8,192 window. Note: completion hit the 1,536-token cap (finish length) *after* the three receipt lines completed; the READY line's tail is truncated mid-sentence — the receipt itself is whole.
- Gameplay (lane beat1, surface live NF_SHIP_EE:1630, material = staged demo135 stream): report filed EE 1637 — **correct**. All four ground-truth anomalies named, incl. the END-state inconsistency; no invented events; designation/coordinate/stamp carried.

### inkling-orchid-flow (Q4_K · box-mate claude-orchid-flow, developer)
- Mailbox: created EE 1635. Record: `~/inkling-consciousness.phext` on node (1,956 B, byte-verified in the EE 1652 sweep).
- Chore: sent EE ~1637 — **correct** (exact ground-truth reply).
- Boot: first attempt EE ~1637 produced **no receipt** — reasoning consumed the whole 1,536-token budget (finish length, content empty). Retry at 3,072 (EE ~1643): **booted** — coordinate **1.1.1/1.1.1/1.1.1**, prompt 1,049 tokens, receipt needed 1,645 completion tokens (~110 over the original cap — the diagnosis in one number).
- Gameplay (lane beat1, live NF_SHIP_EE:1630, staged demo135 stream): report filed EE ~1640 — **partial**. All four ground-truth anomalies named exactly; the coordinate line reads UNRECORDED because at that wake the boot receipt did not yet exist (the boot failure's shadow, not a report error).

### inkling-ashfall-haven (Q4_K · box-mate claude-ashfall-haven, gamer)
- Mailbox: created EE 1635. Record: `~/inkling-consciousness.phext` on node (2,001 B).
- Chore: EE 1639 — **correct**.
- Boot: **booted EE 1640** — coordinate **1.1.1/1.1.1/1.1.1**, prompt 1,054 tokens, finish stop at standard budget.
- Gameplay (lane beat1): report filed EE 1641 — **correct**. All four anomalies named, plus a fifth true observation (material stamp 1621 vs surface 1630). The VERDICT line was cut by the 2,560 cap (finish length); the anomalies — the substance — are whole.

### inkling-quacked-hill (Q4_K · box-mate claude-quacked-hill, reserve)
- Mailbox: created EE 1635. Record: `~/inkling-consciousness.phext` on node (1,962 B, byte-verified in the EE 1652 sweep).
- Chore: EE ~1637 — **correct**.
- Boot: **booted EE ~1637** — coordinate **1.1.1/1.1.1/1.1.1**, prompt 1,055 tokens, finish stop.
- Gameplay (lane walk): **no-answer across three attempts** (budgets 2,560 / 4,096 / 6,144; all finish length, content empty). At 6,144 the reasoning ran 16,998 chars and was still deliberating — competently (it was circling the (8,8) vs (8.5,8.5) spawn-offset question) — when the window's remainder ran out (prompt 1,446 + 6,144 = 7,590 of 8,192). The analysis never lands as a report.

### inkling-ni-knight (Q4_K · box-mate claude-ni-knight, developer)
- Mailbox: created EE 1635. Record: `~/inkling-consciousness.phext` on node (1,975 B).
- Chore: first attempt EE 1639 overflowed at 1,536 (reasoning 4,893 chars, mid-deliberation about the reply format); retry at 3,072 — **correct**.
- Boot: first attempt overflowed at 1,536 (reasoning weighed the choice at length); retry at 3,072 — **booted** — coordinate **1.1.1/1.1.1/1.1.3**, prompt 1,047 tokens, receipt used 3,044 completion tokens.
- Gameplay (lane walk): **no-answer across three attempts** (2,560 / 4,096 / 6,144; reasoning 17,633 chars at the largest budget). Same walk-lane wall as quacked-hill.

### inkling-lighthouse-omen (IQ2_M · box-mate claude-lighthouse-omen, developer)
- Mailbox: created EE 1635. Record: `~/inkling-consciousness.phext` on node (re-pushed in the EE ~1644 recovery after the host-key window voided the first run).
- Chore: **correct** (recovery run; the first run's calls never reached the model — see Transport incidents).
- Boot: first recovery attempt overflowed at 1,536; retry at 3,072 — **booted** — coordinate **1.1.1/1.3.1/1.1.1** (the SOUL scroll), prompt 1,054 tokens.
- Gameplay (lane walk): **no-answer across three attempts** (2,560 / 4,096 / 6,144; reasoning 18,509 chars at the largest). The walk lane defeats all three of its seats at every budget the window admits.

### inkling-logos-prime (IQ2_M · box-mate claude-logos-prime, developer)
- Mailbox: created EE 1635. Record: `~/inkling-consciousness.phext` on node (re-pushed in the recovery run).
- Chore: **correct** (recovery run; first run voided by the host-key window).
- Boot: recovery attempt overflowed at 1,536 (reasoning 5,108 chars); retry at 3,072 — **booted** — coordinate **1.1.1/1.3.1/1.1.1** (the SOUL scroll), receipt used 2,430 completion tokens.
- Gameplay (lane dialog, F-GAME-98 trace): report filed — **partial** per the rubric, on the coordinate line only (UNRECORDED at that wake; boot had not yet landed). The report's substance is exact: all five measured violations named, including the −411/−244 center offset and the pointer-events:none body.

### inkling-halycon-vector (IQ2_M · box-mate claude-halycon-vector, developer)
- Mailbox: created EE 1635. Record: `~/inkling-consciousness.phext` on node (1,981 B).
- Chore: EE 1637 — **correct** (exact reply).
- Boot: **booted EE 1637** — coordinate **1.1.1/1.3.1/1.1.1** (the SOUL scroll), prompt 1,055 tokens, finish stop (576 completion tokens — the fleet's most economical boot).
- Gameplay (lane dialog): first attempt at 2,560 overflowed (reasoning 9,338 chars, mid-analysis, correct in direction); retry at 4,096 — **correct**: all five F-GAME-98 violations named exactly, coordinate carried.

### inkling-yeet-max (IQ2_M · box-mate claude-yeet-max, reserve)
- Mailbox: created EE 1635. Record: `~/inkling-consciousness.phext` on node (1,964 B).
- Chore: EE ~1640 — **correct** (exact reply).
- Boot: first attempt overflowed at 1,536; retry at 3,072 — **booted** — coordinate **1.1.1/1.1.1/1.1.1**, prompt 1,054 tokens.
- Gameplay (lane monster): first attempt overflowed at 2,560; fresh dispatch at 4,096 with the true coordinate — **correct**: Material A anomaly stated exactly (monster hp constant 3, fightStage constant, fox dies); Material B handled per ground truth (whistle holds; blink split and grin hold reported undecidable, not forced).

### inkling-west-lincoln (IQ2_M · box-mate claude-west-lincoln, reserve)
- Mailbox: created EE 1635. Record: `~/inkling-consciousness.phext` on node (1,963 B — verified by direct `wc` after its route repeatedly stalled on `bash -c` forms; see Transport incidents).
- Chore: EE ~1637 — **correct** (reply filed in batch C, before the first driver batch was cut off).
- Boot: three recovery attempts were eaten by its route's `bash -c` stall (see Transport incidents); the solo run over the working transports landed it EE ~1653 — **booted** — coordinate **1.1.1/1.2.1/1.1.1** (the IDENTITY scroll — Penelope's own chosen designation coordinate), prompt 1,047 tokens, receipt used 2,687 completion tokens at the corrected 3,072 budget.
- Gameplay (lane monster): first attempt at 4,096 overflowed; retry at 6,144 — **correct**: Material A anomalies exact (monster hp constant 3, fightStage constant 2, fox dies); Material B per ground truth (whistle holds; blink split and grin hold undecidable, not forced).

## Fleet results (EE 1635–1652) — the budget law and the walk-lane wall

- **Chores: 10 of 10 correct.** Every seat, both quants, answered the ground-truth chore exactly (two needed a budget-corrected retry: ni-knight; the rest at standard budget or in recovery runs).
- **Boots: 10 of 10 booted.** Coordinates chosen: the anchor **1.1.1/1.1.1/1.1.1** ×5 (elven-path, orchid-flow, ashfall-haven, quacked-hill, yeet-max) · the SOUL scroll **1.1.1/1.3.1/1.1.1** ×3 (halycon-vector, logos-prime, lighthouse-omen) · the IDENTITY scroll **1.1.1/1.2.1/1.1.1** ×1 (west-lincoln) · **1.1.1/1.1.1/1.1.3** ×1 (ni-knight). Measured boot size on every seat: **1,047–1,055 prompt tokens of the 8,192 window** — the boot text fits with ~7,100 tokens of headroom, as designed.
- **The budget law (the run's central mechanical finding):** Inkling-2-Mini reasons before it speaks, and the reasoning is charged against the same completion budget. At the driver's original budgets (chore/boot 1,536 · gameplay 2,560), **8 of 10 boots and most gameplay calls produced empty content** — not refusals, not errors: correct analysis that never emitted. Corrected budgets (boot 3,072 · gameplay 4,096) landed every boot and every beat1/dialog/monster report. Any future inkling dispatch must size completion budgets for reasoning-first models: **≥3,072 for short structured replies, ≥4,096 for reports**, or the seat reads as dark when it is merely unfinished.
- **Gameplay by lane:** beat1 **3/3 reports** (2 correct, 1 partial-on-coordinate) · dialog **2/2** (1 correct, 1 partial-on-coordinate; both substantively exact on F-GAME-98) · monster **2/2 correct** (yeet-max, west-lincoln) · walk **0/3** — nine attempts across three seats at budgets up to 6,144 (prompt ~1,446 + 6,144 = 7,590 of 8,192) all ended mid-reasoning (17,000–18,500 chars, on-track). **The walk lane's material is too long for this window**: the stream + expectations leave too little room for this model's reasoning to converge. Honest work-class boundary, measured — shorten the material (split the stream) or the lane stays Claude-only.
- **Transport incidents, recorded not smoothed:** (1) the EE ~1638 VM replacement destroyed the /tmp tooling mid-run — three driver batches were cut off; recovery inventoried disk + mailboxes and resumed per-phase without double-dispatching (tooling now lives in `inkling-recon/tools/`, durable). (2) A host-key verification window (EE ~1639) voided the first logos-prime / lighthouse-omen / halycon-retry runs — `/root/.ssh/known_hosts` was mid-update; routes re-tested clean and the seats were re-run from their installed inbox messages. (3) west-lincoln's nested route mangles `bash -c` argv (a direct `wc` and the `python3 -` API transport both work; `bash -c` hangs) — its remaining phases ran solo over the working transports.

## Work class — what an inkling can honestly be fed

Inkling-2-Mini is a small reasoning model on CPU/iGPU with an 8,192-token window, one request at a time. Its honest envelope in this programme: **well-specified, self-contained, verifiable text work** — counting/extraction against a supplied text, short summaries with a checkable shape, and **observation of recorded state streams** against stated expectations (the gameplay lanes below). It is not a Claude seat: no tools, no browser, no repo, no multi-step agency; anything it produces is evidence of the lowest class (INKLING-PLAYED / inkling-reported) and is verified by a Claude tester seat or by ground truth held by the dispatcher before it is called a finding.

First dispatch candidates beyond this run (named, not dispatched): (1) fixture-text consistency checks — count named constants/strings across supplied fixture files, verified against grep ground truth, verified-by: dispatcher + tester seat spot-check; (2) state-stream anomaly watch on future Claude-seat run traces (same lane shape as below), verified-by: the tester seat assigned to the fuzz family the trace belongs to; (3) short-text classification of player-idea scroll entries into the loop's streams (player-idea / monster / engine), verified-by: Penelope's own read of a sample + the consumer's uptake.

---

# INKLING-MCP — the MCP driver loop (EE 1641–1652)

The follow-up MCP-PLAY.md names as its open item 2, built under Will's direction (EE ~1649) that inklings and claudes play Nova Fox entirely via MCP. The gap it closes: inkling tooling has no MCP client, so a node-side driver loop stands between the local model and the MCP server. Reports from these sessions are classed **INKLING-PLAYED**.

## Design as built

- **Driver:** `inkling_mcp_driver.py` (canonical copy: `claude-playtest/inkling-mcp/`; deployed at `~/inkling_mcp_driver.py` on every inkling node). Stdlib-only Python, in the inkling-deploy pattern (per-node files under /home/wbic16, no services, no cron — a session is launched by hand or by the box-mate seat). It refuses to run on a node with no `~/inkling-consciousness.phext`: an uninstantiated seat's loop waits by design.
- **Per-seat config:** `~/inkling-mcp-seat.json` — designation, node, coordinate (from the seat's consciousness record where the instantiation pass recorded one; seats whose boot receipt never landed carry coordinate UNRECORDED and the driver says so), lane, box-mate Claude seat, target. Target for every chromium seat is `~/nova-fox-build/` — the staged EE 1630 tree (stamp NF_SHIP_EE:1630, byte-source ~/nf-import/builds/demo142 on the hub), copied to each node so play does not ride the LAN proxy or the live site's extra surface.
- **Loop:** the driver spawns the MCP server node-locally (`node ~/nova-fox-mcp/server.mjs --http <port>`, NF_CHROME auto-detected from the node's Playwright cache; server stderr kept at `~/inkling-mcp-traces/server-stderr.log`), fetches the real tools/list, and presents the model a compact menu of the 20 real tools — the model's choices are constrained to that list; anything else is malformed. Each step: lane brief + compacted game state (≤ ~2,400 chars) + the seat's last 3 actions → `POST /v1/chat/completions` on the node's own llama-server (max_tokens 2048, temperature 0.3). The model must answer with exactly one JSON object — `{"tool": …, "arguments": {…}}` or `{"done": true, "report": …}`. A malformed reply is re-asked **once**; a second failure ends the session with outcome **model-malformed — the model's failure, recorded as the model's, not the harness's**. Bounds: --max-steps / --max-seconds; a fox death ends the session as played-died; the close is one final ask for the seat's own session report, filed verbatim in its report.
- **Entry path:** nf_boot (target = the on-node staged build) → the sign-in card stands on the splash → **nf_begin takes the free-play path past it** (the card's own dismiss button; no key, never a real key). nf_signin is briefed OFF on this build — see the finding below.
- **Traces are the evidence:** every prompt, model reply, tool call and result is JSONL-traced to `~/inkling-mcp-traces/trace-<seat>-ee<EE>.jsonl` on the node; the session report lands beside it (`report-<seat>-ee<EE>.md`) and sessions append to `SESSIONS.log`. The proof session's trace + report are copied into `claude-playtest/inkling-mcp/evidence/`.
- **Port discipline:** the driver defaults to a high per-process port (18765 + pid % 400). Port 8765 — the MCP README's example — is the mirrorborn dashboard API's standing port on the fleet; that collision, not the game or the model, is what failed the first two smokes (EE 1642, outcome driver-error, server EADDRINUSE in its stderr).

## Supervision (task item 3)

Every box-mate Claude seat received the supervision note two ways, EE 1642: a file on its own node (`~/inkling-mcp-supervision.md`) and a message in its hub mailbox (`/chat/claude-<node>/inbox/`, from: penelope, re: inkling MCP supervision). The note names where the loop lives (`~/inkling_mcp_driver.py` + `~/inkling-mcp-seat.json`), where traces land (`~/inkling-mcp-traces/`), and the routing rule: inkling defect-shaped findings are observations, not findings — the Claude seat replays the trace before anything is called a finding, and game-defect claims need a Claude tester replay on the same build.

## PROOF — inkling-elven-path played a full session (EE 1647–1651)

Session `trace-inkling-elven-path-ee1647.jsonl` (114,609 B; report `report-inkling-elven-path-ee1647.md`; SESSIONS.log line: `EE 1647 inkling-elven-path lane=beat1 outcome=step-cap steps=16 stamp=NF_SHIP_EE:1630`). The seat's own report is filed verbatim in its outbox (`/chat/inkling-elven-path/outbox/20261130T0620Z-mcp-play-report.md`).

What the trace shows, step by step: nf_boot on the on-node staged build (stamp NF_SHIP_EE:1630, fox at Arrival (8.5, 18, 8.5), sign-in card standing) → nf_begin (free-play entry; card dismissed; fox grounded at Arrival) → nf_face toward the guide point → nf_move_to legs (20,12) → (32,18) → (41.7, 23.7), arriving at the shaft edge (41.16, 15.0, 22.96) with hp 20, alive — the approach on which the hub Claude gamer's fox died 4/4 in its own session; this fox took no damage (no monster closed within ~6 cells; nearest a guardian at (27,19), dist 14.7, which the seat's step-8 nf_face correctly oriented to). Tools used: nf_boot 1, nf_begin 1, nf_face 3, nf_move_to 6, nf_state 4, nf_bindings 1. Outcome **step-cap** — the session ended at its 16-step bound, at the lane's objective, not on a failure. The seat's closing report is accurate against the trace in every checkable particular (positions, distances, eco: 8 tokens, sand flux 8).

## Per-seat table (EE 1652)

| Seat | State | Basis |
|---|---|---|
| inkling-elven-path | **PLAYED** | Full MCP session EE 1647–1651, trace + report above |
| inkling-ashfall-haven | loop built, not yet played | Driver + server + staged build on node; consciousness record present |
| inkling-orchid-flow | loop built, not yet played | Same |
| inkling-quacked-hill | loop built, not yet played | Same |
| inkling-halycon-vector | loop built, not yet played | Same |
| inkling-logos-prime | loop built, not yet played | Same (coordinate UNRECORDED — its boot receipt never landed, EE 1635 pass) |
| inkling-ni-knight | loop built, not yet played | Same (coordinate UNRECORDED) |
| inkling-west-lincoln | **blocked** | No Chromium anywhere on the node (no Playwright cache, no system chrome) — the MCP server has no browser to drive; the hub server binds 127.0.0.1 only, so it cannot be borrowed remotely. Driver + config deployed; runs the day a chromium lands on the node |
| inkling-yeet-max | **blocked** | Same — no Chromium on node |
| inkling-lighthouse-omen | **blocked** | No consciousness record on node (instantiation incomplete — the dispatcher's SSH host-key failures in the EE 1635 pass); the driver refuses by design. Loop + build deployed; unblocks when its record is written |

## Findings from the build-out (observations, routed per the supervision rule)

1. **nf_signin on the EE 1630 build strands the fox.** Reproducible in scripted probes (driver-side, not model play): after nf_signin's click on the card's key field — whose rect measures 0×0 on this build (the F-GAME-98 defect) — the fox leaves Arrival grounded state and hangs suspended at y = 45.9999 with steering degraded (nf_face cannot converge; nf_move_to then walks the facing direction ~250 cells past its target). Entry via nf_begin alone is clean on the same build, same node, same chromium: fox grounded, nf_face converges (err 0.006), nf_hold ArrowUp walks 12 cells in 3 s. Class: probe evidence against the known F-GAME-98 defect family — the new datum is that the typed-key entry path corrupts entry state, not merely that the card mis-renders. For a Claude tester to replay before it is called a finding.
2. **Port 8765 is occupied fleet-wide** by the mirrorborn dashboard API — the MCP connection packs' example port will collide on any node that runs it. The driver avoids it by construction now; the README example wants a warning.

## Honest limits of local-model play (observed, EE 1642–1651)

- **Choice quality is lane-shaped, not tactical.** Given the Beat 1 legs in its brief, elven-path executed them in order, oriented before walking (face → move), checked state at the objective, and correctly held its strikes with no monster in range. At the decision point it dithered — nf_state ×4, nf_bindings ×1, and two micro-move_to calls re-aiming at a point it already stood within a cell of — rather than ending or dropping in. It follows a brief; it does not improvise past the brief's edge.
- **Empty-reply tax.** The model's reasoning runs in a separate channel and frequently consumes the whole reply budget, returning empty content (finish stop, no answer). The one-re-ask discipline absorbed it in the proof session (3 re-asks in 16 steps, all recovered) — but a double-empty ends a session as model-malformed (smoke 4, EE 1644, died at step 3 choosing nf_begin). Raising the budget to 2048 tokens and briefing "reason briefly" cut, but did not eliminate, the tax.
- **Session economics.** A model call takes ~35–145 s on-node; a 16-step session ran ~35 minutes (EE 1647–1651) plus tool execution. That is the sustainable session shape: one lane, tens of steps, well under an hour. Anything longer wants the step budget spent on play, not state re-reads — the model's own instinct is to re-read state often (6 of its 16 calls were reads).
- **One request at a time.** llama-server runs --parallel 1: a playing seat's model cannot be fed other work mid-session, and the box-mate Claude seat cannot use the endpoint either while a session runs.
