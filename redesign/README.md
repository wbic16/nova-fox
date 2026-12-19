# Nova Fox redesign - build and gate
Copyright (c) Phext, Inc.

`nova-fox.phext` (repo root) is the source of truth. Everything in this
directory derives from it. `dist/nova-fox-merged.js` is a build artifact:
never edit it by hand, never treat it as a source.

## The merge build

Canonical builder: **merge-build.py**. It explodes the phext (the
level-ordered coordinate state machine over the phext break bytes),
strips the `export` keywords from kernel-1.8-queues.mjs, and emits every
non-empty scroll body as a labelled section in 9D coordinate order,
followed by a manifest (dist/merged-manifest.txt) carrying the phext
hash, the computed scroll count, and the merged output hash. The build
is deterministic: two runs produce byte-identical output.

    python3 redesign/merge-build.py

### merge-build.mjs: demoted to an equivalence check (panel fix F3)

There used to be two builders. The .mjs one was broken on the real
phext: it split on bytes 0x02-0x06, which are not phext breaks, and
threw a scroll-count mismatch on the real artifact; it carried no hash
pin; it took its repo path from the NF_REPO environment variable; and
its output format diverged from the Python builder's (flat scroll
labels, different manifest keys). Two builders that disagree about the
artifact are worse than one.

Decision: merge-build.py is the one canonical builder. merge-build.mjs
is retained as an **equivalence check**: an independent JavaScript
implementation of the same explode-and-merge that rebuilds the
monolith in memory and fails unless its SHA-256 matches the canonical
output byte-for-byte. It writes nothing. unit-gate.sh runs it as a leg,
so a divergence between the two implementations fails the gate.

Its filename is retained deliberately: complexity-gate.py's M9 census
lists redesign/merge-build.mjs by name. Renaming it requires updating
that list in the same act.

## The pin: redesign/phext.pin (panel fix F7)

One pin file, plain text: the phext's SHA-256, its byte size, and the
EE at which it was pinned. The builders and the fidelity check read the
pin from there and nowhere else - no code file carries a hash or count
literal, and every path is derived from the script's own location.
When the phext changes, update phext.pin in the same act (at merge
time); that one-file edit is the whole cost of a phext change. Scroll
counts are never pinned: they are computed from the phext at run time
(the merge manifest carries the count, and the gate reads it there).

## The unit gate

    bash redesign/unit-gate.sh        # from any working directory

Legs, in order:

1. Merge build, run twice; the two outputs must be byte-identical.
2. Section count in the monolith equals the manifest's computed
   scroll count.
3. **Body fidelity** (merge-fidelity.py): the multiset of per-body
   SHA-256 hashes in the monolith equals the phext's. This is the
   strong form of leg 2 - counts alone cannot prove the bodies
   survived the merge.
4. **Merge equivalence** (merge-build.mjs, above).
5. Kernel 1.8 Queues tests and bench (kernel-1.8-queues-test.mjs,
   in-repo since EE 5583; formerly /tmp/nfstage4.mjs - the gate no
   longer copies or rewrites anything in /tmp).
6. Stage-5 WASM tests (nf-core-wasm/nfstage5-test.mjs), including the
   phext_index legs: one index scroll per scroll, holding its byte
   offset in the input.

## The complexity gate

complexity-gate.py measures ten growth metrics against
complexity-gate-thresholds.txt and trips when a metric crosses its
line; each trip names the evolution round it prescribes. Its M9 metric
counts hand-edited pin literals in the build/test files; since F7 the
count is zero literals and one pin file (phext.pin, which M9 does not
scan - it is the sanctioned place for the one pin).

    python3 redesign/complexity-gate.py
