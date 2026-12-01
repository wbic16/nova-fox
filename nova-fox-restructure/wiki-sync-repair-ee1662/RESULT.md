# Consumer follow-up repairs for the EE 1659 ship — RESULT (EE 1662–1663)

All three repairs complete. DEV-LOOP-LOG.md carries the appended
correction entry (EE 1662–1663) with the same facts; the original
EE 1657–1659 entry stands unrewritten.

## 1. Wiki sync — run for EE 1659, verified live; miss root-caused; pointer repaired

- Content flip first (the EE 1659 ship carried atmosphere + grains +
  historic variants, which the wiki had flagged "on its way"):
  wbic16/wikibox@exo commit `0b3d89a` (pushed) edits
  `nova-fox/build-wiki.py` — What's New gains the EE 1659 shipped
  bullet (per-realm suns, Delta water, winds of change, sand grains)
  and loses the weather + grains "On its way" bullets; The Realms'
  weather line flips to shipped wording. Per-action audio stays
  "On its way" (audio did not ship at EE 1659). Historic variants
  were already in What's New's shipped list — no change needed.
- Sync (hub-side, the mechanism's own path):
  `WIKI-SYNC: synced (EE 1659) — 2 scrolls changed, 0 added`
- Live verification (from aletheia-core): /api/wiki/status → 25
  scrolls, dirty:false · /wiki/whats-new 200, "world breathes now"
  ×1, "Sand with grains" ×0, "Weather with a memory" ×0, "Every hop
  and landing" ×1 · /wiki/the-realms 200, "weather has a memory of
  place" ×1, "On its way: weather" ×0.
- Root cause of the miss: (i) the cron job body paraphrases the
  consumer sequence and named NO per-ship leg — Gumroad survived on
  precedent, the wiki leg (inscribed EE 1656–1657, the same day) had
  none; (ii) the window's recon hunted the filesystem for a mechanism
  (hub ~/nova-fox-wiki-build-ee1616, awsbox SSO scripts) and trusted
  a stale "not yet landed" record, never checking the path
  DEV-LOOP.md names — ~/wikibox-repo/nova-fox/wiki-sync.py stood on
  the hub at HEAD 20ba502 throughout the window (verified this pass:
  present, clean tree); (iii) DEV-LOOP.md's "Per-ship legs" section
  sat outside the ship-sequence flow (stage 7 + consumer bullets
  never mentioned the legs). The cron copy of DEV-LOOP.md is the
  same file — no divergence there.
- Pointer repairs: DEV-LOOP.md stage 7 + the consumer bullet now
  name both legs as part of the ship; the "Per-ship legs" header
  states the legs are steps of the ship, names this miss, and
  forbids filesystem recon for the mechanism. The cron job
  `nova-fox-daily-dev-loop` body (via cron.update; schedule
  unchanged, 7m interval, verified on read-back) now ends its
  CONSUMER paragraph with the per-ship legs instruction — both
  legs, the exact wiki-sync path/command, the never-skip law.

## 2. install.sh variants gap — extended, dry-inspected, NOT run

- awsbox ~/fox-phext-launch/install.sh: sha256 6ea8dbd9… (the fixed
  script of record, re-verified before patching) → dffa932a…;
  backup install.sh.bak-ee1663 on awsbox; bash -n clean.
- The extension (patch-install.py in this dir; anchored, counted
  replacements): header comment names variants/ · step 1 gains a
  guarded variants/ copy (cp -a merge — preserves other webroot
  content; absent variants/ = byte-identical old behaviour;
  re-run = no-op) placed before the recursive chown · variants
  tree gets the assets perms discipline (dirs 775, files 664) ·
  a report line beside the assets line · a guarded smoke check
  that dies unless the first installed variant release answers
  200, in the F-GAME-73 pattern.
- Dry inspection against the staged slot (read-only): site/
  holds index.html, nova-fox-full.html, assets/, variants/ with
  all 10 pins (1405, 1458, 1562, 1578, 1581, 1598, 1603, 1616,
  1621, 1630) — every path the extended script references exists;
  the new blocks read back at lines 66–91 and 149–155 of the
  on-box script. install.sh was NOT executed — Will's step,
  unchanged, now carries variants/ with the build.

## 3. Gumroad leg — owed state recorded, nothing attempted

Recorded in the log's correction entry, in one place: the product
download still references the EE 1648 artifact; EE 1654 and EE 1659
updates are both owed (EE 1659 artifact sha256 060ae645…f1d1,
staged at consumer-ee1657-window/nova-fox.html); blocker is the
gumroad-mcp connector not connected in the cron environment. No
upload attempted from the unconnected environment. Clearing path:
reconnect the connector, run the EE 1623 sequence once against the
EE 1659 artifact (supersedes the EE 1654 update).
