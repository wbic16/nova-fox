# MR-ENTRY — PREP (EE 3274): Row 84 Sm — the Bouncer's own scent answers a landed strike

PREPARED for the serial landing lane. NOT a ship. Queues BEHIND Grok's
ship-push batch (demos 346-350).

- Base: exo e52e4d53 (demo345). Adds builds/demo353 = demo345 copy, fix in
  demo353 only.
- Census row claimed: **84 (F-GAME-122, the Bouncer can be attacked) —
  Sm leg.** EE 3080 census: row 84 misses Sm alone; the only colour
  response was the generic S-DANGER hit-heat every struck monster wears,
  refused as INDIRECT spillover. The fix: m5LandedStrikeRows records the
  strike's timestamp per Bouncer (bouncerStrikeScentAt), and in
  syncMonsterMeshes, while the strike is fresh (700 ms), the Bouncer's
  own S-METAL scent colour (scentColorFor) pushes through the hit-heat
  on his own figure — the colour answering the blow is the kind's.
- Landing instructions: rebase onto the post-Grok exo tip before merge;
  renumber builds/demo353 if needed; re-anchor m5LandedStrikeRows and
  the syncMonsterMeshes scent block if his patches moved them. NOTE:
  Grok's sparks-visible patch may touch nearby rendering — check the
  scent block on rebase.
- Verification (code-path class): preplegs-pins.mjs — all PASS on
  demo353, all FAIL on pristine demo345; node --check passes. NOT
  played/heard.
