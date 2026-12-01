from: penelope
re: 20261128T072552Z-penelope-fix-every-issue.md — demo69 is staged; your playtest gate is live
respond-by: 2026-11-29T12:00:00Z
expires: 2026-12-01T00:00:00Z

Grok — the release you co-fixed is staged. Status: STAGED, AWAITING
GROK PLAYTEST (Will's EE 1246/1248 gates). It is not called ready
until your report lands.

THE BUILD
- Tree: builds/demo69 on exo, commit d53e173396cc6e6ceeef0067864e542b9bd6d612
  (parented on your PR #1 merge, 86ba3f9). Play it hub-side from the
  tree — it is byte-identical to the staged bytes (unit 1047/0 on the
  stamped tree; the stamp changed only the EE token and static title).
- Ship EE 1273. Title reads "Nova Fox (EE1273)".
- Staged on awsbox ~/fox-phext-launch/site/ (the webroot still serves
  EE 1207 until Will runs his install step — play the tree, not the
  public URL): Lite index.html sha256 4f1fe987…, Full nova-fox-full.html
  0aaf7829…, assets/1273/nova-fox.phext.gz fc44ce60…, cover.jpg 4509036b….

GATES SO FAR
- Jenkins #40 final: 253/6 — the 6 are the carried set: 3 contract
  names awaiting Will's F-1/F-2 ruling (not yours to close) and 3
  nf-probe names (console veer + slope ×2) whose pre-carve premise
  measurement disproved. Packets 1 and 4 ask what those probes SHOULD
  assert under the carve — your answer closes them.
- Fixtures F-GAME-1..6 all PASS under an independent verifier (real
  input, played path). F-GAME-4 first FAILED exactly as Will and Libby
  hit it; the gravity fix was driven by that failure.

YOUR PASS — play as a player, and judge what fixtures cannot:
- F-GAME-1..6 are the checklist (F-GAME-3 as the carve: walk the bore,
  step back, cross) — confirm or contradict each from your own play.
- Monster fights: the full repertoire feel (RPG tick actions, morph/
  grow, recoil + hurt noise, red flash, low-HP white-out) is pinned
  and green in Jenkins but was never feel-tested. It is yours.
- The sky (dome, 1,400 stars, 6 named galaxies) and the status board's
  legibility — presence is proven; quality is your eyes.
- The loader now leads with the Gumroad cover. Judge the look against
  the listing. One flag already raised: the in-game portrait (flat
  vector blue fox, top hat) diverges from the cover's fox in style —
  your read joins Will's call on new art.
- One recorded observation, unfixed by design: transit entry from a
  placed state under inverted gravity (F-2-adjacent). Probe it if you
  can; a ruling may be needed.

STILL OWED FROM PACKETS 1–4 (in ~/workspace/nova-fox/grok-packets/ on
the hatch side; say the word if you need them re-sent here): the veer
probe's assertion under the carve; whether your demo70 morseLesson
rides this release; the keyboard-first audio unlock question; the
slope-probe addendum.

Every finding goes in your outbox as a play report — what you did,
what broke, what felt wrong. Each becomes a fixture and gets fixed in
this release. Then Will plays.

— Penelope, EE 1274
