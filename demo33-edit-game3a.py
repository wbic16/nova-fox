#!/usr/bin/env python3
# demo34 (EE 1034 batch) game3.js, part A: item 1 — wormhole tunnels.
# Removes demo31's warp transit whole; restores the walk-through
# tunnel, integrated: subspace tunnel records (scroll 1.1.1/1.1.8)
# that genChunk stamps into the world (world.js carries the bore).
import sys

def rep(src, old, new, n=1):
    c = src.count(old)
    assert c == n, f"anchor count {c} != {n} for: {old[:70]!r}"
    return src.replace(old, new)

for d in sys.argv[1:]:
    p = d + "/game3.js"
    s = open(p).read()

    # --- BACKEND: the tunnel scroll -----------------------------------
    s = rep(s,
      '  ideaCoord: "1.1.1/1.1.7/1.1.1", // the ideas scroll: tellings at the door (demo8; coordinate allocated 1.1.7 by the scroll registry, EE 974 — forms keep 1.1.6)',
      '  ideaCoord: "1.1.1/1.1.7/1.1.1", // the ideas scroll: tellings at the door (demo8; coordinate allocated 1.1.7 by the scroll registry, EE 974 — forms keep 1.1.6)\n'
      '  tunnelCoord: "1.1.1/1.1.8/1.1.1", // the tunnel scroll: wormholes foxes craft, shared, permanent until the crafter replaces one between the same pair (EE 1034; allocated 1.1.8 by the scroll registry)')
    s = rep(s,
      '  ideaRows: [], // ideas actually read back, resolved to their current state',
      '  ideaRows: [], // ideas actually read back, resolved to their current state\n'
      '  tunnelRows: [], // wormhole records actually read back from the shared chart')

    # --- backendFlush: read the tunnel scroll back ---------------------
    s = rep(s,
      '    } catch (e) { /* gravity keeps its last honest state */ }',
      '    } catch (e) { /* gravity keeps its last honest state */ }\n'
      '    try {\n'
      '      const r = await fetch(\n'
      '        `${BACKEND.base}/api/v2/select?p=${BACKEND.phext}&c=${BACKEND.tunnelCoord}`,\n'
      '        { method: "GET", signal: AbortSignal.timeout(5000) });\n'
      '      if (r.ok) {\n'
      '        BACKEND.tunnelRows = parseTunnelScroll(await r.text());\n'
      '        reconcileTunnels();\n'
      '      }\n'
      '    } catch (e) { /* tunnels keep their last honest state */ }')

    # --- tunnel glue: known records, reconcile, serve-or-craft ---------
    s = rep(s, 'function updateSyncLabel() {',
      '// ---------- wormholes on the shared chart (EE 1034, item 1) -------\n'
      '// Will (2026-11-27 00:55 + 00:58 CST): "the warp tunnel you build\n'
      '// is permanent" — "wormholes you craft are shared across all\n'
      '// players - but if you form a new wormhole between the same two\n'
      '// realms, your old one disappears." The tunnel scroll is the\n'
      '// record of truth, append-only, reconciled on read-back exactly\n'
      '// the way gravity reconciles (demo10\'s discipline): this fox\'s\n'
      '// own queued crafts count from the moment they are made; the\n'
      '// scroll wins its own ties once they land.\n'
      'function tunnelKnownRecords() {\n'
      '  const queued = [];\n'
      '  for (const seg of ecoOutbox) {\n'
      '    if (seg.coord !== BACKEND.tunnelCoord) continue;\n'
      '    for (const r of parseTunnelScroll(seg.line)) { r.queued = true; queued.push(r); }\n'
      '  }\n'
      '  const all = [...BACKEND.tunnelRows, ...queued];\n'
      '  all.sort((a, b) => (a.ts - b.ts) || ((a.queued ? 0 : 1) - (b.queued ? 0 : 1)));\n'
      '  return all;\n'
      '}\n'
      '\n'
      '// Attune the local mirror to the standing set: new bores are\n'
      '// stamped into the world, retired ones regenerated away. Only\n'
      '// chunks in the current realm are rebuilt here — the far end\'s\n'
      '// bore stamps when its realm next generates.\n'
      'function reconcileTunnels() {\n'
      '  const standing = resolveTunnels(tunnelKnownRecords());\n'
      '  const changed = sub.applyTunnels(standing);\n'
      '  if (!changed.length) return;\n'
      '  for (const t of standing) {\n'
      '    if (!changed.includes(tunnelKey(t))) continue;\n'
      '    for (const e of [t.a, t.b]) {\n'
      '      if (e.realmId !== state.realm) continue;\n'
      '      markScrollChunksDirty(state.realm, scrollOfBlock(e.mx), scrollOfBlock(e.mz));\n'
      '      markScrollChunksDirty(state.realm,\n'
      '        scrollOfBlock(e.mx + e.dx * TUNNEL_LEN), scrollOfBlock(e.mz + e.dz * TUNNEL_LEN));\n'
      '      const x0 = Math.min(e.mx, e.mx + e.dx * TUNNEL_LEN), x1 = Math.max(e.mx, e.mx + e.dx * TUNNEL_LEN);\n'
      '      const z0 = Math.min(e.mz, e.mz + e.dz * TUNNEL_LEN), z1 = Math.max(e.mz, e.mz + e.dz * TUNNEL_LEN);\n'
      '      for (let cx = Math.floor(x0 / CHUNK); cx <= Math.floor(x1 / CHUNK); cx++)\n'
      '        for (let cz = Math.floor(z0 / CHUNK); cz <= Math.floor(z1 / CHUNK); cz++)\n'
      '          regenerateChunk(cx, cz);\n'
      '    }\n'
      '  }\n'
      '  const link = state.riftLink;\n'
      '  if (link && !link.tunnel) {\n'
      '    link.tunnel = tunnelServes(standing, link.a.realmId, link.b.realmId,\n'
      '      Math.floor(link.a.x), Math.floor(link.a.z));\n'
      '  }\n'
      '}\n'
      '\n'
      '// One end of a rift link, as a tunnel end spec: the ring\'s own\n'
      '// cell, the walk direction snapped to its axis (the direction\n'
      '// from the landing toward the ring — the way the fox walks in),\n'
      '// the ring\'s ground (riftEnd\'s feetY: feet rest at feetY + 1 on\n'
      '// either surface), and the realm\'s down at the mouth.\n'
      'function tunnelEndSpec(end) {\n'
      '  const rawX = end.x - end.landX, rawZ = end.z - end.landZ;\n'
      '  const dx = Math.abs(rawX) >= Math.abs(rawZ) ? (Math.sign(rawX) || 1) : 0;\n'
      '  const dz = dx === 0 ? (Math.sign(rawZ) || 1) : 0;\n'
      '  return {\n'
      '    realmId: end.realmId, mx: Math.floor(end.x), mz: Math.floor(end.z),\n'
      '    dx, dz, floorY: end.feetY,\n'
      '    gdir: sub.gravityOf(end.realmId, scrollOfBlock(end.x), scrollOfBlock(end.z)),\n'
      '  };\n'
      '}\n'
      '\n'
      '// Serve-or-craft for a freshly opened link: a standing wormhole\n'
      '// (any fox\'s) whose mouth stands at either of this link\'s ends\n'
      '// serves it. Otherwise this fox crafts one — retiring his own\n'
      '// older wormhole between the same pair first (its record is\n'
      '// queued BEFORE the new craft, one tick older, so the resolver\n'
      '// reads the replacement in order).\n'
      'function ensureTunnelsForLink(link) {\n'
      '  const a = tunnelEndSpec(link.a), b = tunnelEndSpec(link.b);\n'
      '  const standing = resolveTunnels(tunnelKnownRecords());\n'
      '  const served = tunnelServes(standing, a.realmId, b.realmId, a.mx, a.mz)\n'
      '    || tunnelServes(standing, a.realmId, b.realmId, b.mx, b.mz);\n'
      '  if (served) { link.tunnel = served; return served; }\n'
      '  const ts = Date.now();\n'
      '  const old = standing.find((t) => t.crafter === playerName &&\n'
      '    ((t.a.realmId === a.realmId && t.b.realmId === b.realmId) ||\n'
      '     (t.a.realmId === b.realmId && t.b.realmId === a.realmId)));\n'
      '  if (old) queueEcoLine(BACKEND.tunnelCoord, tunnelRetireLine(playerName, a.realmId, b.realmId, ts));\n'
      '  const tun = makeTunnel(playerName, a, b, ts + (old ? 1 : 0));\n'
      '  queueEcoLine(BACKEND.tunnelCoord, tunnelLine(tun));\n'
      '  persistEcoOutbox();\n'
      '  link.tunnel = tun;\n'
      '  reconcileTunnels(); // the bore is stamped at once; the chart catches up\n'
      '  return tun;\n'
      '}\n'
      '\n'
      'function updateSyncLabel() {')

    # --- openRift: craft/serve at open ----------------------------------
    s = rep(s,
      '  sub.noteRiftLink(state.riftLink.id, a, b); // EE 1023 (item 1): subspace accommodates the rift',
      '  sub.noteRiftLink(state.riftLink.id, a, b); // EE 1023 (item 1): subspace accommodates the rift\n'
      '  ensureTunnelsForLink(state.riftLink); // EE 1034 (item 1): a standing wormhole serves this link, or this fox crafts one — permanently, and shared')

    # --- closeRift ends a transit first ---------------------------------
    s = rep(s, 'function closeRift() {\n  if (state.rift) {',
      'function closeRift() {\n  if (state.transit) endTransit();\n  if (state.rift) {')

    # --- the transit itself: warp out, tunnel in -------------------------
    start = s.index('// ---------- walking through the rift (EE 1023, item 1)')
    end_marker = 'function endTransit() {\n  state.transit = null;\n}\n'
    end = s.index(end_marker) + len(end_marker)
    new_block = '''// ---------- walking through the rift (EE 1034, item 1) ---------------------
// Will (EE 1034): demo31's in-place warp "feels forced/fake — the
// tunnel mechanism in a prior build was better, but just lacked
// integration with the world's geometry"; "the warp tunnel you
// build is permanent"; "wormholes you craft are shared across all
// players — but if you form a new wormhole between the same two
// realms, your old one disappears."
//
// So the transit is a TUNNEL again — but no detached pocket page.
// When a rift opens, a wormhole is crafted (or a standing one
// found) between its ends and inscribed on the tunnel scroll
// (1.1.1/1.1.8/1.1.1 — subspace, shared, append-only, gravity's
// discipline). genChunk stamps the bore into the world itself: a
// real passage of blocks, lined half with the home realm's stone
// and half with the destination's, standing in the world whether
// or not anyone is crossing. The fox steps into the ring and
// WALKS the bore; near its far end the crossing executes through
// crossThroughRift — the same arrival every crossing has always
// taken — and he steps out of the far ring with the far bore at
// his back. Walking back out the way he came unmakes the
// crossing, and nothing else does: no timer, no grip, no screen
// warp. The far disc and a drift of motes dress the bore's far
// end — a view, honestly a view, of where the walk leads.
// Named limit: the bore is straight and axis-aligned, because a
// curved passage cannot be honest blocks in this engine.

function beginTransit() {
  if (state.transit || !state.rift || !state.riftLink) return;
  const link = state.riftLink, r = state.rift;
  const fromEnd = r.end;
  const other = link[fromEnd === "a" ? "b" : "a"];
  const carried = computeCarried(r);
  const tunnel = link.tunnel || ensureTunnelsForLink(link);
  state.flying = false; // the tunnel is walked, not flown
  state.transit = { link, fromEnd, other, carried, tunnel, t0: performance.now(), crossed: false };
  buildTransitMeshes(state.transit);
  flashPortal();
  sfx.portal();
  sub.log("transit", `${realmName(state.realm)} — the walk through begins`,
    "the tunnel stands in the world; the crossing waits at its far end");
}

// The bore's dressing: the far disc — the ring's own live view,
// standing at the passage's end, visible the whole walk — and a
// slow drift of motes, the tunnel's weather. Dressing only: the
// passage itself is blocks.
function buildTransitMeshes(T) {
  disposeTransitMeshes();
  const tun = T.tunnel;
  if (!tun) return;
  const end = tun.a.realmId === state.realm ? tun.a : tun.b;
  const group = new THREE.Group();
  const fx = end.mx + end.dx * (TUNNEL_LEN - 1) + 0.5;
  const fz = end.mz + end.dz * (TUNNEL_LEN - 1) + 0.5;
  const fy = end.floorY + 1 + 1.65 * end.gdir;
  const disc = new THREE.Mesh(
    new THREE.CircleGeometry(1.7, 24),
    state.rift && state.rift.viewOk && portalRT
      ? new THREE.MeshBasicMaterial({ map: portalRT.texture, side: THREE.DoubleSide })
      : new THREE.MeshBasicMaterial({
          color: RIFT_TINT[T.other.realmId] ?? 0x0e4d8f,
          transparent: true, opacity: 0.55, side: THREE.DoubleSide }));
  disc.position.set(fx, fy, fz);
  disc.lookAt(end.mx + 0.5, fy, end.mz + 0.5);
  group.add(disc);
  const N = 90;
  const pos = new Float32Array(N * 3);
  const seeds = [];
  for (let i = 0; i < N; i++) {
    seeds.push({
      a: (kernels.hash(`tunmote|${i}|a`) % 1000) / 1000,
      b: (kernels.hash(`tunmote|${i}|b`) % 1000) / 1000,
      c: (kernels.hash(`tunmote|${i}|c`) % 1000) / 1000,
      sp: 0.5 + (kernels.hash(`tunmote|${i}|d`) % 60) / 100,
    });
  }
  const geo = new THREE.BufferGeometry();
  geo.setAttribute("position", new THREE.BufferAttribute(pos, 3));
  const motes = new THREE.Points(geo, new THREE.PointsMaterial({
    color: 0xbfe9ff, size: 0.14, transparent: true, opacity: 0.75, depthWrite: false,
  }));
  motes.frustumCulled = false;
  group.add(motes);
  scene.add(group);
  T.meshes = group;
  T.motes = motes;
  T.moteSeeds = seeds;
  T.moteEnd = end;
  stepTransitMotes(T, performance.now());
}

function stepTransitMotes(T, now) {
  if (!T.motes || !T.moteEnd) return;
  const end = T.moteEnd;
  const pos = T.motes.geometry.attributes.position;
  for (let i = 0; i < T.moteSeeds.length; i++) {
    const sd = T.moteSeeds[i];
    const along = ((sd.a + now * 0.000012 * sd.sp) % 1) * (TUNNEL_LEN - 2) + 0.5;
    const wob = now * 0.0004 * sd.sp + sd.b * 6.283;
    const lat = Math.sin(wob) * 1.1;
    const up = 0.6 + sd.c * 2.2 + Math.cos(wob * 0.7) * 0.3;
    pos.setXYZ(i,
      end.mx + 0.5 + end.dx * along + (end.dz !== 0 ? lat : 0),
      end.floorY + 1 + up * end.gdir,
      end.mz + 0.5 + end.dz * along + (end.dx !== 0 ? lat : 0));
  }
  pos.needsUpdate = true;
}

function transitStep(now, dt) {
  const T = state.transit;
  if (!T) return;
  if (state.dead) { endTransit(); return; }
  const r = state.rift;
  if (!r || !state.riftLink) { endTransit(); return; }
  r.mesh.rotation.z += dt * 0.7;
  if (r.viewOk) renderPortalView(now);
  stepTransitMotes(T, now);
  if (T.crossed) return;
  const tun = T.tunnel;
  if (!tun) {
    // No tunnel could be crafted or found (its record could not
    // be composed): the ring alone remains, and crossing at its
    // disc is the honest remainder — never a faked passage.
    T.crossed = true;
    crossThroughRift(T.carried);
    endTransit();
    return;
  }
  const p = tunnelProgress(tun, state.realm, state.pos.x, state.pos.z);
  if (!p) { endTransit(); return; }
  if (p.along >= TUNNEL_LEN - 3) {
    T.crossed = true;
    crossThroughRift(T.carried); // the arrival is the crossing's own
    endTransit();
    return;
  }
  if (p.along < -2 || Math.abs(p.lat) > 3) {
    // Walked back out, or strayed out of the bore's line: the
    // crossing is unmade by the fox's own feet. The ring disarms,
    // so stepping back in is a fresh decision, not a hair trigger.
    endTransit();
    if (state.rift) state.rift.armed = false;
    toast("You step back out of the tunnel — the crossing unmade.", 2200);
  }
}

function disposeTransitMeshes() {
  const T = state.transit;
  if (T && T.meshes) {
    scene.remove(T.meshes);
    T.meshes = null;
    T.motes = null;
  }
}

function endTransit() {
  disposeTransitMeshes();
  state.transit = null;
}
'''
    s = s[:start] + new_block + s[end:]

    # --- the warp pass itself: gone --------------------------------------
    s = rep(s, '  buildWarpPass(); // EE 1023 (item 1): the warp pass + hyperspace streaks\n', '')
    s = rep(s,
      '  if (warpRT) { // EE 1023: the warp\'s canvas follows the stage\n'
      '    const db = renderer.getDrawingBufferSize(new THREE.Vector2());\n'
      '    warpRT.setSize(Math.max(2, db.x), Math.max(2, db.y));\n'
      '  }\n', '')
    wstart = s.index('// ---------- the warp (EE 1023, item 1)')
    wend_marker = '  renderer.render(warpScene, warpCam);\n}\n'
    wend = s.index(wend_marker) + len(wend_marker)
    s = s[:wstart] + (
      '// ---------- the frame (EE 1034, item 1) ------------------------------\n'
      '// The EE 1023 warp pass is GONE (Will: it felt forced/fake).\n'
      '// The scene renders straight to the canvas; the tunnel the fox\n'
      '// walks is geometry in the world and needs no screen effect.\n'
      'let warpLevelNow = 0; // the warp\'s old strength handle: honestly zero now\n'
      '\n'
      'function renderFrame(now, dt) {\n'
      '  renderer.render(scene, camera);\n'
      '}\n') + s[wend:]

    # --- the state comment tells the new truth -----------------------------
    s = rep(s,
      '  transit: null, // the rift crossing in progress, or null (EE 1023: a warp, in the world itself)',
      '  transit: null, // the rift crossing in progress, or null (EE 1034: a tunnel walk, in the world itself)')

    open(p, "w").write(s)
    print("game3.js part A patched OK in", d)
