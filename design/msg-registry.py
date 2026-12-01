#!/usr/bin/env python3
"""Claim the geometry scroll in docs/SCROLL-REGISTRY.md (N=9)."""
import pathlib

p = pathlib.Path.home() / "nf-repo/docs/SCROLL-REGISTRY.md"
s = p.read_text(encoding="utf-8")

row_anchor = """| 1.1.1/1.1.8/1.1.1 | **Wormholes**"""
assert s.count(row_anchor) == 1
# append the geometry row after the wormholes row (end of that line)
lines = s.split("\n")
for i, ln in enumerate(lines):
    if ln.startswith(row_anchor):
        lines.insert(i + 1,
            "| 1.1.1/1.1.9/1.1.1 | **Mutable subspace geometry** — the shaped world itself: one line per cell a player shapes, carve (AIR) or raise (block id) (P-1, EE 1087 batch, demo45) | `BACKEND.geoCoord` | Game: ecoOutbox via queueEcoLine `geo|` lines (the chisel in game3.js `tryChisel`; P-4's shaping strike writes through the same record path, demo44) | select read-back → `parseGeometryScroll` / `resolveGeometry` (world.js); `Subspace.geo` in `genChunk` | Append-only; replay resolves per cell — the last record in scroll order is the cell's truth. Ratified defaults (EE 1088): all players may edit; no per-player cap beyond the gateway budget; edits do not decay; record order resolves cross-player conflicts. Protected cells refused at write time by `geoEditRefusal` (spawn pad, Deep Stone + pedestal, Hall volume, sealing the entrance shaft) | **Built** — producer tree demo45 (merge request in DEV-LOOP-LOG); delta already stacked on by demo44 (P-4) |")
        break
s = "\n".join(lines)

old_free = """- N = 1 log · 2 board · 3 purchase · 4 economy · 5 gravity · 6 forms ·
  7 ideas (allocated, unadopted) · 8 wormholes (demo34)
- **Next free: N = 9** — `1.1.1/1.1.9/1.1.1`, then 10, 11, … in order."""
new_free = """- N = 1 log · 2 board · 3 purchase · 4 economy · 5 gravity · 6 forms ·
  7 ideas (allocated, unadopted) · 8 wormholes (demo34) · 9 geometry (demo45)
- **Next free: N = 10** — `1.1.1/1.1.10/1.1.1`, then 11, 12, … in order."""
assert s.count(old_free) == 1
s = s.replace(old_free, new_free)

old_hist = """## History
"""
new_hist = """## History

- 2026-11-27 — Mutable subspace geometry allocated `1.1.1/1.1.9/1.1.1`
  (EE 1087 feedback batch, Feature 1; producer tree demo45): the
  shaped world is a shared subspace record under the same
  append-only discipline as gravity and wormholes — `geo|` lines,
  one per cell shaped; replay is last-record-per-cell; the four
  open questions from the requirements window stand RATIFIED as
  defaults (EE 1088, Will: "use your best judgement, nova fox is
  how the wavefront expands"). Registry entry lands in the commit
  immediately before the first writer's tree commit, per the
  allocation rule; the P-4 tree (demo44) had already stacked on
  the P-1 delta before this entry landed, and this entry cures
  the allocation for the whole stack.
"""
assert s.count(old_hist) == 1
s = s.replace(old_hist, new_hist, 1)

p.write_text(s, encoding="utf-8")
print("registry updated")
