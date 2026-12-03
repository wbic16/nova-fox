// ===== telemetry: the game reports its own exploration (EE 1652) =====
// Will (EE ~1654): "add telemetry while players explore the world so
// you can auto-detect problems". Design: TELEMETRY-DESIGN.md
// (design.6duml chapter 12, Appendix I). Fixtures F-GAME-115..118.
//
// This file is two halves. The pure core (budgets, line format,
// sanitizer, percentiles, the anomaly verdict, the budgeted sink)
// carries no game references and is unit-pinned by test3.mjs. The
// glue at the bottom runs only in a browser: it polls the game's own
// state surfaces on a 500 ms tick, diffs, and feeds the sink. It
// never writes game state.

export const TELEMETRY_EVENT_CAP = 600;      // events per session, hard
export const TELEMETRY_FLUSH_EVENTS = 25;    // batch size
export const TELEMETRY_FLUSH_MS = 15000;     // batch age
export const TELEMETRY_SCAN_MS = 2000;       // anomaly scan cadence
export const TELEMETRY_POS_MS = 5000;        // position sample cadence
export const TELEMETRY_EMIT_BUDGET_US = 50;  // design budget, mean emit

// The event schema — the gateway validates against its own copy of
// this table; the two must move together (TELEMETRY-DESIGN §1).
export const TELEMETRY_KINDS = {
  session: ["ee", "loader", "class", "num"],
  realm:   ["from", "to"],
  pos:     ["realm", "x", "y", "z"],
  death:   ["realm", "x", "y", "z", "cause"],
  collect: ["realm", "score"],
  tune:    ["realm", "code"],
  cross:   ["realm", "ok"],
  error:   ["msg"],
  perf:    ["realm", "frames", "p10", "p50", "p95", "long"],
  anomaly: ["etype", "kind", "id", "realm", "x", "y", "z", "path"],
  summary: ["events", "dropped", "batches", "emit_us", "scan_us", "dur_s"],
};

const TELEMETRY_VALUE_OK = /^[A-Za-z0-9.,_:;+-]*$/;

export function telemetrySanitizeMsg(s) {
  // Error text is engine text, never player text — but belt and
  // braces: strip anything outside the line alphabet, cap the length,
  // so no free text can ever ride a telemetry line (F-GAME-118).
  return String(s == null ? "" : s).replace(/[^A-Za-z0-9 ._:+-]/g, "_").slice(0, 120);
}

function telemetryValue(v) {
  if (typeof v === "number") {
    if (!Number.isFinite(v)) return "nan";
    return Math.round(v * 10) / 10;
  }
  const s = String(v == null ? "-" : v);
  return TELEMETRY_VALUE_OK.test(s) ? s : telemetrySanitizeMsg(s).replace(/ /g, "_");
}

// Format one event line (without the v=/sid=/t= prefix the sink adds).
// Returns null for an unknown kind — an unformattable event is a bug,
// and the sink counts it as dropped rather than emitting off-schema.
export function telemetryFormatEvent(kind, fields) {
  const spec = TELEMETRY_KINDS[kind];
  if (!spec) return null;
  let out = "k=" + kind;
  for (const name of spec) {
    out += " " + name + "=" + telemetryValue(fields ? fields[name] : undefined);
  }
  return out;
}

// Percentiles of a numeric sample array (fps windows, emit costs).
export function telemetryPercentiles(samples) {
  if (!samples.length) return { p10: 0, p50: 0, p95: 0 };
  const s = [...samples].sort((a, b) => a - b);
  const at = (q) => s[Math.min(s.length - 1, Math.floor(q * s.length))];
  return { p10: at(0.10), p50: at(0.50), p95: at(0.95) };
}

// The entity-solid verdict: an entity is embedded when BOTH body
// cells — the one at its chest and the one at its head, above the
// surface it stands on — are solid geometry. blockAt(x, y, z) returns
// a block id; 0 is air. Pure: the glue supplies the game's own
// physics read (solidAt over the loaded chunk store); the pins
// supply a stub.
export function telemetryEntitySolid(blockAt, x, y, z) {
  return blockAt(x, y + 1, z) !== 0 && blockAt(x, y + 2, z) !== 0;
}

// The budgeted sink. send(envelope) must return a Promise; a rejected
// send drops the batch whole (counted, never retried — no retry
// storm against a sick gateway). now() is injectable for the pins.
export function createTelemetrySink(opts) {
  const cap = opts.cap, flushAt = opts.flushEvents, send = opts.send;
  const now = opts.now || (() => performance.now());
  let queue = [], sentEvents = 0, dropped = 0, batches = 0, failures = 0;
  let inFlight = false, emitUsTotal = 0, emitCount = 0, scanUsTotal = 0, scanCount = 0;
  const t0 = now();

  function emit(sid, kind, fields) {
    const start = now();
    if (sentEvents + queue.length >= cap) { dropped++; return false; }
    const line = telemetryFormatEvent(kind, fields);
    if (line === null) { dropped++; return false; }
    const t = Math.max(0, Math.round(now() - t0));
    queue.push(`v=1 sid=${sid} t=${t} ${line}`);
    emitUsTotal += (now() - start) * 1000; emitCount++;
    if (queue.length >= flushAt) flush();
    return true;
  }

  function flush() {
    if (inFlight || !queue.length) return Promise.resolve(false);
    const batch = queue; queue = [];
    inFlight = true;
    return Promise.resolve()
      .then(() => send(batch))
      .then(() => { sentEvents += batch.length; batches++; inFlight = false; return true; })
      .catch(() => { dropped += batch.length; failures++; inFlight = false; return false; });
  }

  return {
    emit, flush,
    noteScan(us) { scanUsTotal += us; scanCount++; },
    stats() {
      return {
        queued: queue.length, sent: sentEvents, dropped, batches, failures,
        emitUsMean: emitCount ? Math.round(emitUsTotal / emitCount) : 0,
        scanUsMean: scanCount ? Math.round(scanUsTotal / scanCount) : 0,
        durS: Math.round((now() - t0) / 1000),
      };
    },
  };
}

// ---------- glue (browser only) ----------
function telemetryBoot() {
  const LS = window.localStorage;
  let enabled = true;
  try { enabled = LS.getItem("nova-phox-telemetry") !== "off"; } catch (e) { /* private mode: still on, LS is best-effort */ }
  if (!enabled) { window.NF_TELEM = { state: () => ({ disabled: true }) }; return; }

  const sid = (() => {
    const b = new Uint8Array(6);
    (window.crypto || {}).getRandomValues ? crypto.getRandomValues(b) : b.forEach((_, i) => b[i] = Math.floor(Math.random() * 256));
    return [...b].map((v) => v.toString(16).padStart(2, "0")).join("");
  })();

  const shipEe = () => {
    const m = new RegExp("NF_SHIP" + "_EE:(\\d+)").exec(document.documentElement.innerHTML || "");
    return m ? parseInt(m[1], 10) : 0; // a NUMBER — the gateway's envelope schema is strict about it
  };
  const loader = /lite/.test(location.pathname) ? "lite" : "full";
  const evClass = () => {
    try {
      const c = LS.getItem("nova-phox-telemetry-class");
      if (c) return c;
    } catch (e) { /* fall through */ }
    return publicNumber() === 1 ? "WILL-PLAYED" : "PLAYER";
  };
  const publicNumber = () => {
    try {
      const rows = (typeof BACKEND !== "undefined" && BACKEND.purchaseRows) || [];
      const mine = rows.find((r) => r && r.name === (typeof playerName !== "undefined" ? playerName : ""));
      return mine && typeof mine.n === "number" ? mine.n : null;
    } catch (e) { return null; }
  };

  const sink = createTelemetrySink({
    cap: TELEMETRY_EVENT_CAP, flushEvents: TELEMETRY_FLUSH_EVENTS,
    send: (lines) => fetch(`${BACKEND.base}/api/v2/telemetry`, {
      method: "POST", headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ v: 1, sid, ee: shipEe(), events: lines }),
      keepalive: true,
    }).then((r) => { if (!r.ok) throw new Error("telemetry " + r.status); }),
  });
  window.NF_TELEM = { state: () => ({ sid, ee: shipEe(), class: evClass(), ...sink.stats() }) };

  let booted = false, prevRealm = null, prevDead = false, prevScore = null;
  let prevLinkId = null, prevCrosses = 0, lastPos = null, lastPosT = 0;
  let tick = 0, summarySent = false;
  const pathRings = new Map();   // entity id -> last cells
  const anomalyLast = new Map(); // id|etype -> last emit ms
  let frameDts = [], perfWindowStart = performance.now(), perfRealm = null;

  const raf = (t) => {
    if (raf.last) { frameDts.push(t - raf.last); if (frameDts.length > 3600) frameDts.splice(0, 600); }
    raf.last = t;
    requestAnimationFrame(raf);
  };
  requestAnimationFrame(raf);

  function flushPerf(realm) {
    if (!realm || frameDts.length < 30) { frameDts = []; return; }
    const fps = frameDts.map((dt) => 1000 / Math.max(dt, 0.01));
    const p = telemetryPercentiles(fps);
    sink.emit(sid, "perf", { realm, frames: frameDts.length,
      p10: Math.round(p.p10), p50: Math.round(p.p50), p95: Math.round(p.p95),
      long: frameDts.filter((dt) => dt > 50).length });
    frameDts = [];
    perfWindowStart = performance.now();
  }

  function anomaly(etype, m, pos) {
    const key = m.id + "|" + etype, nowMs = performance.now();
    if (anomalyLast.get(key) && nowMs - anomalyLast.get(key) < 30000) return;
    anomalyLast.set(key, nowMs);
    const ring = pathRings.get(m.id) || [];
    sink.emit(sid, "anomaly", { etype, kind: m.kind, id: m.id, realm: state.realm,
      x: pos.x, y: pos.y, z: pos.z, path: ring.join(";") || "-" });
  }

  function scanAnomalies() {
    const start = performance.now();
    // Solidity probes use the game's own physics read: solidAt over
    // the loaded chunk store (base terrain fallback, never a chunk
    // generation). geoBlockAt was the wrong probe — it regenerates a
    // whole chunk per call and took a full scan to 149 ms in the
    // EE 1657 diagnostic, a frame-time defect in the detector itself.
    // solidAt reads the world as loaded and played, which is also
    // the honest domain for "inside a wall": the wall the player sees.
    const blockAt = (x, y, z) => (solidAt(x, y, z) ? 1 : 0);
    const p = state.pos;
    if (![p.x, p.y, p.z, state.hp].every(Number.isFinite)) {
      sink.emit(sid, "anomaly", { etype: "state-nan", kind: "fox", id: 0, realm: state.realm,
        x: p.x, y: p.y, z: p.z, path: "-" });
    } else if (state.vel && state.vel.y < -8) {
      let floorFound = false;
      for (let dy = 2; dy <= 48 && !floorFound; dy += 4) {
        if (blockAt(Math.floor(p.x), Math.floor(p.y) - dy, Math.floor(p.z)) !== 0) floorFound = true;
      }
      if (!floorFound) sink.emit(sid, "anomaly", { etype: "player-below-floor", kind: "fox", id: 0,
        realm: state.realm, x: p.x, y: p.y, z: p.z, path: "-" });
    }
    let scanned = 0;
    for (const m of sub.monsters) {
      if (scanned >= 12) break;
      if (!m.alive || m.realmId !== state.realm) continue;
      const dx = m.px - p.x, dz = m.py - p.z;
      if (dx * dx + dz * dz > 48 * 48) continue;
      scanned++;
      const cellKey = `${Math.floor(m.px)},${Math.floor(m.py)}`;
      const ring = pathRings.get(m.id) || [];
      if (ring[ring.length - 1] !== cellKey) { ring.push(cellKey); if (ring.length > 6) ring.shift(); pathRings.set(m.id, ring); }
      const mesh = monsterMeshes.get(m.id);
      if (!mesh) continue;
      const pos = mesh.position;
      if (![pos.x, pos.y, pos.z].every(Number.isFinite)) { anomaly("entity-nan", m, pos); continue; }
      if (Math.abs(pos.x) > 1024 || Math.abs(pos.z) > 1024 || pos.y < -32 || pos.y > 512) { anomaly("entity-bounds", m, pos); continue; }
      if (telemetryEntitySolid(blockAt, Math.floor(pos.x), Math.floor(pos.y), Math.floor(pos.z))) anomaly("entity-solid", m, pos);
    }
    sink.noteScan((performance.now() - start) * 1000);
  }

  function deathCause() {
    let best = null, bestD = 36;
    for (const m of sub.monsters) {
      if (!m.alive || m.realmId !== state.realm) continue;
      const d = (m.gx - state.pos.x) ** 2 + (m.gy - state.pos.z) ** 2;
      if (d < bestD) { bestD = d; best = m.kind; }
    }
    if (best) return best;
    return state.vel && state.vel.y < -6 ? "fall" : "unknown";
  }

  function poll() {
    tick++;
    if (typeof state === "undefined" || !state || !state.pos || typeof sub === "undefined") return;
    if (!booted) {
      booted = true;
      prevRealm = state.realm; perfRealm = state.realm;
      prevScore = totalScore(sub);
      sink.emit(sid, "session", { ee: shipEe(), loader, class: evClass(), num: publicNumber() ?? "-" });
    }
    const nowMs = performance.now();
    if (state.realm !== prevRealm) {
      flushPerf(prevRealm);
      sink.emit(sid, "realm", { from: prevRealm, to: state.realm });
      prevRealm = state.realm; perfRealm = state.realm;
    }
    if (nowMs - perfWindowStart > 60000) flushPerf(perfRealm);
    if (state.dead && !prevDead) {
      sink.emit(sid, "death", { realm: state.realm, x: state.pos.x, y: state.pos.y, z: state.pos.z, cause: deathCause() });
    }
    prevDead = !!state.dead;
    const score = totalScore(sub);
    if (prevScore !== null && score !== prevScore) sink.emit(sid, "collect", { realm: state.realm, score });
    prevScore = score;
    const link = state.riftLink;
    if (link && link.id !== prevLinkId) {
      sink.emit(sid, "tune", { realm: state.realm, code: (link.target && (link.target.realmId || link.target.code)) || "-" });
      prevLinkId = link.id; prevCrosses = link.crosses || 0;
    } else if (link && (link.crosses || 0) > prevCrosses) {
      sink.emit(sid, "cross", { realm: state.realm, ok: 1 });
      prevCrosses = link.crosses;
    }
    if (!lastPos || nowMs - lastPosT >= TELEMETRY_POS_MS) {
      const moved = !lastPos || Math.hypot(state.pos.x - lastPos.x, state.pos.z - lastPos.z) >= 2;
      if (moved) {
        sink.emit(sid, "pos", { realm: state.realm, x: state.pos.x, y: state.pos.y, z: state.pos.z });
        lastPos = { x: state.pos.x, z: state.pos.z }; lastPosT = nowMs;
      }
    }
    if (tick % 4 === 0) { try { scanAnomalies(); } catch (e) { /* a sick scan must never tax play */ } }
    if (tick % 30 === 0) sink.flush();
  }

  setInterval(poll, 500);
  window.addEventListener("error", (e) => sink.emit(sid, "error", { msg: telemetrySanitizeMsg(e.message || "error") }));
  window.addEventListener("unhandledrejection", (e) => sink.emit(sid, "error",
    { msg: telemetrySanitizeMsg((e.reason && e.reason.message) || "unhandledrejection") }));
  const finish = () => {
    if (summarySent) return;
    summarySent = true;
    flushPerf(prevRealm);
    const st = sink.stats();
    sink.emit(sid, "summary", { events: st.sent + st.queued, dropped: st.dropped,
      batches: st.batches, emit_us: st.emitUsMean, scan_us: st.scanUsMean, dur_s: st.durS });
    sink.flush();
  };
  window.addEventListener("pagehide", finish);
  document.addEventListener("visibilitychange", () => { if (document.visibilityState === "hidden") finish(); });
}

if (typeof window !== "undefined" && typeof document !== "undefined") telemetryBoot();
