// MP-1 raw websocket smoke: two clients against the hub gateway
// instance — hello/echo, join, state relay (never to the sender),
// pulse relay, part on disconnect, and a bad token refused.
import { readFileSync } from "node:fs";
const toks = JSON.parse(readFileSync("/home/wbic16/mp1-gw/test-tokens.json", "utf8"));
const URL = "ws://127.0.0.1:18962/api/v2/mp";
let pass = 0, fail = 0;
const check = (n, c, x = "") => { c ? pass++ : fail++; console.log(`  ${c ? "ok " : "FAIL"}  ${n} ${x}`); };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

function client(name) {
  const ws = new WebSocket(URL);
  const got = [];
  ws.onmessage = (e) => got.push(JSON.parse(e.data));
  return { name, ws, got,
    send: (o) => ws.send(JSON.stringify(o)),
    waitFor: async (pred, ms = 3000) => {
      const t0 = Date.now();
      while (Date.now() - t0 < ms) {
        const hit = got.find(pred);
        if (hit) return hit;
        await sleep(25);
      }
      return null;
    } };
}
const open = (c) => new Promise((res, rej) => { c.ws.onopen = res; c.ws.onerror = rej; });

const A = client("A"), B = client("B");
await Promise.all([open(A), open(B)]);
A.send({ t: "hello", token: toks.a, realm: "nova" });
const wa = await A.waitFor((m) => m.t === "welcome");
check("A welcomed, alone in the room", wa && wa.roster.length === 0, JSON.stringify(wa));
B.send({ t: "hello", token: toks.b, realm: "nova" });
const wb = await B.waitFor((m) => m.t === "welcome");
check("B's echo names A", wb && wb.roster.length === 1 && wb.roster[0].id === "test-fox-a-mp1", JSON.stringify(wb));
const join = await A.waitFor((m) => m.t === "join" && m.id === "test-fox-b-mp1");
check("A hears B join", !!join, JSON.stringify(join));
A.send({ t: "s", seq: 1, p: [10, 5, 10], h: 1.5, a: "" });
const st = await B.waitFor((m) => m.t === "s" && m.id === "test-fox-a-mp1");
check("B receives A's state, stamped with A's id", st && st.p[0] === 10 && st.h === 1.5, JSON.stringify(st));
await sleep(250);
check("A never receives its own state", !A.got.some((m) => m.t === "s"));
A.send({ t: "pulse", p: [10, 5, 10] });
const pu = await B.waitFor((m) => m.t === "pulse" && m.id === "test-fox-a-mp1");
check("B receives A's pulse, with A's name", pu && pu.name === "TESTFOX-A-MP1", JSON.stringify(pu));
B.send({ t: "room", realm: "ashfall" });
const wb2 = await B.waitFor((m) => m.t === "welcome" && m.roster !== undefined && m.id === "test-fox-b-mp1", 3000);
check("B moves realms and gets a fresh echo", !!wb2);
const part = await A.waitFor((m) => m.t === "part" && m.id === "test-fox-b-mp1");
check("A hears B part the room", !!part);
B.ws.close();
A.ws.close();
await sleep(200);

// a bad token is refused (the server closes with 4401)
const bad = new WebSocket(URL);
let badCode = null;
bad.onopen = () => bad.send(JSON.stringify({ t: "hello", token: "npt1.forged.nope", realm: "nova" }));
bad.onclose = (e) => { badCode = e.code; };
await sleep(1200);
check("a forged token is refused at the hello (4401)", badCode === 4401, `code=${badCode}`);
console.log(`\n${pass} passed, ${fail} failed`);
process.exit(fail ? 1 : 0);
