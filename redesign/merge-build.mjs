// Nova Fox redesign - merge EQUIVALENCE CHECK (demoted from builder).
// Copyright (c) Phext, Inc.
//
// This file used to be a second merge builder. It was broken on the real
// phext - it split on bytes 0x02-0x06, which are not phext breaks, and
// threw scroll_count mismatch on the real artifact - it carried no hash
// pin, took its repo path from the NF_REPO environment variable, and its
// output format diverged from the Python builder's (flat scroll labels,
// different manifest keys). Panel fix F3: merge-build.py is the ONE
// canonical builder. This file survives as an independent second
// implementation of the same merge: it explodes the phext with the real
// phext breaks (the level-ordered state machine over 0x01, 0x1F, 0x1E,
// 0x1D, 0x1C, 0x1A, 0x19, 0x18, 0x17), rebuilds the monolith in the
// canonical format in memory, and fails unless its SHA-256 matches
// dist/nova-fox-merged.js exactly. It writes nothing. Run it after
// merge-build.py; unit-gate.sh runs it as a gate leg.
//
// The filename is retained deliberately: complexity-gate.py's M9 census
// lists redesign/merge-build.mjs by name. Renaming it requires updating
// that list in the same act.
import { readFileSync } from "node:fs";
import { createHash } from "node:crypto";
import { fileURLToPath } from "node:url";
import { dirname, join } from "node:path";

const HERE = dirname(fileURLToPath(import.meta.url));
const REPO = join(HERE, "..");
const sha256 = (b) => createHash("sha256").update(b).digest("hex");
const fail = (msg) => { console.error("FAIL merge equivalence: " + msg); process.exit(1); };

function readPin() {
  const pin = {};
  for (const raw of readFileSync(join(HERE, "phext.pin"), "utf8").split("\n")) {
    const line = raw.trim();
    if (line && !line.startsWith("#")) {
      const i = line.indexOf("=");
      pin[line.slice(0, i).trim()] = line.slice(i + 1).trim();
    }
  }
  return pin;
}

// Phext explode: the coordinate state machine, byte-exact. Each break
// byte closes the current scroll at the current coordinate, increments
// its own dimension, and resets every lower dimension to 1.
const LEVEL = [0x01, 0x1f, 0x1e, 0x1d, 0x1c, 0x1a, 0x19, 0x18, 0x17];
const lvlOf = new Map(LEVEL.map((b, i) => [b, i]));
function explode(buf) {
  const scrolls = new Map();
  const coord = [1, 1, 1, 1, 1, 1, 1, 1, 1];
  let cur = [];
  const flush = () => { scrolls.set(coord.join(","), Buffer.from(cur)); cur = []; };
  for (const b of buf) {
    const lvl = lvlOf.get(b);
    if (lvl !== undefined) {
      flush();
      coord[lvl] += 1;
      for (let j = lvl + 1; j < 9; j++) coord[j] = 1;
    } else {
      cur.push(b);
    }
  }
  flush();
  return scrolls;
}
const keyOf = (k) => k.split(",").map(Number);
const cmpCoord = (a, b) => {
  const ka = keyOf(a), kb = keyOf(b);
  for (let i = 0; i < 9; i++) if (ka[i] !== kb[i]) return ka[i] - kb[i];
  return 0;
};
const isData = (c) =>
  c[8] === 2 || c[8] === 3 || c.every((x) => x === 1);
const esc = (txt) => {
  let out = "";
  for (const ch of txt) {
    const o = ch.codePointAt(0);
    if (ch === '"') out += '\\"';
    else if (ch === "\\") out += "\\\\";
    else if (ch === "\n") out += "\\n";
    else if (ch === "\r") out += "\\r";
    else if (ch === "\t") out += "\\t";
    else if (o < 0x20 || o === 0x2028 || o === 0x2029)
      out += "\\u" + o.toString(16).padStart(4, "0");
    else out += ch;
  }
  return out;
};
const cstr = (c) =>
  `${c[0]}.${c[1]}.${c[2]}/${c[3]}.${c[4]}.${c[5]}/${c[6]}.${c[7]}.${c[8]}`;

const pin = readPin();
const blob = readFileSync(join(REPO, "nova-fox.phext"));
const sha = sha256(blob);
if (sha !== pin.sha256) fail(`phext sha256 != phext.pin: ${sha}`);
if (blob.length !== Number(pin.bytes)) fail(`phext bytes != phext.pin: ${blob.length}`);

const nonempty = [...explode(blob).entries()]
  .filter(([, v]) => v.length > 0)
  .sort((a, b) => cmpCoord(a[0], b[0]));

// Kernel queues with export keywords stripped, replicating the canonical
// builder's line handling (split lines, drop the trailing empty piece,
// strip a leading "export " per line, join with \n).
const queuesRaw = readFileSync(join(HERE, "kernel-1.8-queues.mjs"), "utf8");
const qlines = queuesRaw.split("\n");
if (queuesRaw.endsWith("\n")) qlines.pop();
const qmod = qlines.map((l) => (l.startsWith("export ") ? l.slice(7) : l)).join("\n");

const header =
  "// Nova Fox — merged redesign monolith (stage 6 merge-for-shipment)\n" +
  "// Copyright (c) Phext, Inc.\n" +
  `// Source phext SHA-256: ${sha}\n` +
  `// Scrolls: ${nonempty.length} in 9D coordinate order\n` +
  "// === Kernel 1.8 Queues (four-lane routing, stage 4) ===\n";
const chunks = [
  Buffer.from(header, "utf8"),
  Buffer.from(qmod, "utf8"),
  Buffer.from("\nconst __NF_DATA__ = {};\n", "utf8"),
  Buffer.from("\n// === Components (nova-fox.phext, coordinate order) ===\n", "utf8"),
];
for (const [k, v] of nonempty) {
  const c = keyOf(k);
  if (isData(c)) {
    chunks.push(Buffer.from(`\n// --- ${cstr(c)} data ---\n__NF_DATA__["${cstr(c)}"] = "${esc(v.toString("utf8"))}";`, "utf8"));
  } else {
    chunks.push(Buffer.from(`\n// --- ${cstr(c)} ---\n`, "utf8"), v);
  }
}
const mine = Buffer.concat(chunks);
const canonical = readFileSync(join(HERE, "dist", "nova-fox-merged.js"));
const mineSha = sha256(mine), canonSha = sha256(canonical);
if (mineSha !== canonSha) {
  let at = -1;
  const n = Math.min(mine.length, canonical.length);
  for (let i = 0; i < n; i++) if (mine[i] !== canonical[i]) { at = i; break; }
  if (at < 0) at = n;
  fail(`independent JS rebuild diverges from canonical monolith\n` +
       `  rebuild:   ${mineSha} (${mine.length} bytes)\n` +
       `  canonical: ${canonSha} (${canonical.length} bytes)\n` +
       `  first differing byte: ${at}`);
}
console.log(`PASS merge equivalence: independent JS rebuild == canonical monolith ${canonSha} (${canonical.length} bytes, ${nonempty.length} scrolls)`);
