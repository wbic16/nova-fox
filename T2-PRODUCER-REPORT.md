# CLOSE-OUT T-2 — Producer Report (EE 1127, 2026-11-27)

**Item:** T-2, FAST-PRODUCER item 1 of CLOSEOUT-42.md — port the
`tunnelServes` both-ends fix into the build-42 lineage as a merge
request. Producer under the producer/consumer model: the deliverable
is the MR; nothing staged, stamped, or shipped.

**Outcome: MERGE-READY.** Tree builds/demo56 on exo — fix commit
881a93f, rider commit 651ba63 (HEAD at landing, ls-remote verified
651ba637740b6022b9a4f8b09f80efcba4471fa7). MR appended to
DEV-LOOP-LOG.md, stack position after P-6, flagged TIME-CRITICAL.

## The fix, as ported

Source of truth: DEV-LOOP-LOG.md EE 1113 (defect proven) + EE 1118
(fix built on the loop lineage, uncommitted in the hub ~/nf-repo
worktree, builds/demo43). The uncommitted diff was extracted from
that worktree untouched (the loop's files were not modified) and
applied to a fresh nf-env area (`t2tunnel`, CDP 9431) seeded from
exo head 31629b8 (demo54):

- world.js +11/−0: exported `tunnelServesLink(tunnel, a, b)` =
  `tunnelServes` at end a AND at end b, with the comment naming the
  slope/Arrival coincidence and the along≈−21 self-unmaking. The
  single-end `tunnelServes` primitive is unchanged.
- game3.js +4/−8: both serving call sites — `reconcileTunnels` and
  `ensureTunnelsForLink` — now use `tunnelServesLink(t, link.a,
  link.b)`; the either-end `||` is gone from both sites; the
  serve-or-craft header comment updated to say BOTH ends.
- test3.mjs +38/−1: `tunnelServesLink` added to the world.js
  import; the 6 EE 1119 pins verbatim (both-ends served;
  one-end-only not served, either end far; the Arrival tunnel
  single-end-matches the slope link's Ashfall end (8.5, 11.9) vs
  mouth (8, 11); the Arrival tunnel is NOT served to the slope
  link; the coincidence resolves via `find` to the slope link's
  own tunnel; the source-wiring pin — exactly 2
  `tunnelServesLink(t, link.a, link.b)` call sites, no either-end
  serving expression remains). The pins' fixtures (t1 from endA
  nova mx20/mz8, endB ashfall mx30/mz40) are identical in this
  lineage, so the pins ported byte-for-byte.
- Built artifacts spliced with the same spans, each replacement
  count-asserted exactly once: _built_module3.mjs (insertion in
  the module's de-exported form), index.html (whole-module swap;
  containment of the module in the page verified before and
  after), lite.html (spans applied in the builder's stripped
  form, derived with build3.py's own `strip_full_line_comments`
  extracted and run on the fragments — the Lite splice is what
  the builder's strip produces, including the ensure header
  comment's extra blank line where the comment grew 6→7 lines).

### Deviations from the loop-lineage diff (all recorded, all minor)

1. **Comment wrap (game3.js ensure header):** the demo43 diff
   merges "…never either end alone). Otherwise this fox crafts
   one — retiring his own" onto one long line. This port keeps
   demo54's existing line wrap, breaking after "alone)." Code
   identical; comment text identical up to the wrap.
2. **Lite artifact:** the loop lineage has no lite.html; this
   lineage does, and fox.phext.io serves Lite by default, so the
   fix was spliced into lite.html as described above. Lite
   1,762,351 B after the fix (cap 1.9 MB).
3. Line positions differ (this lineage's game3.js carries the
   P-3/P-4 additions): reconcile site at game3.js:1695,
   ensure site at :2037 in demo54 numbering. Anchors were
   content-based, not line-based.

## Rider (separate commit 651ba63)

Deleted the stale comment in game3.js `flipGravityHere` that
called the gravity refusal toast "a placeholder line in the game's
comms style, flagged for Will's wording" (the comment now ends at
"A refused shift does not happen."). Per S3-PRODUCER-REPORT.md
Item 2, the toast string itself — "This realm's gravity has
already been shifted today — one shift per realm per day." — is
verified finished copy; it is untouched. Comment-only, spliced
through module + Full + Lite (in Lite, one two-space stripped
line removed inside the function; the inter-function blank line
verified against pristine demo54 bytes after a first pass removed
the wrong blank — corrected and re-verified byte-for-byte).
"g placeholder line" no longer appears in game3.js, index.html,
or lite.html. Unit re-run after the rider: 641/0.

## Gates

- **Unit: 641 passed / 0 failed** (nf-unit.sh, area t2tunnel) —
  the stack baseline 635 plus the 6 EE 1119 pins. Re-run after
  the rider: 641/0.
- **Portal/crossing legs in-sequence (focused probe):** the
  EE 1119 truncated harness (hub ~/probe-1119/cdp_probe.mjs,
  the EE 1107/1113-fixed steering) run against this tree's
  index.html, fresh port 9531, hub Playwright Chromium:
  **91 passed / 0 failed**, including "portal regression: an
  uphill walk-through crosses (defect 2)" and "portal
  regression: the slope door takes the fox home again" — the
  same evidence shape as EE 1118's validation of the original
  fix.
- **Full e2e (Jenkins only):** job nova-fox-e2e-t2tunnel #1
  (created via REST as builders, cookie-session crumb; no disk
  job install, no restart): **79 passed / 8 failed**, and the 8
  failure names are exactly the lineage baseline set, name for
  name, taken from nova-fox-e2e-p6solver's last build on the
  unmodified stack (keys-cross-home, standing-door span,
  door-still-stands same-link, near-monster crossed, same-door
  home, one-link-two-crossings, veer defect 1, harness
  page-exception abort). **No new failure names.** (This
  lineage's in-tree harness carries the known unfixed steering
  defects classified at EE 1113/1122, which is why the baseline
  names persist here while the fixed-harness probe above runs
  the same legs clean.)
- **Lite:** 1,762,348 B final (after rider), under the 1.9 MB
  hard cap.
- **Stamps:** NF_SHIP_EE:1081 exactly once in index.html and
  lite.html — inherited only; no restamp.

## Findings the consumer window needs (also in the MR)

1. **demo55 does NOT contain the fix.** The consumer's build-42
   composition (762ca44) was grep-verified at EE 1127: its
   world.js and game3.js contain zero `tunnelServesLink`. As
   composed, build 42 ships the single-end defect. T-2 (or the
   Item #5 delta) must be composed in before stamping.
2. **Item #5's port (66d0170, builds/demo43, landed by the loop
   while T-2 was in production) carries the identical game fix**
   — byte-identical spans — plus the harness fixes, rebased onto
   demo55, with its own 261/0 Jenkins evidence. The consumer
   takes the game fix exactly once. Differences: demo43 has no
   lite.html (T-2 is the Lite-carrying port), and the one
   comment-wrap line noted above.

## Landing

Fresh hub worktree /home/wbic16/nf-t2-land at origin/exo
(66d0170; the loop worktree ~/nf-repo and its uncommitted files
were never touched). Two path-scoped commits (fix, then rider),
fetch-first push 66d0170..651ba63, never force; ls-remote
verified exo = 651ba637740b6022b9a4f8b09f80efcba4471fa7; landed
tree diff -r identical to the gated area tree. Producer area
~/nf-env/areas/t2tunnel stands for any consumer re-run
(Jenkins job nova-fox-e2e-t2tunnel points at it).
