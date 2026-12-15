// PORT-MRELEASE (EE 4877) — the M-key release pins, PIN-MREL-*.
// Will (EE 3046, verbatim): "bringing up the realm list with m should
// release the mouse." These pins execute the tree's REAL toggleRealms
// and its REAL pointerlockchange handler (extracted from game3.js and
// run against lock mocks; no browser). runMRelease(gameUrl) returns
// { pins: [{ id, ok, note }] }. Run against a pristine tree, the leg
// pins (1-3) FAIL by name and the guard (G) PASSES.
import { readFileSync } from "node:fs";

function slice(src, from, to) {
  const i = src.indexOf(from);
  if (i < 0) return null;
  const j = src.indexOf(to, i + from.length);
  return j < 0 ? null : src.slice(i, j + to.length);
}

// A tiny DOM: every id gets its own element with a style.display.
function makeDom() {
  const els = new Map();
  return (id) => {
    if (!els.has(id)) els.set(id, { style: { display: "none" }, textContent: "", innerHTML: "" });
    return els.get(id);
  };
}

// The list's toggle, live: the tree's own toggleRealms (plus the
// PORT-MRELEASE flags when the tree has them), with a mocked lock.
function buildToggle(src) {
  const fn = slice(src, "function toggleRealms(force) {", "\n}\n");
  if (!fn) return null;
  const flags = src.includes("let realmsUnlock = false;") ? "let realmsUnlock = false;\nlet realmsReleasedLock = false;\n" : "let realmsUnlock = false;\n";
  const body = `${flags}${fn}
return { toggleRealms, flag: () => realmsUnlock, setLocked: (v) => { pointerLocked = v; } };`;
  return (env) => new Function("$", "sfx", "renderRealms", "document", "lockPointer", "m4Touch",
    `let pointerLocked = false;\n${body}`)(env.$, env.sfx, () => {}, env.document, env.lockPointer, () => {});
}

function toggleEnv(locked) {
  const log = { exit: 0, lock: 0, flagAtExit: [] };
  const env = { $: makeDom(), sfx: { uiSound: () => {} }, lockPointer: () => { log.lock++; } };
  let api;
  env.document = { exitPointerLock: () => { log.exit++; log.flagAtExit.push(api.flag()); } };
  return { env, log, bind: (a) => { api = a; a.setLocked(locked); return a; } };
}

// The tree's own pointerlockchange handler, live, with every name it
// reads mocked. Returns run(lockedBefore, lockedAfter, setFlags) -> menu opened?
function buildHandler(src) {
  const start = src.indexOf('document.addEventListener("pointerlockchange", () => {');
  if (start < 0) return null;
  const end = src.indexOf("\n});\n", start);
  const handlerBody = src.slice(start + 'document.addEventListener("pointerlockchange", () => {'.length, end);
  const hasFlag = src.includes("let realmsUnlock = false;");
  return (opts) => {
    const $ = makeDom();
    if (opts.realmsOpen) $("realms").style.display = "block";
    const opened = [];
    const canvas = {};
    const doc = { pointerLockElement: opts.lockedAfter ? canvas : null };
    const scope = {
      pointerLocked: opts.lockedBefore, realmsUnlock: !!opts.realmsUnlock,
      autoCap: { autoUnlock: false, lastUnlockAt: 0 }, intentCap: { intentUnlock: false },
    };
    const code = `
let pointerLocked = S.pointerLocked; ${hasFlag ? "let realmsUnlock = S.realmsUnlock;" : ""}
const autoCap = S.autoCap, intentCap = S.intentCap;
const handler = () => {${handlerBody}
};
handler();
return { flagAfter: ${hasFlag ? "realmsUnlock" : "null"} };`;
    const r = new Function("S", "document", "renderer", "$", "openPanel", "state", "menuIsOpen", "nfCon", "bindingCapture",
      "m4CaptureContact", "m5Seam", "stopMouseHold", "dragCaptureClear", "intentResetAccumulators", "performance", code)(
      scope, doc, { domElement: canvas }, $, (p) => opened.push(p), { splash: false }, () => false, { open: false }, null,
      () => {}, () => {}, () => {}, () => {}, () => {}, { now: () => 1000 });
    return { menu: opened.includes("menu"), flagAfter: r.flagAfter };
  };
}

export async function runMRelease(gameUrl) {
  const src = readFileSync(gameUrl, "utf8");
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note });
  const build = buildToggle(src);

  // PIN-MREL-1: m opens the list under a held lock -> the lock is handed
  // back exactly once, the suppression flag up BEFORE the exit; a
  // repeated open (force true while up) releases nothing more.
  try {
    const t = toggleEnv(true);
    const a = t.bind(build(t.env));
    a.toggleRealms();
    const shown = t.env.$("realms").style.display === "block";
    a.toggleRealms(true);
    pin("PIN-MREL-1: opening the realm list under the lock releases the mouse once, flag raised before the exit",
      shown && t.log.exit === 1 && t.log.flagAtExit[0] === true && t.log.lock === 0, JSON.stringify(t.log));
  } catch (e) { pin("PIN-MREL-1: opening the realm list under the lock releases the mouse", false, String(e)); }

  // PIN-MREL-2: the close (m again, or a portal row's toggleRealms(false))
  // re-captures through lockPointer() exactly once, only when the open
  // released; a list opened with the mouse free never captures.
  try {
    const t = toggleEnv(true);
    const a = t.bind(build(t.env));
    a.toggleRealms();          // open: releases
    a.setLocked(false);        // the browser's answer
    a.toggleRealms();          // close (m again): re-captures
    a.toggleRealms(false);     // a second close does nothing
    const lockedPath = t.log.lock === 1;
    const f = toggleEnv(false);
    const b = f.bind(build(f.env));
    b.toggleRealms(); b.toggleRealms(false);
    pin("PIN-MREL-2: closing the list re-captures once, only after an open that released",
      lockedPath && f.log.lock === 0 && f.log.exit === 0, `held:${JSON.stringify(t.log)} free:${JSON.stringify(f.log)}`);
  } catch (e) { pin("PIN-MREL-2: closing the list re-captures", false, String(e)); }

  // PIN-MREL-3: the pointerlockchange handler consumes the list's flag
  // and does NOT answer the list's own release with the Esc menu.
  const handler = buildHandler(src);
  try {
    const r = handler({ lockedBefore: true, lockedAfter: false, realmsUnlock: true, realmsOpen: true });
    pin("PIN-MREL-3: the list's own release is not answered with the Esc menu, and the flag is consumed",
      !r.menu && r.flagAfter === false, JSON.stringify(r));
  } catch (e) { pin("PIN-MREL-3: the list's own release is not answered with the Esc menu", false, String(e)); }

  // PIN-MREL-G (GUARD, holds on both trees): a genuine Esc unlock still
  // opens the menu; the board still hands the pointer back; the
  // auto-capture UI guard still counts the realm list; M still opens it.
  try {
    const r = handler({ lockedBefore: true, lockedAfter: false, realmsUnlock: false });
    const board = slice(src, "function toggleBoard(force) {", "\n}\n") || "";
    const uiOpen = slice(src, "function autoCaptureUiOpen() {", "\n}\n") || "";
    pin("PIN-MREL-G (guard): a genuine Esc unlock opens the menu; board release, auto-capture guard and the M binding stand",
      r.menu && board.includes("document.exitPointerLock()") && uiOpen.includes('$("realms").style.display === "block"') &&
      src.includes('{ id: "realms", label: "Map of realms", def: "KeyM" }') && src.includes("if (e.code === BIND.realms) { toggleRealms(); return; }"),
      JSON.stringify(r));
  } catch (e) { pin("PIN-MREL-G (guard)", false, String(e)); }

  return { pins };
}
