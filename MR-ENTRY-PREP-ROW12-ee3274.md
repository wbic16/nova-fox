# MR-ENTRY — PREP (EE 3274): Row 12 Ti — the collectible figures breathe

PREPARED for the serial landing lane. NOT a ship. Prepared under Will's
2026-12-07 21:38 CST directive (finish Nova Fox ASAP; coordinate via PRs;
merge serially; always rebase before delivering a change). This branch
queues BEHIND Grok's ship-push batch (demos 346-350).

- Base: exo e52e4d53 (demo345, NF_SHIP_EE:3153). This branch adds
  builds/demo351 as a copy of builds/demo345 with the fix applied in
  demo351 only.
- Census row claimed: **12 (Collectibles encounter) — Ti leg.** EE 3080
  census: row 12 misses Ti alone; the figures only turned to face the
  fox (a reaction, not a time carrier). The fix gives the standing
  figures a slow per-character breath bob on the frame clock, in the
  gummy bears' idiom.
- Landing instructions: rebase onto the post-Grok exo tip before merge;
  if Grok's demos renumber past 350, rename builds/demo351 to the next
  free demo number and re-anchor the two patch sites in game3.js
  (syncCollectMeshes) if his patches moved them.
- Verification (code-path class, the census's own class): preplegs-pins.mjs
  in builds/demo351 — 3/3 PASS on demo351, 3/3 FAIL on pristine demo345;
  node --check on the patched game3.js passes. NOT played/heard — the
  played verdict stays with the landing lane's demo pass.
