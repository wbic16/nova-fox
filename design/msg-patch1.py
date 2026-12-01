#!/usr/bin/env python3
"""P-1 mutable subspace geometry — anchored edits. Fails loudly on drift."""
import pathlib, sys

D = pathlib.Path.home() / "nf-env/areas/demo43/engine/integration"

def patch(fname, pairs):
    p = D / fname
    s = p.read_text(encoding="utf-8")
    for old, new in pairs:
        n = s.count(old)
        assert n == 1, f"{fname}: anchor count {n} != 1 for {old[:60]!r}"
        s = s.replace(old, new)
    p.write_text(s, encoding="utf-8")
    print(f"{fname}: {len(pairs)} edits ok")

# ---------------------------------------------------------------- world.js
patch("world.js", [
    # 1. Subspace ctor: the resolved geometry layer beside the tunnels.
    ("""    this.tunnels = new Map(); // EE 1034: standing wormholes, key -> record (the chart's resolved set)""",
     """    this.tunnels = new Map(); // EE 1034: standing wormholes, key -> record (the chart's resolved set)
    this.geo = new Map(); // P-1: resolved shared geometry, realmId -> Map("x,y,z" -> block) (the chart's record, replayed)"""),

    # 2. applyGeometry beside applyTunnels (insert before chiselBlock).
    ("""  chiselBlock(realmId, x, y, z) {""",
     """  // P-1: adopt the chart's resolved geometry record (the mirror of
  // applyTunnels). Returns the "realm|x,y,z" keys whose standing
  // block changed, so the view can rebuild exactly the chunks those
  // cells touch.
  applyGeometry(resolved) {
    const before = this.geo;
    this.geo = resolved || new Map();
    const changed = [];
    for (const [realmId, m] of this.geo) {
      const bm = before.get(realmId);
      for (const [k, v] of m) {
        if (!bm || bm.get(k) !== v) changed.push(`${realmId}|${k}`);
      }
    }
    for (const [realmId, bm] of before) {
      const m = this.geo.get(realmId);
      for (const k of bm.keys()) {
        if (!m || !m.has(k)) changed.push(`${realmId}|${k}`);
      }
    }
    return changed;
  }

  chiselBlock(realmId, x, y, z) {"""),

    # 3. genChunk: the geometry layer between tunnels and overrides.
    ("""  // Inscribed overrides last: what was written, stays.
  const ov = sub.overrides.get(realmId);""",
     """  // P-1: the shared geometry record — the shaped world every
  // player has written into subspace, resolved. After the tunnels
  // (a geometry carve through a bore's lining is a later, shared
  // fact and wins over the bore), before local overrides (a
  // player's own scar still wins on their own client).
  const geo = sub.geo ? sub.geo.get(realmId) : null;
  if (geo) {
    for (const [key, b] of geo) {
      const [x, y, z] = key.split(",").map(Number);
      const lx = x - x0, lz = z - z0;
      if (lx >= 0 && lz >= 0 && lx < CHUNK && lz < CHUNK && y >= 0 && y < WORLD_H) {
        data[idx(lx, y, lz)] = b;
      }
    }
  }

  // Inscribed overrides last: what was written, stays.
  const ov = sub.overrides.get(realmId);"""),

    # 4. The geometry section: grammar, resolver, write-time check.
    ("""export const BRUSHES = [""",
     """// ---------- mutable subspace geometry (P-1, EE 1087 batch) ----------------
// Will (EE 1087): world geometry itself becomes a subspace record.
// Gravity keeps a realm's down on the chart (1.1.1/1.1.5/1.1.1);
// wormholes keep crafted tunnels there (1.1.1/1.1.8/1.1.1); the
// geometry scroll (1.1.1/1.1.9/1.1.1, allocated by the scroll
// registry) is the third sibling: every shaping of the world is one
// append-only line, every client renders base world + the replayed
// record, and the record is the truth — shared by all players,
// persistent across sessions. Pure record logic lives here so the
// headless tests exercise exactly what the game decides with.
//
// Line shape: geo|<realmId>|<x>,<y>,<z>|<block>|<crafter>|<ts>
//   <block> is the resulting BLOCK id: 0 (AIR) is a carve; a
//   non-zero id is a raise/place of that block type. One line per
//   cell changed; a brush stroke is one edit event whose lines
//   share crafter + ts — the stroke's region is that line set.
//
// Ratified defaults (EE 1088, Will: "use your best judgement, nova
// fox is how the wavefront expands"): (a) all players may edit;
// (b) no per-player daily cap beyond the gateway's insert budget
// discipline; (c) edits do not decay; (d) cross-player same-cell
// conflicts resolve by record order — the last record in the
// scroll is the cell's truth, the same latest-line-wins gravity
// already runs on. (a) also covers a crafter's own supersession:
// their later edit to a cell replaces their earlier one in replay.
export function geometryLine(realmId, x, y, z, block, crafter, ts) {
  return `geo|${realmId}|${x},${y},${z}|${block}|${crafter}|${ts}`;
}

export function parseGeometryScroll(text) {
  if (!text) return [];
  const out = [];
  const known = new Set(Object.values(BLOCK));
  for (const ln of String(text).split("\\n")) {
    const parts = ln.split("|");
    if (parts.length !== 6 || parts[0] !== "geo") continue;
    const [, realmId, cellRaw, blockRaw, crafter, tsRaw] = parts;
    if (!REALMS.some((r) => r.id === realmId)) continue;
    const cell = String(cellRaw).split(",").map(Number);
    if (cell.length !== 3 || cell.some((v) => !Number.isFinite(v))) continue;
    const [x, y, z] = cell.map(Math.trunc);
    if (y < 0 || y >= WORLD_H) continue;
    const block = Number(blockRaw), ts = Number(tsRaw);
    if (!known.has(block)) continue;
    if (!crafter || !Number.isFinite(ts)) continue;
    out.push({ realmId, x, y, z, block, crafter, ts });
  }
  return out;
}

// The shaped world, resolved: per realm, cell -> standing block.
// Records apply in scroll order; the last record for a cell is its
// truth (ratified default (d)).
export function resolveGeometry(records) {
  const by = new Map();
  for (const r of records || []) {
    if (!by.has(r.realmId)) by.set(r.realmId, new Map());
    by.get(r.realmId).set(`${r.x},${r.y},${r.z}`, r.block);
  }
  return by;
}

// The write-time playability check (gravity's precedent, Will
// 2026-11-26: "the world still needs to still be playable after
// the inversion"). Judged BEFORE an edit is carved or recorded; a
// refusal is a name, not a silent no — the view says which one it
// was, as chisel refusals already do (feedback #11). `block` is the
// edit's resulting block: AIR for a carve, solid for a raise/fill.
// Returns null when the edit may stand.
export function geoEditRefusal(realmId, x, y, z, block) {
  // The arrival pad, any realm: carving strands arrivals in a pit,
  // filling buries them. The surface block and the air above it.
  const a = ARRIVAL[realmId];
  if (a && Math.abs(x - a.x) <= 1 && Math.abs(z - a.z) <= 1) {
    const h = heightAt(realmId, x, z);
    if (y === h || y === h + 1) return "spawn";
  }
  if (realmId !== DUNGEON.realm) return null;
  const d = DUNGEON;
  // The Deep Stone and the pedestal it stands on: the goal is not
  // geometry.
  if (x === d.deepStone.x && z === d.deepStone.z &&
      (y === d.deepStone.y || y === d.deepStone.y - 1)) return "deepstone";
  // The Hall's volume — its built structure and its interior air.
  // The Hall is a built place, not terrain.
  if (x >= d.x0 && x <= d.x1 && z >= d.z0 && z <= d.z1 &&
      y >= d.floorY && y <= d.ceilY) return "hall";
  // The entrance shaft: a solid fill above the ceiling seals the
  // only route down. Carving the shaft's walls seals nothing.
  if (block !== BLOCK.AIR &&
      Math.abs(x - d.shaftX) <= 1 && Math.abs(z - d.shaftZ) <= 1 &&
      y > d.ceilY) return "sealed-route";
  return null;
}

export const BRUSHES = ["""),
])

# ---------------------------------------------------------------- game3.js
patch("game3.js", [
    # 1. BACKEND: the geometry scroll beside the tunnel scroll.
    ("""  tunnelCoord: "1.1.1/1.1.8/1.1.1", // the tunnel scroll: wormholes foxes craft, shared, permanent until the crafter replaces one between the same pair (EE 1034; allocated 1.1.8 by the scroll registry)""",
     """  tunnelCoord: "1.1.1/1.1.8/1.1.1", // the tunnel scroll: wormholes foxes craft, shared, permanent until the crafter replaces one between the same pair (EE 1034; allocated 1.1.8 by the scroll registry)
  geoCoord: "1.1.1/1.1.9/1.1.1", // the geometry scroll: the shaped world itself, one line per cell a player shapes, shared, permanent (P-1, EE 1087 batch; allocated 1.1.9 by the scroll registry)"""),
    ("""  tunnelRows: [], // wormhole records actually read back from the shared chart""",
     """  tunnelRows: [], // wormhole records actually read back from the shared chart
  geoRows: [], // geometry records actually read back from the shared chart"""),

    # 2. Boot read: the geometry scroll alongside the tunnels.
    ("""        BACKEND.tunnelRows = parseTunnelScroll(await r.text());
        reconcileTunnels();
      }
    } catch (e) { /* tunnels keep their last honest state */ }""",
     """        BACKEND.tunnelRows = parseTunnelScroll(await r.text());
        reconcileTunnels();
      }
    } catch (e) { /* tunnels keep their last honest state */ }
    try {
      const r = await fetch(
        `${BACKEND.base}/api/v2/select?p=${BACKEND.phext}&c=${BACKEND.geoCoord}`,
        { method: "GET", signal: AbortSignal.timeout(5000) });
      if (r.ok) {
        BACKEND.geoRows = parseGeometryScroll(await r.text());
        reconcileGeometry();
      }
    } catch (e) { /* geometry keeps its last honest state */ }"""),

    # 3. Reconcile: mirror of the tunnel pair, before the rift-end spec.
    ("""// One end of a rift link, as a tunnel end spec: the ring's own""",
     """// ---------- the shaped world on the shared chart (P-1) -----------
// The geometry scroll is the record of truth for every shaping,
// append-only, reconciled on read-back exactly the way gravity and
// the tunnels reconcile: this fox's own queued edits count from
// the moment they are made; the scroll wins its own ties once they
// land. Ratified defaults (EE 1088): all players may edit; no cap
// beyond the gateway's budget; no decay; record order wins a cell.
function geoKnownRecords() {
  const queued = [];
  for (const seg of ecoOutbox) {
    if (seg.coord !== BACKEND.geoCoord) continue;
    for (const r of parseGeometryScroll(seg.line)) { r.queued = true; queued.push(r); }
  }
  const all = [...BACKEND.geoRows, ...queued];
  all.sort((a, b) => (a.ts - b.ts) || ((a.queued ? 0 : 1) - (b.queued ? 0 : 1)));
  return all;
}

// Attune the local mirror to the resolved record: changed cells
// regenerate their chunks in the current realm; other realms'
// edits stamp when their chunks next generate.
function reconcileGeometry() {
  const resolved = resolveGeometry(geoKnownRecords());
  const changed = sub.applyGeometry(resolved);
  if (!changed.length) return;
  const chunks = new Set();
  for (const key of changed) {
    const [realmId, cell] = key.split("|");
    if (realmId !== state.realm) continue;
    const [x, , z] = cell.split(",").map(Number);
    chunks.add(`${Math.floor(x / CHUNK)},${Math.floor(z / CHUNK)}`);
  }
  for (const k of chunks) {
    const [cx, cz] = k.split(",").map(Number);
    regenerateChunk(cx, cz);
  }
}

// One end of a rift link, as a tunnel end spec: the ring's own"""),

    # 4. tryChisel: protected-cell pre-check, carved-cell capture.
    ("""    let shaped = 0, broke = 0, lastLevel = 0, refusal = null;""",
     """    let shaped = 0, broke = 0, lastLevel = 0, refusal = null;
    let geoRefusal = null; const carved = [];"""),
    ("""    for (const [bx, by, bz] of cells) {
      const r = sub.chiselBlock(state.realm, bx, by, bz);
      if (r.ok) {
        if (r.broke) broke++; else { shaped++; lastLevel = r.level; }""",
     """    for (const [bx, by, bz] of cells) {
      // P-1: the write-time playability check — a protected cell is
      // not carved and not recorded, and its refusal names itself.
      const gRef = geoEditRefusal(state.realm, bx, by, bz, BLOCK.AIR);
      if (gRef) { if (!geoRefusal) geoRefusal = gRef; continue; }
      const r = sub.chiselBlock(state.realm, bx, by, bz);
      if (r.ok) {
        if (r.broke) { broke++; carved.push([bx, by, bz]); }
        else { shaped++; lastLevel = r.level; }"""),

    # 5. tryChisel: named popups for geometry refusals.
    ("""      else if (refusal === "gone") damagePopup("already broken through", "#93a7cc");
      return false;""",
     """      else if (refusal === "gone") damagePopup("already broken through", "#93a7cc");
      else if (geoRefusal === "deepstone") damagePopup("the Deep Stone will not shape", "#93a7cc");
      else if (geoRefusal === "hall") damagePopup("the Hall is a built place — it will not shape", "#93a7cc");
      else if (geoRefusal === "spawn") damagePopup("the arrival ground is protected — it will not shape", "#93a7cc");
      else if (geoRefusal === "sealed-route") damagePopup("that would seal the way down — it will not shape", "#93a7cc");
      return false;"""),

    # 6. tryChisel: the record write — one geo line per carved cell.
    ("""    sfx.noise({ peak: 0.16, decay: 0.09, freq: broke ? 500 : 1100 });""",
     """    // P-1: the stroke is a record. Every cell it broke is one
    // append-only line on the geometry scroll, through the same
    // outbox discipline as gravity and the tunnels; this fox's own
    // mirror attunes to it in the same frame (reconcileGeometry).
    if (carved.length) {
      const ts = Date.now();
      for (const [bx, by, bz] of carved) {
        queueEcoLine(BACKEND.geoCoord,
          geometryLine(state.realm, bx, by, bz, BLOCK.AIR, playerName, ts));
      }
      reconcileGeometry();
    }
    sfx.noise({ peak: 0.16, decay: 0.09, freq: broke ? 500 : 1100 });"""),
])

# ---------------------------------------------------------------- test3.mjs
patch("test3.mjs", [
    ("""  parseTunnelScroll, resolveTunnels, tunnelKey, tunnelBlockAt, tunnelProgress, tunnelServes,""",
     """  parseTunnelScroll, resolveTunnels, tunnelKey, tunnelBlockAt, tunnelProgress, tunnelServes,
  geometryLine, parseGeometryScroll, resolveGeometry, geoEditRefusal,"""),
])
print("all patches applied")
