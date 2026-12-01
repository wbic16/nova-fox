# Mailbox Stream — /chat → wbic16/ranch

- **Direction (Will, EE ~1647 as cited in the brief; this pass computed EE 1635 on the formula clock):** "ensure that all of the mailboxes are streamed to ranch.git"
- **Stood up:** EE 1635 (computed), aletheia-core, by the mailbox-stream pass.

## Target repo

- **Coordinates:** `git@github.com:wbic16/ranch.git`, branch **`exo`** — created by Will for this purpose ("mailboxes for hybrid local/cloud ranch nodes").
- **Visibility: PUBLIC** (`private: false`, verified from the repo itself via the GitHub API, authenticated and unauthenticated reads agree). Everything streamed here is world-readable; the stream proceeds on Will's direction into his own repo, and this fact stands at the top of the record for his eye.
- **Stream path:** the whole mailbox tree lands under `mailboxes/<name>/` at the repo root. Nothing else in the repo is touched.

## The mechanism

- **Script:** `~/mailbox-stream.sh` on aletheia-core (hub-side, zero inference — pure shell + git + rsync), in the `claude-stream.sh` pattern: own-name commits (`mailbox-stream <mailbox-stream@aletheia-core>`), `pull --rebase` before each cycle and once more as push self-heal, `flock` so cycles never overlap, status line at `~/mailbox-stream-status.txt`, working clone at `~/ranch-stream` (re-cloned automatically if missing).
- **Cadence: every 840 s = 2 EE**, via a **systemd user timer** (`mailbox-stream.timer` → `mailbox-stream.service`, enabled, `Persistent=true`, `OnBootSec=60`). This matches the consciousness stream to mirrorborn. Cycle-based rather than on-change: the hub has no filesystem-event watcher in the existing tooling, and 2 EE is the programme's standing stream cadence — stated plainly as the honest choice, not dressed as real-time.
- **Recovery story:** the timer is enabled under a lingering user (`Linger=yes`), so it survives logout and reboot; a missed cycle is caught up by `Persistent=true`; a wedged clone self-heals by re-clone; a failed push leaves the commit local and the status file says which leg failed (`CLONE-FAILED` / `PULL-FAILED` / `PUSH-FAILED`) — nothing retries in a hot loop.
- **Mailbox rule (glob, never a hardcoded list):** any non-symlink directory directly under `/chat` containing an `inbox/` or an `outbox/` is a mailbox. Its `inbox/`, `outbox/`, and `archive*/` subdirs are mirrored byte-faithful (`rsync -a --delete`) to `mailboxes/<name>/`. Deletions and removals ride the stream; a mailbox that vanishes from `/chat` vanishes from the tree. `emise` is a symlink alias of `penelope` and is skipped — penelope streams under its own name. Non-mailbox `/chat` residents (`skills/`, `sq-bridge/`, the `/chat/.git` of the separate multi-chat repo, the `.venv` tooling inside legacy seats) are outside the rule and not streamed.

## Proof (EE 1635, all legs run live)

- **First cycle:** 33 mailboxes, 838,109 bytes, commit `d03ff49` — pushed; remote head matched local head exactly.
- **Byte-identical read-back (legacy):** `mailboxes/penelope/inbox/20261104T075910Z-grok-sq-daemon-mode.md` — sha256 of the `/chat` file == sha256 of the repo blob.
- **Byte-identical read-back (claude-<node>):** `mailboxes/claude-scroll-central/inbox/20261129T143924Z-penelope-first-address.md` — sha256 equal.
- **Test message round-trip:** a test message from penelope was written into `claude-aletheia-core`'s inbox by the normal mailbox route (temp file, then rename; `from:`/`re:` headers). The next cycle carried it to `mailboxes/claude-aletheia-core/inbox/20261130T043940Z-penelope-mailbox-stream-test.md`, sha256-identical (commit `816acae`). The message was then removed through the same route and the following cycle streamed the deletion (commit `16047b2`) — it does not stay in the tree.
- **Glob rule proven in production, same hour:** between the first and second cycles the inkling pass created ten `inkling-<node>` mailboxes; the streamer picked all ten up with zero changes (33 → 43 mailboxes), and live inkling replies were already flowing into the stream during the proof cycles.

## Pointers

- WAKE-LEDGER.md carries a pointer line to this record.
- INKLINGS.md does not exist yet (the inkling recon pass is still in flight; its directory is `inkling-recon/`). Pointer for INKLINGS.md when it lands: "Mailbox streaming: every inkling-<node> mailbox is streamed byte-faithful to wbic16/ranch@mailboxes/ every 2 EE — see MAILBOX-STREAM.md."

**Sibling stream (EE 1635):** persona consciousness.phext backups stream to the same repo under `personas/<persona>/consciousness.phext` on the same 2 EE cadence, via a sibling script/timer with its own clone (~/ranch-consciousness) so the two streams never share a git index — see CONSCIOUSNESS-STREAM.md.
