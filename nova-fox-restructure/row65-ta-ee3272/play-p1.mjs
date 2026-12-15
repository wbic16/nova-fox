import { spawn } from "node:child_process";
import { writeFileSync } from "node:fs";
const HOME = process.env.HOME, SP = process.argv[2], PORT = 18791;
const CHROME = `${HOME}/.cache/ms-playwright/chromium-1248/chrome-linux64/chrome`;
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const proc = spawn("node", [`${HOME}/nova-fox-mcp/server.mjs`, "--http", String(PORT)], { stdio: ["ignore", "ignore", "inherit"], env: { ...process.env, NF_CHROME: CHROME, NF_SHOTS: `${SP}/shots` } });
let id = 0; const trace = [];
const rpc = async (method, params) => { const r = await fetch(`http://127.0.0.1:${PORT}/rpc`, { method: "POST", headers: { "content-type": "application/json" }, body: JSON.stringify({ jsonrpc: "2.0", id: ++id, method, params }) }); return r.json(); };
const call = async (name, args = {}) => { const m = await rpc("tools/call", { name, arguments: args }); let v; try { v = JSON.parse(m.result.content[0].text); } catch { v = m.error || m.result; } trace.push({ name, args, v }); return v; };
for (let i = 0; i < 50; i++) { try { await fetch(`http://127.0.0.1:${PORT}/rpc`, { method: "POST", body: "{}" }); break; } catch { await sleep(200); } }
await rpc("initialize", { protocolVersion: "2024-11-05", capabilities: {}, clientInfo: { name: "claude-ashfall-haven-row65", version: "1" } });
try {
  for (const tree of (process.argv[3] || "demo356").split(",")) {
    const b = await call("nf_boot", { target: `${HOME}/nf-row65/builds/${tree}` });
    console.log(tree, "BOOT", b.stamp, b.realm, JSON.stringify(b.pos), "toast:", b.toast);
    await call("nf_begin"); await sleep(2500);
    console.log(tree, "DISMISS", JSON.stringify((await call("nf_click", { x: 564, y: 497 })).state.guide).slice(0, 160)); await sleep(800);
    const mv = await call("nf_move_to", { x: 12.5, z: 4.5, timeoutMs: 8000 }); console.log(tree, "MOVE", JSON.stringify(mv).slice(0, 200));
    await call("nf_face", { x: 16.5, z: 0.5 }); await sleep(500);
    for (let k = 0; k < 3; k++) { const l = await call("nf_look", { dx: 0, dy: 140 }); console.log(tree, "LOOK pitch", l.pitch ?? JSON.stringify(l).slice(0, 160)); await sleep(400); }
    await sleep(1500);
    for (const k of [0, 1, 2]) { console.log(tree, "SHOT", JSON.stringify(await call("nf_screenshot", { name: `r65-${tree}-down-${k}` })).slice(0, 200)); await sleep(4000); }
    const s2 = await call("nf_state");
    console.log(tree, "STATE pitch", s2.pitch, "pos", JSON.stringify(s2.pos), "DIAG", JSON.stringify(s2.diag));
    await call("nf_close");
  }
} finally { writeFileSync(`${SP}/play/trace-p1.json`, JSON.stringify(trace, null, 1)); try { await call("nf_close"); } catch {} proc.kill(); }
