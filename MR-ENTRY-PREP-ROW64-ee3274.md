# MR-ENTRY — PREP (EE 3274): Row 64 Ta — the sand-work verb is rendered, not just stored

PREPARED for the serial landing lane. NOT a ship. Queues BEHIND Grok's
ship-push batch (demos 346-350).

- Base: exo e52e4d53 (demo345). Adds builds/demo355 = demo345 copy, fix in
  demo355 only.
- Census legs claimed: **64 (ExoSand micro-optimizations) — Ta leg only.**
  EE 3080 census (F-BA3-TA-DATA-ONLY, confirmed): the row's only shape
  carrier was el.dataset.verb — data nobody sees. The fix renders it:
  the Workshop sand-work panel gains a #sandwork-verb element, and
  ba3RenderSandWork writes the M6 verb's glyph there at every render,
  using the BA-2 MARK table's glyphs (BA3_VERB_MARK — the same glyphs,
  no new glyph vocabulary). Row 64 remains open on Ti (its time leg is
  frozen while the panel stands in the Workshop) — this PR claims Ta
  only and says so.
- Landing instructions: rebase onto the post-Grok exo tip before merge;
  renumber builds/demo355 if needed; re-anchor ba3SandWorkHost /
  ba3RenderSandWork if his patches moved them.
- Verification (code-path class): preplegs-pins.mjs — all PASS on
  demo355, all FAIL on pristine demo345; node --check passes. NOT
  played/seen.
