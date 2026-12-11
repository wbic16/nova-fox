// probe-trace-pins.mjs — PROBE-TRACE trace sampling (EE 3941) pins
// PIN-TRACE-1..2, per investigate-row17-probe-ee3940 §7.
// The producer item adds read-only trace sampling to nfWalkProbe
// ONLY (game3.js): it samples state.transit / state.rift.armed /
// the served tunnel's end against the ring every ~250 ms of probe
// ticks, records both progress frames at transit start and end,
// and prints ONE PROBE-TRACE line at exit. No game behaviour,
// transit logic, serving, or other function may change.
// PIN-TRACE-1 (FAIL on baseline): the trace block is present in
// nfWalkProbe and carries every §7 field.
// PIN-TRACE-2 (GUARD, passes on baseline too): the probe's
// behaviour surface is unchanged — same finish conditions, same
// key handling, same 24 s patience — and transitStep /
// beginTransit / riftStep keep their shipped conditions verbatim.

import { readFileSync } from "node:fs";

export async function probeTracePins(treeUrl) {
  const game = readFileSync(new URL("./game3.js", treeUrl), "utf8");
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note });
  const safe = (fn) => { try { return !!fn(); } catch { return false; } };
  const slice = (a, b) => {
    const i = game.indexOf(a), j = game.indexOf(b, i + a.length);
    return i >= 0 && j > i ? game.slice(i, j) : "";
  };
  const probe = slice("function nfWalkProbe(timeoutMs) {", "function nfWalkFailLine");

  pin("PIN-TRACE-1", safe(() => {
    if (!probe) return false;
    const need = ["PROBE-TRACE", "state.transit", "tunnelEndAt", "tunnelProgress",
      "approachProgress", "transitSeen=", "firstTransitTick=", "mouthOff=",
      "mouthAlong=", "armed=[", "transitStart={", "transitEnd=", "finalPos=",
      "walked=", "samples=", "nfPrint(trace)"];
    if (!need.every((s) => probe.includes(s))) return false;
    // exactly one trace print site in the whole file, inside the probe
    if (game.split("nfPrint(trace)").length - 1 !== 1) return false;
    if (game.split("PROBE-TRACE").length - 1 < 2) return false;
    // ~250 ms sampling gate present
    return probe.includes(">= 250");
  }), "nfWalkProbe carries the full PROBE-TRACE trace block: transit seen/tick, served end vs ring mouth offset + along-approach component, armed transitions, both progress frames at transit start/end, final pos + walked, ~250 ms sampling, exactly one trace line printed at exit");

  pin("PIN-TRACE-2", safe(() => {
    if (!probe) return false;
    const behaviour = [
      'const fwdCode = state.scheme === "AWEF" ? "KeyF" : "KeyW";',
      "keys.add(fwdCode);", "keys.delete(fwdCode);",
      "const crossed = state.realm !== startRealm ||",
      "const folded = !state.rift && !crossed;",
      "if (crossed || folded || state.dead || performance.now() - t0 > timeoutMs)",
      "if (nfCon.cancel) { finish({ cancelled: true }); return; }",
    ];
    if (!behaviour.every((s) => probe.includes(s))) return false;
    if (!game.includes("const NF_WALK_PROBE_MS = 24000;")) return false;
    const ts = slice("function transitStep(now, dt) {", "function disposeTransitMeshes");
    const bt = slice("function beginTransit() {", "function buildTransitMeshes");
    const rs = slice("function riftStep(now, dt) {", "function playChord");
    // NB: the guard must also pass on pristine demo368, whose
    // transitStep still carries the pre-fix either-frame abort —
    // so it pins only the condition fragments both trees share
    // verbatim, never either abort form.
    return ts.includes("p.along >= TUNNEL_LEN - 3") &&
      ts.includes("p.along < -2") &&
      ts.includes("Math.abs(p.lat) > 3") &&
      bt.includes("state.transit = { link, fromEnd, other, carried, tunnel, approach, t0: performance.now(), crossed: false };") &&
      rs.includes("if (dist2 > 4) r.armed = true;") &&
      rs.includes("if (dist2 < r.geo.disc * r.geo.disc && Math.abs(dy) < 2.4)");
  }), "GUARD: probe behaviour surface unchanged (forward key, finish conditions, cancel, 24 s patience) and transitStep/beginTransit/riftStep conditions stand verbatim — the trace reads state, it never writes it");

  pin("PIN-TRACE-3", safe(() => {
    // TRACE-VERDICT (EE 3945): the trace rides the leg verdict lines.
    if (!game.includes("function nfTraceSuffix(w)")) return false;
    if (!game.includes('String(w.trace).replace(/\\n/g, " ")')) return false;
    // helper definition + 3 nfWalkFailLine returns + 3 leg PASS prints +
    // the slope gates line (that leg's last printed line) = 8 occurrences
    if (game.split("nfTraceSuffix(w)").length - 1 < 8) return false;
    const fl = slice("function nfWalkFailLine(w, disc) {", "// S-2b (EE 1105)");
    if (!fl || fl.split("nfTraceSuffix(w)").length - 1 < 3) return false;
    const slope = slice("async function nfLegSlope() {", "async function nfRunAll()");
    const gi = slope.indexOf("the two gates, measured:");
    if (gi < 0 || !slope.slice(gi).includes("nfTraceSuffix(w)")) return false;
    return true;
  }), "EE 3945 named change: nfTraceSuffix appends w.trace (newlines flattened) to every leg verdict print \u2014 all three nfWalkFailLine returns, the straight/veer/slope PASS prints, and the slope gates line (that leg's last printed line) \u2014 so the harness's last-line detail carries the PROBE-TRACE");

  return { pins, failed: pins.filter((p) => !p.ok).map((p) => p.id) };
}
