# MR-ENTRY — PREP (EE 3274): Row 47 Sm — the giver's handover wears S-GLIMMER

PREPARED for the serial landing lane. NOT a ship. Queues BEHIND Grok's
ship-push batch (demos 346-350).

- Base: exo e52e4d53 (demo345). This branch adds builds/demo352 as a copy
  of builds/demo345 with the fix applied in demo352 only.
- Census row claimed: **47 (Quest Givers S1) — Sm leg.** EE 3080 census:
  row 47 misses Sm alone; M3 has no giver class. The fix adds NO class:
  at all four offer/complete sites (giverTick + qgJoiTick), beside the
  shipped giverVoice and m4Touch(47), a floater wearing
  scentSurfaceClass("collectible") = S-GLIMMER rises with the giver's
  name — the class of the token handed over (M4's own row-47 record
  names it "glimmer for the offered token"), recorded via candLegsSm.
  It mirrors row 12's meeting floater exactly.
- Landing instructions: rebase onto the post-Grok exo tip before merge;
  renumber builds/demo352 if Grok's demos pass 351; re-anchor the four
  giverVoice sites if his patches moved them.
- Verification (code-path class): preplegs-pins.mjs in builds/demo352 —
  all PASS on demo352, all FAIL on pristine demo345; node --check passes.
  NOT played/heard.
