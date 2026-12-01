// Nova Fox GG-S1 — the greeter/guide joint-session proof (EE 1635).
// Two real browser clients meet in one realm room served by the hub
// gateway instance (mp1-gw, :18962) through a local https stand-in on
// 127.0.0.23 — the probe-mp pattern. Every assertion is read from a
// CLIENT's own state (NOVA_FOX3.mpState) — never the server log.
//   G = the greeter (token a). N = the newcomer (token b).
// Legs: join observed -> approach -> named pulse welcome -> the
// Arrival dance (movement v1) -> guided walk at the protocol's pace
// -> arrival dance. Trace: JSONL, one object per event/sample.
// Modes: --standin (serve + splice, stays up) | --run (the session)
import { spawn, execFileSync } from "node:child_process";
import { existsSync, mkdtempSync, readFileSync, writeFileSync, appendFileSync } from "node:fs";
import { createServer as createHttps } from "node:https";
import { request as httpRequest } from "node:http";
import { connect as netConnect } from "node:net";
import { tmpdir } from "node:os";
import { dirname, extname, join, normalize } from "node:path";
import { createHash } from "node:crypto";

const CHROME = process.env.NF_CHROME ||
  "/home/wbic16/.cache/ms-playwright/chromium-1255/chrome-linux64/chrome";
const HOUSE = "127.0.0.23";
const GW_PORT = 18962;
const TREE = process.env.NF_TREE;
const TRACE = process.env.NF_TRACE || "/home/wbic16/greeter-session-trace.jsonl";
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
async function until(fn, ms, step = 250) {
  const t0 = Date.now();
  while (Date.now() - t0 < ms) {
    const v = await fn();
    if (v) return v;
    await sleep(step);
  }
  return null;
}
const t0 = Date.now();
function trace(ev, data = {}) {
  const line = JSON.stringify({ t: Date.now() - t0, ev, ...data });
  appendFileSync(TRACE, line + "\n");
  console.log(line);
}

// ---------------- the stand-in (sudo; binds 443 on HOUSE) ----------------
if (process.argv.includes("--standin")) {
  if (!TREE) { console.error("NF_TREE required"); process.exit(1); }
  const certDir = mkdtempSync(join(tmpdir(), "greeter-cert-"));
  execFileSync("openssl", ["req", "-x509", "-newkey", "rsa:2048",
    "-keyout", join(certDir, "k.pem"), "-out", join(certDir, "c.pem"),
    "-days", "2", "-nodes", "-subj", "/CN=phext.tech"], { stdio: "ignore" });
  const creds = { key: readFileSync(join(certDir, "k.pem")),
                  cert: readFileSync(join(certDir, "c.pem")) };
  const MIME = { ".html": "text/html", ".js": "text/javascript",
    ".mjs": "text/javascript", ".json": "application/json",
    ".gz": "application/gzip", ".png": "image/png", ".jpg": "image/jpeg",
    ".mp3": "audio/mpeg", ".ogg": "audio/ogg", ".wav": "audio/wav",
    ".wasm": "application/wasm", ".css": "text/css",
    ".phext": "text/plain", ".md": "text/plain" };
  const srv = createHttps(creds, (req, res) => {
    const host = String(req.headers.host || "");
    if (host.startsWith("fox.phext.io")) {
      let p = decodeURIComponent(new URL(req.url, "https://x").pathname);
      if (p === "/") p = "/index.html";
      const file = normalize(join(TREE, p));
      if (!file.startsWith(normalize(TREE)) || !existsSync(file)) {
        res.writeHead(404); res.end("nf"); return;
      }
      res.writeHead(200, { "content-type":
        MIME[extname(file)] || "application/octet-stream" });
      res.end(readFileSync(file));
      return;
    }
    // phext.tech -> the hub gateway instance
    const up = httpRequest({ host: "127.0.0.1", port: GW_PORT,
      path: req.url, method: req.method,
      headers: { ...req.headers, host: `127.0.0.1:${GW_PORT}` } }, (back) => {
      res.writeHead(back.statusCode || 502, back.headers);
      back.pipe(res);
    });
    up.on("error", () => { res.writeHead(502); res.end("gw down"); });
    req.pipe(up);
  });
  srv.on("upgrade", (req, socket, head) => {
    const back = netConnect({ host: "127.0.0.1", port: GW_PORT,
      localAddress: HOUSE }, () => {
      back.write(`GET ${req.url} HTTP/1.1\r\n` +
        Object.entries(req.headers).map(([k, v]) => `${k}: ${v}`).join("\r\n") +
        "\r\n\r\n");
      if (head && head.length) back.write(head);
      back.pipe(socket); socket.pipe(back);
    });
    back.on("error", () => socket.destroy());
    socket.on("error", () => back.destroy());
  });
  srv.listen(443, HOUSE, () =>
    console.log(`greeter stand-in up on ${HOUSE}:443 tree=${TREE} gw=:${GW_PORT}`));
} else if (process.argv.includes("--run")) {
  // ---------------- the Fox driver (probe-mp's shape) ----------------
  const TOKENS = JSON.parse(readFileSync(
    "/home/wbic16/mp1-gw/test-tokens.json", "utf8"));
  let nextPort = 9700;
  class Fox {
    constructor(token, name) {
      this.port = nextPort++; this.token = token; this.name = name;
      this.msgId = 0; this.pending = new Map(); this.errors = [];
      this.flip = { f: false, s: false }; // steering sign calibration
    }
    async boot(url) {
      let lastErr = null;
      for (let attempt = 1; attempt <= 3; attempt++) {
        try { await this._bootOnce(url); return; }
        catch (e) {
          lastErr = e;
          try { this.chrome.kill("SIGKILL"); } catch (e2) {}
          await sleep(1500);
        }
      }
      throw lastErr;
    }
    async _bootOnce(url) {
      try {
        const r = await fetch(`http://127.0.0.1:${this.port}/json/list`);
        if (r.ok) throw new Error(`fox ${this.name}: CDP port held`);
      } catch (e) {
        if (String(e.message).includes("CDP port held")) throw e;
      }
      const profile = mkdtempSync(join(tmpdir(), "greeter-fox-"));
      const args = [
        "--headless=new", "--no-sandbox", "--disable-dev-shm-usage",
        "--enable-unsafe-swiftshader", "--use-angle=swiftshader",
        "--autoplay-policy=no-user-gesture-required",
        "--ignore-certificate-errors",
        `--host-resolver-rules=MAP fox.phext.io ${HOUSE}, MAP phext.tech ${HOUSE}`,
      ];
      const POLICY = process.env.NF_POLICY ||
        "/var/lib/hatch-browser/rootfs-base/usr/share/hatch/chromium/webgl-allowed-domains.txt";
      if (existsSync(POLICY)) {
        args.push(`--hatch-webgl-allowed-domains-file=${POLICY}`,
          `--hatch-webgl-allowed-domains-sha256=${createHash("sha256").update(readFileSync(POLICY)).digest("hex")}`);
      }
      args.push(`--remote-debugging-port=${this.port}`,
        `--user-data-dir=${profile}`, "about:blank");
      this.chrome = spawn(CHROME, args, { stdio: ["ignore", "ignore", "pipe"] });
      this.chrome.stderr.on("data", () => {});
      let wsUrl = null;
      for (let i = 0; i < 50 && !wsUrl; i++) {
        try {
          const list = await (await fetch(`http://127.0.0.1:${this.port}/json/list`)).json();
          const page = list.find((t) => t.type === "page");
          if (page) wsUrl = page.webSocketDebuggerUrl;
        } catch (e) {}
        if (!wsUrl) await sleep(200);
      }
      if (!wsUrl) throw new Error(`fox ${this.name}: devtools never came up`);
      this.ws = new WebSocket(wsUrl);
      await new Promise((res, rej) => { this.ws.onopen = res; this.ws.onerror = rej; });
      this.ws.onmessage = (e) => {
        const m = JSON.parse(e.data);
        if (m.id && this.pending.has(m.id)) {
          const p = this.pending.get(m.id);
          this.pending.delete(m.id); p(m.result);
        }
        if (m.method === "Runtime.exceptionThrown") {
          this.errors.push(m.params?.exceptionDetails?.exception?.description ||
            m.params?.exceptionDetails?.text || "exception");
        }
      };
      await this.send("Runtime.enable");
      await this.send("Page.enable");
      await this.send("Page.addScriptToEvaluateOnNewDocument", {
        source: `localStorage.setItem("nova-phox-token", ${JSON.stringify(JSON.stringify(this.token))});
                 localStorage.setItem("nova-phox-name", ${JSON.stringify(JSON.stringify(this.name))});
                 localStorage.setItem("nf.scheme", "wasd");`,
      });
      await this.send("Page.navigate", { url });
      const booted = await until(async () =>
        (await this.eval("typeof window.NOVA_FOX3 === 'object' && !!window.NOVA_FOX3")) || null,
        90000, 500);
      if (!booted) throw new Error(`fox ${this.name}: the game never booted` +
        (this.errors.length ? ` (page: ${this.errors[this.errors.length - 1].slice(0, 160)})` : ""));
      await this.send("Input.dispatchMouseEvent",
        { type: "mousePressed", x: 480, y: 320, button: "left", clickCount: 1 });
      await this.send("Input.dispatchMouseEvent",
        { type: "mouseReleased", x: 480, y: 320, button: "left", clickCount: 1 });
      await sleep(600);
    }
    send(method, params = {}) {
      return new Promise((resolve, reject) => {
        const id = ++this.msgId;
        const timer = setTimeout(() => {
          this.pending.delete(id);
          reject(new Error(`CDP timeout: ${method}`));
        }, 30000);
        this.pending.set(id, (v) => { clearTimeout(timer); resolve(v); });
        this.ws.send(JSON.stringify({ id, method, params }));
      });
    }
    async eval(expression) {
      const r = await this.send("Runtime.evaluate",
        { expression, returnByValue: true, awaitPromise: true });
      if (!r || !r.result) throw new Error("no result for: " + expression.slice(0, 60));
      if (r.exceptionDetails) throw new Error("page exception: " +
        (r.exceptionDetails.exception?.description || r.exceptionDetails.text));
      return r.result.value;
    }
    async key(code, down) {
      await this.send("Input.dispatchKeyEvent", {
        type: down ? "keyDown" : "keyUp",
        key: code === "Space" ? " " : code.replace(/^Key/, "").toLowerCase(),
        code, text: code.length === 1 ? code : "",
      });
    }
    async hold(code, ms) { await this.key(code, true); await sleep(ms); await this.key(code, false); }
    mp() { return this.eval("NOVA_FOX3.mpState()"); }
    async selfPos() {
      return this.eval("({x: NOVA_FOX3.state.pos.x, y: NOVA_FOX3.state.pos.y, z: NOVA_FOX3.state.pos.z, yaw: NOVA_FOX3.state.yaw})");
    }
    async kill() { try { this.chrome.kill("SIGKILL"); } catch (e) {} await sleep(300); }
  }

  const dist = (a, b) => Math.hypot(a.x - b.x, a.z - b.z);
  // Greedy steering with fixed yaw: decompose the error into the
  // fox's forward/strafe axes; calibrate each axis' sign once by
  // watching which way the distance moves.
  async function driveTo(fox, target, stopAt = 1.5, timeoutMs = 45000, pace = null) {
    const t0 = Date.now();
    let lastDist = Infinity, stall = 0;
    while (Date.now() - t0 < timeoutMs) {
      const me = await fox.selfPos();
      const d = dist(me, target);
      if (d <= stopAt) return { ok: true, d, ms: Date.now() - t0 };
      if (pace) { const s = await pace(); if (s === "wait") { await sleep(400); continue; } }
      const fx = -Math.sin(me.yaw), fz = -Math.cos(me.yaw);
      const rx = Math.cos(me.yaw), rz = -Math.sin(me.yaw);
      const ex = target.x - me.x, ez = target.z - me.z;
      const ef = ex * fx + ez * fz, er = ex * rx + ez * rz;
      const useF = Math.abs(ef) >= Math.abs(er);
      let code = useF ? (ef >= 0 ? "KeyW" : "KeyS") : (er >= 0 ? "KeyD" : "KeyA");
      if (useF && fox.flip.f) code = code === "KeyW" ? "KeyS" : "KeyW";
      if (!useF && fox.flip.s) code = code === "KeyD" ? "KeyA" : "KeyD";
      await fox.hold(code, 350);
      const after = dist(await fox.selfPos(), target);
      if (after > lastDist + 0.05) {
        stall++;
        if (stall >= 2) { // the axis sign was wrong: flip and remember
          if (useF) fox.flip.f = !fox.flip.f; else fox.flip.s = !fox.flip.s;
          stall = 0;
        }
      } else stall = 0;
      lastDist = after;
    }
    const me = await fox.selfPos();
    return { ok: false, d: dist(me, target), ms: Date.now() - t0 };
  }

  async function arrivalDance(fox, witness, label, dancerPrefix) {
    // The Arrival dance, movement v1: hop, hop, a turning circle
    // walked (four quarter legs), hop, hop. The witness samples the
    // dancer's remote position throughout.
    const samples = [];
    const sampler = (async () => {
      const end = Date.now() + 5200;
      while (Date.now() < end) {
        try {
          const mp = await witness.mp();
          const r = mp.remotes.find((x) => x.name &&
            x.name.startsWith(dancerPrefix)) || mp.remotes[0];
          if (r && r.p) samples.push({ t: Date.now() - t0,
            p: r.p.map((v) => Math.round(v * 100) / 100) });
        } catch (e) {}
        await sleep(200);
      }
    })();
    await fox.hold("Space", 130); await sleep(250);
    await fox.hold("Space", 130); await sleep(250);
    for (const code of ["KeyW", "KeyD", "KeyS", "KeyA"]) await fox.hold(code, 620);
    await fox.hold("Space", 130); await sleep(250);
    await fox.hold("Space", 130);
    await sampler;
    trace("dance", { label, samples: samples.length,
      trace: samples.map((s) => s.p) });
    const ys = samples.map((s) => s.p[1]);
    const yBase = Math.min(...ys);
    const hops = ys.filter((y) => y > yBase + 0.4).length;
    const distinct = new Set(samples.map((s) => `${s.p[0].toFixed(1)},${s.p[2].toFixed(1)}`)).size;
    return { samples: samples.length, hops, distinct,
      ok: samples.length >= 10 && hops >= 2 && distinct >= 4 };
  }

  // ---------------- the session ----------------
  writeFileSync(TRACE, "");
  let pass = 0, fail = 0;
  const check = (name, ok, extra = "") => {
    ok ? pass++ : fail++;
    trace("check", { name, ok, extra });
  };
  const G = new Fox(TOKENS.a, "greeter-a");
  const N = new Fox(TOKENS.b, "newcomer-b");
  try {
    await G.boot("https://fox.phext.io/");
    const gConn = await until(async () => {
      const m = await G.mp(); return m.connected ? m : null;
    }, 45000);
    check("greeter connected to the room", !!gConn,
      gConn ? `id=${gConn.id}` : "no connect");
    trace("greeter-ready", { self: gConn.self.p, remotes: gConn.remotes.length });
    // step off spawn so the approach has distance
    await G.hold("KeyW", 900);

    await N.boot("https://fox.phext.io/");
    const joinSeen = await until(async () => {
      const m = await G.mp();
      const r = m.remotes[0];
      return r ? { m, r } : null;
    }, 45000);
    check("GG-1: greeter observed the join in mpState", !!joinSeen,
      joinSeen ? `joiner=${joinSeen.r.name} at ${JSON.stringify(joinSeen.r.p)}` : "never appeared");
    trace("join-observed", { joiner: joinSeen.r.name, p: joinSeen.r.p });

    // the newcomer wanders clear of Arrival's ward (isWarded:
    // until the first jump lands, the intro window, and a radius
    // around Arrival). Measured in the diag runs: still warded
    // ~30 cells out along the walk ray even after jumping; clear
    // by ~55. A hurt attempted while warded is a no-op, so the
    // loop probes with the real hurt until it lands.
    let nPos = await N.selfPos();
    let hurt = 20;
    for (let i = 0; i < 8 && hurt >= 20; i++) {
      await N.hold("KeyW", 2000);
      if (i === 0) { await N.hold("Space", 200); await sleep(1000); }
      hurt = await N.eval("NOVA_FOX3.mpHurt(4)");
      nPos = await N.selfPos();
      trace("ward-probe", { i, hurt,
        fjd: await N.eval("NOVA_FOX3.state.firstJumpDone"),
        intro: await N.eval("NOVA_FOX3.state.introUntil"),
        now: await N.eval("performance.now()"),
        p: nPos });
    }
    trace("newcomer-out", { p: nPos, hpAfterHurt: hurt });
    check("setup: the hurt landed clear of the ward", hurt < 20,
      `hp=${hurt} at (${nPos.x.toFixed(1)}, ${nPos.z.toFixed(1)})`);

    // GG-3.1: the greeter paths to the joiner, stops at ~3 cells
    const nRemote = (await G.mp()).remotes.find((x) => x.name === joinSeen.r.name);
    const approach = await driveTo(G, { x: nRemote.p[0], z: nRemote.p[2] }, 3.0, 60000);
    const gMp = await G.mp();
    const nSeen = gMp.remotes.find((x) => x.name === joinSeen.r.name);
    const sep = nSeen ? Math.hypot(
      gMp.self.p[0] - nSeen.p[0], gMp.self.p[2] - nSeen.p[2]) : -1;
    check("GG-3: greeter pathed to the joiner (stop ~3 cells)",
      approach.ok && sep >= 1.5 && sep <= 5.5, `sep=${sep.toFixed(2)}`);

    // GG-3.2: the pulse — the named hello
    await G.eval("NOVA_FOX3.mpPulse()");
    const healed = await until(async () => {
      const m = await N.mp();
      return m.lastHeal ? m.lastHeal : null;
    }, 15000);
    check("GG-3: the newcomer's client named the greeter's pulse",
      !!healed && String(healed.from).toLowerCase().includes("testfox-a"),
      healed ? `from=${healed.from} amount=${healed.amount}` : "no heal recorded");

    // GG-3.3: the Arrival dance, witnessed by the newcomer
    const dance1 = await arrivalDance(G, N, "welcome", "test-fox-a");
    check("GG-3: the Arrival dance read on the newcomer's screen",
      dance1.ok, `samples=${dance1.samples} hops=${dance1.hops} distinct=${dance1.distinct}`);

    // GG-4: guiding — G leads ~12 cells east, N follows G's fox
    const gPos = await G.selfPos();
    const waypoint = { x: gPos.x + 12, z: gPos.z };
    trace("guide-start", { waypoint });
    let arrived = false;
    const guideT0 = Date.now();
    const follow = (async () => {
      while (Date.now() - guideT0 < 90000) {
        const m = await N.mp();
        const g = m.remotes.find((x) => x.name &&
          x.name.startsWith("test-fox-a")) || m.remotes[0];
        if (g && g.p) {
          const d = Math.hypot(g.p[0] - waypoint.x, g.p[2] - waypoint.z);
          if (d <= 2.0) break;
          await driveTo(N, { x: g.p[0], z: g.p[2] }, 2.5, 12000);
        }
        await sleep(300);
      }
    })();
    const lead = await driveTo(G, waypoint, 1.5, 90000, async () => {
      const m = await G.mp();
      const n = m.remotes.find((x) => x.name === joinSeen.r.name);
      if (!n || !n.p) return "go";
      const s = Math.hypot(m.self.p[0] - n.p[0], m.self.p[2] - n.p[2]);
      return s > 8 ? "wait" : "go"; // GG-4: separation > 8 -> wait
    });
    await follow;
    // settle: the guide waits at the waypoint (GG-4's own rule)
    // while the newcomer walks the last cells in — run 1 stopped
    // the newcomer 5.74 short by chasing the guide's stale
    // remote position instead of the waypoint itself.
    const settle = await driveTo(N, waypoint, 3.0, 30000);
    trace("guide-settle", { ok: settle.ok, d: settle.d });
    const nEnd = await N.selfPos();
    const gEnd = await G.selfPos();
    arrived = lead.ok && dist(nEnd, waypoint) <= 4.5;
    check("GG-4: the guide led and the newcomer arrived at the waypoint",
      arrived, `guide d=${lead.d.toFixed(2)} newcomer d=${dist(nEnd, waypoint).toFixed(2)}`);

    // GG-5: the arrival dance
    const dance2 = await arrivalDance(G, N, "arrival", "test-fox-a");
    check("GG-5: the arrival dance read on the newcomer's screen",
      dance2.ok, `samples=${dance2.samples} hops=${dance2.hops} distinct=${dance2.distinct}`);

    trace("session-end", { pass, fail, gEnd, nEnd });
  } catch (e) {
    trace("session-error", { error: String(e && e.message || e) });
    fail++;
  } finally {
    await G.kill(); await N.kill();
  }
  console.log(`GREETER SESSION: ${pass} passed, ${fail} failed`);
  process.exit(fail ? 1 : 0);
}
