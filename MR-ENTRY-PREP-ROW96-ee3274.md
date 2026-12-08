# MR-ENTRY — PREP (EE 3274): Row 96 Sm — the Scatter is answered in the Small One's own scent

PREPARED for the serial landing lane. NOT a ship. Queues BEHIND Grok's
ship-push batch (demos 346-350).

- Base: exo e52e4d53 (demo345). Adds builds/demo354 = demo345 copy, fix in
  demo354 only.
- Census row claimed: **96 (The Scatter — Small One dodge) — Sm leg.**
  EE 3080 census: row 96 misses Sm alone; nothing is scented at the dodge
  event (the popup's #d8f4ff is a bare literal, and the kind's resting
  halo is his presence, not the dodge's). The fix, at both dodge sites
  (applyStrikeHit + the held-strike path): the popup now wears the Small
  One's own S-GLIMMER hex read from the shipped scent table
  (scentColorFor("smallone")), the dodge timestamp is recorded
  (smalloneDodgeScentAt), and in syncMonsterMeshes his S-GLIMMER halo
  swells on his own figure for 700 ms after a dodge — the scent fires
  at the row's own event.
- Landing instructions: rebase onto the post-Grok exo tip before merge;
  renumber builds/demo354 if needed; re-anchor the two dodge sites and
  the syncMonsterMeshes scent block if his patches moved them.
- Verification (code-path class): preplegs-pins.mjs — all PASS on
  demo354, all FAIL on pristine demo345; node --check passes. NOT
  played/heard.
