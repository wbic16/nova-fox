# RESULT — BUILD tick, Item #24 harness hardening (EE 1394)

Hub-side only (aletheia-core, ~/nf-repo), via fleet-ssh pattern scripts in this dir:
recon.out / inspect.out / build.out / commit.out + hub-*.sh / run-*.sh.

- Base: exo a2534458aba858d91873594c7a94fb23b1ae6de2 (EE 1390 stamp), demo77 verified clean before copy.
- Tree: builds/demo78 (first free demo78+; cp -a from demo77). demo77 never edited.
- Only file changed vs demo77: builds/demo78/cdp_test3.mjs (diff -rq: exactly one file differs).
  - L949-961: selection eval now captures dwellMonster {kind, id, gx, gy} before the HP wait (was `return !!m`).
  - Damage-source log line after ctxAtHit: "fight #24: damage source: dwell contact with surface #<id> at (gx, gy) ctx: ...".
  - Noise check: single snapshot replaced by waitFor("...contactNoises > " + noisesBefore, 10000, "contact noise");
    noisesAfter sampled once post-wait; check asserts `noiseLanded && noisesAfter > noisesBefore`;
    detail `ctx=... src=surface#<id> noises X -> Y` uses the same local.
  - A2-HARNESS precondition (one real tune note) untouched. No "not a voice" assertion added. No game code touched.
- node --check cdp_test3.mjs: exit 0.
- Unit (hub-side, demo78): 1350 passed, 0 failed, exit 0.
- index.html byte-identical to demo77: sha256 38eebf39618291f09853dd09b8232868293125e567eab525d312224985720b3f; NF_SHIP_EE:1390 exactly once (no restamp).
- E2E: NOT run, NOT triggered — Jenkins belongs to the TEST stage per the EE 1393 test plan.
- Commit: 92682420128ac7fb9410793a499fb5cd679754cf (591 files, all under builds/demo78/); push a253445..9268242 to exo, exit 0, never forced; ls-remote == 9268242...
- Hub dirt: none touched. Tracked dirty was 0 at start (the old demo21 uncommitted edit is no longer present); pre-existing untracked builds/demo28, demo74, demo75, demo76 left as-is.
- Note: harness PORT default (9455) and self-derived URL left unchanged — outside the design's L945-976 leg scope.
