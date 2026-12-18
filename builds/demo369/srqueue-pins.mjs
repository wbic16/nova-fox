// SR-QUEUE (EE 5413) -- pins PIN-SRQ-* for the speedrun-stream fix:
// one-shot stream events (split, run-finish) must not be fire-and-
// forget. Diagnosis EE 5408-5412: pristine Jenkins builds #20/#21/#23
// lost exactly split + run-finish (telemetry x11-15 present, repeating
// telemetry survives a transient not-ready socket; one-shots do not),
// while the instrumented build #22 passed 337/0 -- a timing race at
// the send instant: srSend dropped one-shots silently when
// sr.ws.readyState !== 1. The fix queues one-shots while the socket
// is not open and flushes them, in order, when it opens.
// The spans below are written HERE, never read from the tree under
// test; the tree supplies only its real srSend/srFlushOneShots bodies.
//   PIN-SRQ-1  queue: split + run-finish sent while readyState != 1
//              are queued, not dropped, and nothing is sent.
//   PIN-SRQ-2  witness discipline: telemetry (repeating) is NOT
//              queued -- a dead socket still never gates the run.
//   PIN-SRQ-3  flush: when the socket opens, queued one-shots are
//              sent in order and the queue empties.
//   PIN-SRQ-4  wiring: ws.onopen sends hello, then flushes the queue.
//   PIN-SRQ-G  guard (baseline-invariant): srSend still sends through
//              telemetryMessage inside a try, witness-only.
import { readFileSync } from "node:fs";

function loadSrq(g) {
  const a = g.indexOf("const SR_ONESHOT_TYPES");
  const b = g.indexOf("function srStreamConnect");
  if (a < 0 || b < 0 || b < a) return null;
  const prelude = `
    const sr = { ws: null, wsState: "closed" };
    const sent = [];
    function telemetryMessage(type, payload) { return JSON.stringify({ type, ...payload }); }
  `;
  try {
    return new Function(prelude + g.slice(a, b) + "\nreturn { srSend, srFlushOneShots, SR_ONESHOT_TYPES, sr, sent, pending: () => srPendingOneShots };")();
  } catch { return null; }
}
function fakeWs(rs) {
  return { readyState: rs, sent: [], send(m) { this.sent.push(m); } };
}

export async function runSrQueue(gameUrl) {
  let g = "";
  try { g = readFileSync(gameUrl, "utf8"); } catch { g = ""; }
  const pins = [];
  const P = (id, ok, note) => pins.push({ id, ok: !!ok, note: note || "" });

  {
    let ok = false, note = "sr queue code absent";
    const Q = loadSrq(g);
    if (Q) {
      Q.sr.ws = fakeWs(0);
      Q.srSend("split", { player: "fox", beat: "BEAT-barrow" });
      Q.srSend("run-finish", { player: "fox", finishMs: 1234 });
      const pend = Q.pending();
      ok = pend.length === 2 && pend[0].type === "split" && pend[1].type === "run-finish" && Q.sr.ws.sent.length === 0;
      note = `pending=${pend.map((m) => m.type).join(",")} sent=${Q.sr.ws.sent.length}`;
    }
    P("PIN-SRQ-1: split and run-finish sent while the socket is not open are queued in order, nothing sent", ok, note);
  }
  {
    let ok = false, note = "sr queue code absent";
    const Q = loadSrq(g);
    if (Q) {
      Q.sr.ws = fakeWs(0);
      Q.srSend("telemetry", { player: "fox", elapsedMs: 500 });
      Q.srSend("hello", { player: "fox" });
      ok = Q.pending().length === 0 && Q.sr.ws.sent.length === 0;
      note = `pending=${Q.pending().length} sent=${Q.sr.ws.sent.length}`;
    }
    P("PIN-SRQ-2: repeating telemetry is not queued -- the stream stays a witness, never a gate", ok, note);
  }
  {
    let ok = false, note = "sr queue code absent";
    const Q = loadSrq(g);
    if (Q) {
      Q.sr.ws = fakeWs(0);
      Q.srSend("split", { player: "fox", beat: "BEAT-barrow" });
      Q.srSend("run-finish", { player: "fox", finishMs: 1234 });
      Q.sr.ws.readyState = 1;
      Q.srFlushOneShots();
      const types = Q.sr.ws.sent.map((m) => JSON.parse(m).type);
      ok = types.join(",") === "split,run-finish" && Q.pending().length === 0;
      note = `flushed=${types.join(",")} pending=${Q.pending().length}`;
    }
    P("PIN-SRQ-3: on socket open the queued one-shots flush in order and the queue empties", ok, note);
  }
  {
    const onopen = /ws\.onopen = \(\) => \{[\s\S]{0,300}?srSend\("hello"[\s\S]{0,120}?srFlushOneShots\(\);/.test(g);
    P("PIN-SRQ-4: ws.onopen sends hello, then flushes queued one-shots", onopen, `onopenFlush=${onopen}`);
  }
  {
    const send = /function srSend\(type, payload = \{\}\) \{[\s\S]{0,500}?try \{ sr\.ws\.send\(telemetryMessage\(type, payload\)\); \} catch/.test(g);
    P("PIN-SRQ-G: guard -- srSend still sends via telemetryMessage inside a try (witness only)", send, `sendTry=${send}`);
  }
  return { pins };
}
