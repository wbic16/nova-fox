# F-GAME-90 slice 1 — THE WHISTLER — producer result (EE 1589–1591)

- Branch: `ee1589-whistler` @ `2a6f19172965bbfacf941ce6ec51af8713ab25c2` (pushed, ls-remote verified)
- Tree: builds/demo119 (copy of demo116 lineage; demo117/118 taken by concurrent producer worktrees)
- Delta base: exo head `e80a801fff42f893792ab9974c368d66479e51d4` (demo116)
- Unit: baseline demo116 2025/0 → demo119 **2052 passed, 0 failed** (+27 whistler pins, 1 named re-pin)
- Index: 6,463,461 B, sha256 134961b92c20fecc64e200e7c7fd9649f74e5ed5060b621204b09c4aa0deb401, exactly 1 × NF_SHIP_EE:1581 (inherited, NOT stamped)
- MR: DEV-LOOP-LOG.md, EE 1589–1591 MERGE REQUEST entry (tail of log)
- Fixture: F-GAME-90 annotated slice 1 BUILT-AWAITING-PLAYED-PATH (EE 1591)
- Not done (producer discipline): no merge to exo, no stamp, no staging/awsbox, no Jenkins trigger.
- Scripts + recon in this directory: hub-setup.sh, hub-recon*.sh/out, whistler-edit.py, hub-build.sh, hub-fix.sh, hub-commit.sh.
