#!/bin/bash
set -e
cd ~/nf-repo
git checkout exo 2>/dev/null || git checkout -b exo origin/exo
git merge --ff-only origin/exo >/dev/null 2>&1 || true
git log --oneline -1
python3 /home/wbic16/msg-registry.py
git add docs/SCROLL-REGISTRY.md
git commit -m "scroll registry: allocate 1.1.1/1.1.9/1.1.1 to mutable subspace geometry (P-1, EE 1087 batch) — lands immediately before the first writer's tree commit (demo45), per the allocation rule; cures the allocation for the demo44 stack that already carries the delta"
git add builds/demo45
git commit -m "demo45: P-1 — mutable subspace geometry (EE 1087 batch, Feature 1): the shaped world becomes a shared subspace record on scroll 1.1.1/1.1.9/1.1.1 (registry entry in the preceding commit). world.js: geometryLine/parseGeometryScroll/resolveGeometry (last record per cell wins in replay), geoEditRefusal (the write-time playability check — spawn pad, Deep Stone + pedestal, Hall volume, sealing the entrance shaft, each refused by name), Subspace.geo + applyGeometry, genChunk consults the geometry layer after wormhole bores, before local overrides. game3.js: BACKEND.geoCoord/geoRows, boot read-back + geoKnownRecords/reconcileGeometry (the tunnel reconcile pattern), tryChisel consults geoEditRefusal per cell before carving and queues one geo line per broken cell through queueEcoLine; probe hooks geoState/geoBlockAt/geoRefusal beside tunnelsState. Ratified defaults (EE 1088): all players may edit; no per-player cap beyond the gateway budget discipline; edits do not decay; record order resolves same-cell conflicts. Gates: unit 594/0 (seed baseline 574 + 20 P-1 pins); dedicated probe nova-fox-e2e-demo43-probe build #6 SUCCESS 35/0 against the real gateway (context A carves a trench in ashfall x in [27,33], z in [28,32] through the real write path, context B renders it from the scroll alone, restart persistence, spawn + sealing refusals by name); full suite nova-fox-e2e-demo43 build #1 79 passed / 8 failed, baseline-identical named set, no new failure names; Lite 1,722,482 B on disk under the 1.9 MB cap. Producer tree (area demo43) — NOT a ship: no NF_SHIP_EE stamp, no staging. Seeded from exo 7d2ec4a (demo42); the stack has since advanced and demo44 (P-4) already stacked on this delta."
git log --oneline -3
git push origin exo
git ls-remote origin exo
