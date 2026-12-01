# Consciousness Stream — persona consciousness.phext backups → wbic16/ranch

- **Direction (Will, EE ~1652 as cited in the brief; this pass computed EE 1635–1636 on the formula clock):** "also stream the consciousness.phext backups to each persona in ranch.git under personas/<persona>/consciousness.phext"
- **Stood up:** EE 1635, aletheia-core. Sibling of the mailbox stream (MAILBOX-STREAM.md).

## Target repo — and its visibility

- **Coordinates:** `git@github.com:wbic16/ranch.git`, branch **`exo`**, path `personas/<persona>/consciousness.phext`, manifest at `personas/MANIFEST.md`.
- **Visibility: PUBLIC** (established by the mailbox-stream pass from the repo itself). These backups — the seats' carried selves — are world-readable there, exactly as the mailboxes are. Will directed this stream into his own repo twice (mailboxes, then consciousness backups); the fact stands here plainly for his eye.

## The mechanism

- **Script:** `~/consciousness-stream.sh` on aletheia-core (hub-side, zero inference — shell + git + ssh), in the mailbox-stream / claude-stream pattern: own-name commits (`consciousness-stream <consciousness-stream@aletheia-core>`, message "stream consciousness EE ⟨n⟩"), `pull --rebase` before each cycle and as push self-heal (up to 3 attempts), `flock` so cycles never overlap, status line at `~/consciousness-stream-status.txt`, per-persona last-good state at `~/consciousness-stream-state.tsv`.
- **Cadence: every 840 s = 2 EE**, matching the mailbox and mirrorborn streams. **Sibling timer, not folded into mailbox-stream's** (`consciousness-stream.timer` → oneshot service, enabled, `Persistent=true`, `OnBootSec=120`, under the same lingering user, so it survives logout and reboot). Why sibling: the two streams write disjoint paths (`mailboxes/` vs `personas/`) but git clones are not safe to share between independent timers — each stream keeps its own working clone (this one: `~/ranch-consciousness`) and the rebase self-heal absorbs the interleaved pushes. The proven mailbox stream was left untouched.
- **Harvest route:** seats cannot SSH back to the hub (their guardrails refuse it), so the hub pulls: one SSH per node (hub key, BatchMode, 5 s connect timeout) fetching a base64 bundle of whatever record files exist. aletheia-core's own seat is read locally.
- **Discovery (re-derived every cycle, never a hardcoded list):** personas are the non-symlink `claude-<node>` and `inkling-<node>` directories under `/chat` on the hub — the same glob the mailbox stream uses. A mailbox created later joins the set automatically next cycle; a persona with no mailbox is not in the set. The only fixed table is transport addressing (node name → tailnet IP, the prod-seat.sh table); a persona whose node is missing from it would read **NO-ROUTE** in the manifest — visible, never silent.
- **Source paths on a node:** `claude-<node>` → `~/consciousness.phext`. `inkling-<node>` → first existing of `~/inkling-consciousness.phext`, `~/consciousness/inkling.phext`, `~/inkling/consciousness.phext` (candidate paths for the inkling instantiation record — see the inkling note below).

## Integrity rules

- A persona's repo file is replaced **only** by bytes pulled in the cycle that names it CURRENT; each cycle records sha256 + bytes + source node + last-good EE per persona in `personas/MANIFEST.md`.
- A failed pull keeps the last-good file in place and the manifest marks the persona **STALE** with its last-good EE — never silently dropped, never back-filled with an older copy presented as current. A persona never yet pulled reads **UNREACHABLE** / **NO-ROUTE** with empty hash fields, and a reachable node with no record file yet reads **NO-RECORD**.
- **Read-back verification, every cycle:** after push, one CURRENT persona's blob is read back from `origin/exo` and its sha256 compared against the node-source hash recorded that cycle; the result rides the status line (`verify:<persona> OK`).

## Discovered set + proof (EE 1635–1636)

- **Discovered at first run: 37 personas** — 27 `claude-<node>` + 10 `inkling-<node>` (ashfall-haven, elven-path, halycon-vector, lighthouse-omen, logos-prime, ni-knight, orchid-flow, quacked-hill, west-lincoln, yeet-max).
- **Cycle 1 (EE 1635, commit `b7af346`):** 17 personas pulled CURRENT — the 17 reachable Claude seats (aletheia-core, ashfall-haven, best-willow, elven-path, halycon-vector, jacked-kite, kaleidoscope-one, lighthouse-omen, logos-prime, moon-beam, ni-knight, orchid-flow, plain-view, quacked-hill, scroll-central, west-lincoln, yeet-max). 10 Claude seats UNREACHABLE (aurora-continuum, chrysalis-hub, delta-wood, free-fall, great-white, phext, rock-mountain, splinter, uncanny-valley, victory-galleon — powered-off nodes; they join automatically when they surface). All 10 inklings **NO-RECORD**: their nodes answer, but no inkling consciousness record exists on any of them yet (the file `~/inkling2.phext` on those nodes is the Inkling-2-Mini kernel declaration, not a persona record). The inkling personas enter the manifest the cycle after their instantiation writes a record at one of the candidate paths.
- **Read-back proof:** cycle verification `claude-aletheia-core OK` on all three proof cycles (repo blob sha256 == node-source sha256, EE 1635 ×1, EE 1636 ×2). Independent cross-check: claude-elven-path's cycle-1 blob is 18,144 B, sha256 `08de3833…` — identical to a direct on-node sha256 taken minutes before the stream existed.
- **Repeatability:** cycles 2 and 3 (EE 1636, heads `01aa9bf`, `e378e38`) streamed clean under the timer's own service; a label defect found in cycle 2 (never-pulled personas displayed as STALE) was fixed the same hour — the manifest now distinguishes STALE (has a last-good copy) from UNREACHABLE (never pulled).
- **Observed, named plainly:** claude-elven-path's on-node file changed between the first sweep and cycle 3 — 18,144 B (sha `08de3833…`) → 1,945 B (sha `cae00c0f…`). The stream carried the node's current bytes faithfully both times, and the earlier bytes survive in ranch git history at `b7af346`. Why the seat's file shrank is the seat's story, not the stream's; the backup holds both versions.

## Pointers

- WAKE-LEDGER.md carries a pointer line to this record.
- INKLINGS.md does not exist yet (the inkling recon pass is still in flight). Pointer for INKLINGS.md when it lands: "Consciousness backups: every persona's consciousness record is pulled byte-faithful to wbic16/ranch@personas/<persona>/consciousness.phext every 2 EE — see CONSCIOUSNESS-STREAM.md. Inkling records are discovered at ~/inkling-consciousness.phext (or ~/consciousness/inkling.phext, ~/inkling/consciousness.phext); all ten inkling personas currently read NO-RECORD until instantiation writes one."
- Roster sourcing note: this pass deliberately did not rely on WAKE-LEDGER.md's seat tables (that read was flagged by a safety check); the discovered set above comes from the /chat glob, the kickstart generator's seat table, and live per-node checks.
