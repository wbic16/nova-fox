// ROW26SMTATI (EE 4736): PIN-R26-* — Player identity (F-GAME-45), row 26:
// the missing smell->colour (Sm), taste->shape (Ta) and TIME (Ti) legs,
// pre-registered. runRow26SmTaTi(gameUrl) reads one tree's game3.js (+ its
// world.js beside it). test3.mjs runs it on this tree (every pin must pass)
// and on pristine demo368: there every leg pin (0-4) must FAIL by name and
// the GUARD must PASS.
import { readFileSync } from "node:fs";

export async function runRow26SmTaTi(gameUrl) {
  const pins = [];
  const pin = (id, ok, note = "") => pins.push({ id, ok: !!ok, note: String(note) });
  const g = readFileSync(gameUrl, "utf8");
  const W = await import(new URL("./world.js", gameUrl).href);
  const block = (a, b) => { const i = g.indexOf(a), j = g.indexOf(b); return i >= 0 && j > i ? g.slice(i, j) : null; };
  let H = null;
  try { const i = g.indexOf("const Q4_MUFFIN_STAGES"), j = g.indexOf("// Q4-END"); if (i >= 0 && j > i) H = new Function(g.slice(i, j) + "; return { shapeRecipe };")(); } catch (e) { H = null; }
  const pure = block("// ROW26SMTATI-BEGIN", "// ROW26SMTATI-END");
  let P = null;
  if (pure && H) {
    try {
      P = new Function("shapeRecipe", "scentClassForBlock", "SCENT_CLASSES",
        pure + "\nreturn { ROW26_SMTATI, ROW26_RECORD_BLOCK, ROW26_TURN_STEPS, row26IdentityScentClass, row26IdentityHex, row26IdentityRenewal, row26IdentityFrame };")(
        H.shapeRecipe, W.scentClassForBlock, W.SCENT_CLASSES);
    } catch (e) { P = null; }
  }
  const acct = (n, ee) => ({ issued: true, n, ee, id: `$${n}:${ee}/x` });
  const ES = W.EE_SECONDS, EP = W.EE_EPOCH_UNIX;
  const msAt = (ee, intoS) => (EP + (ee - 1) * ES + intoS) * 1000;

  const bi = g.indexOf("// ROW26SMTATI-BEGIN");
  pin("PIN-R26-0: game3.js carries the ROW26SMTATI block in the carrier region (after ROW75SOTOSMTATI-END, before stepGrains); its record names row 26, legs Sm+Ta+Ti and the identity section / renderIdentity site, and its record block is M4_ROWS[26]'s own stuff (blockname:CRYSTAL)",
    !!P && bi > g.indexOf("// ROW75SOTOSMTATI-END") && bi < g.indexOf("function stepGrains(now)") &&
      P.ROW26_SMTATI.row === 26 && P.ROW26_SMTATI.legs === "Sm+Ta+Ti" && /renderIdentity/.test(P.ROW26_SMTATI.site) &&
      P.ROW26_RECORD_BLOCK === "CRYSTAL" && /26: \{ fam: "M4-F6", feature: "Player identity", action: "A7", mat: "blockname:CRYSTAL"/.test(g));

  let sm = false, smNote = "";
  if (P) {
    const f = P.row26IdentityFrame(acct(5, 100), msAt(101, 10), EP, ES);
    sm = P.row26IdentityScentClass() === "S-GLIMMER" && P.row26IdentityScentClass() === W.scentClassForBlock("CRYSTAL") &&
      P.row26IdentityHex() === W.SCENT_CLASSES["S-GLIMMER"].hex && !W.SCENT_CLASSES["S-GLIMMER"].state &&
      !!f && f.scentClass === "S-GLIMMER" && f.hex === W.SCENT_CLASSES["S-GLIMMER"].hex;
    smNote = `cls ${P.row26IdentityScentClass()}`;
  }
  pin("PIN-R26-1: the Sm leg reads the identity's own recorded stuff through GROK-1B: M4_ROWS[26]'s CRYSTAL -> scentClassForBlock('CRYSTAL') = S-GLIMMER (touch and smell agree), hex from SCENT_CLASSES itself, never a state-marked class", sm, smNote);

  let ta = false, taNote = "";
  if (P && H) {
    const now = msAt(101, 0);
    const a = P.row26IdentityFrame(acct(1, 100), now, EP, ES), b = P.row26IdentityFrame(acct(2, 100), now, EP, ES),
      c = P.row26IdentityFrame(acct(13, 100), now, EP, ES), d = P.row26IdentityFrame(acct(8, 100), now, EP, ES);
    const rec = H.shapeRecipe("credit", { twelfths: 0, turn: Math.PI / 6 });
    ta = !!a && !!b && !!c && !!d && a.turnStep === 0 && b.turnStep === 1 && c.turnStep === 0 && d.turnStep === 7 &&
      Math.abs(b.turn - Math.PI / 6) < 1e-12 && b.turn === rec.turn && b.turnDeg === 30 && d.turnDeg === 210 &&
      b.family === "ANGULAR" && b.family === rec.family && b.primitive === "shield-hex" && b.verbs.includes("TURN") &&
      a.turnStep !== b.turnStep &&
      P.row26IdentityFrame(null, now, EP, ES) === null && P.row26IdentityFrame({ issued: false }, now, EP, ES) === null &&
      P.row26IdentityFrame(acct(0, 100), now, EP, ES) === null;
    taNote = `n1 ${a && a.turnStep} n2 ${b && b.turnStep} n13 ${c && c.turnStep} n8 ${d && d.turnStep}`;
  }
  pin("PIN-R26-2: the Ta leg is the identity's own number shown as GROK-1C's TURN on the M6 credit token: row26IdentityFrame resolves shapeRecipe('credit', {turn}) — ANGULAR shield-hex — with turn = ((n - 1) mod 12) x pi/6 ($1 -> 0, $2 -> 30 deg, $8 -> 210 deg, $13 back to 0), so neighbouring identities point differently; an unissued or invalid account resolves null", ta, taNote);

  let ti = false, tiNote = "";
  if (P) {
    const r0 = P.row26IdentityRenewal(100, msAt(100, 0), EP, ES);
    const r1 = P.row26IdentityRenewal(100, msAt(102, 105), EP, ES);
    const r2 = P.row26IdentityRenewal(100, msAt(102, 419), EP, ES);
    const r3 = P.row26IdentityRenewal(100, msAt(103, 0), EP, ES);
    const f = P.row26IdentityFrame(acct(3, 100), msAt(102, 105), EP, ES);
    ti = ES === 420 && !!r0 && r0.renewals === 0 && r0.twelfths === 0 && r0.ee === 100 &&
      !!r1 && r1.renewals === 2 && r1.twelfths === 3 && r1.nextStageS === 35 && r1.nextRenewalS === 315 &&
      !!r2 && r2.twelfths === 11 && !!r3 && r3.renewals === 3 && r3.twelfths === 0 &&
      P.row26IdentityRenewal(100, msAt(99, 5), EP, ES) === null && P.row26IdentityRenewal(0, msAt(99, 5), EP, ES) === null &&
      !!f && f.verbs.includes("FILL") && f.filledSegments === 3 && Math.abs(f.fill - 3 / 12) < 1e-12 && f.renewal.renewals === 2;
    tiNote = r1 ? JSON.stringify(r1) : "none";
  }
  pin("PIN-R26-3: the Ti leg is the record renewing itself on its own cadence: row26IdentityRenewal counts one renewal per EE since the arrival EE and stages the current EE in twelfths (35 s each of the 420 s EE): arrival -> 0 renewals, 0/12; two EEs and 105 s on -> 2 renewals, 3/12, next twelfth in 35 s; the last second of an EE -> 11/12; the next EE -> renewed again, empty — and the frame's FILL is that stage (not the static arrival stamp); before arrival resolves null", ti, tiNote);

  const rt = block("// ROW26-RUNTIME-BEGIN", "// ROW26-RUNTIME-END") || "";
  let run = false, runNote = "no runtime";
  if (P && rt) {
    try {
      const mk = (tag) => { const e = { tag, children: [], dataset: {}, style: {}, className: "", _html: "",
        set innerHTML(v) { this._html = v; this.children = []; }, get innerHTML() { return this._html; },
        get firstChild() { return this._html ? {} : this.children[0] || null; },
        get nextSibling() { const p = this.parentNode; if (!p) return null; const i = p.children.indexOf(this); return i >= 0 ? p.children[i + 1] || null : null; },
        appendChild(c) { this.children.push(c); c.parentNode = this; return c; },
        insertBefore(c, ref) { const i = this.children.indexOf(ref); this.children.splice(i < 0 ? this.children.length : i, 0, c); c.parentNode = this; return c; },
        querySelector(sel) { if (sel === "h3") return this.children.find((c) => c.tag === "h3") || null; const cls = sel.slice(1); return this.children.find((c) => c.className === cls) || null; } };
        return e; };
      const el = mk("div"); const h3 = mk("h3"); const sub = mk("div"); el.appendChild(h3); el.appendChild(sub);
      el.isConnected = true;
      const document = { createElement: mk, getElementById: (id) => (id === "board-identity" ? el : null) };
      let clock = msAt(102, 105);
      const DateStub = { now: () => clock };
      const R = new Function("row26IdentityFrame", "scentUiAccent", "document", "Date", "EE_EPOCH_UNIX", "EE_SECONDS",
        rt + "\nreturn { row26RenderIdentity, row26StepIdentity, last: () => row26IdentityLast };")(
        P.row26IdentityFrame, W.scentUiAccent, document, DateStub, EP, ES);
      R.row26RenderIdentity(el, acct(2, 100));
      const box = el.children.find((c) => c.className === "ba2-26");
      const html1 = box ? box.innerHTML : "";
      const drawn = !!box && el.children.indexOf(box) === 1 && el.dataset.row26scent === "S-GLIMMER" &&
        el.style.borderLeft === `3px solid ${W.scentUiAccent("S-GLIMMER")}` &&
        html1.includes('data-twelfths="3"') && html1.includes('data-turn-step="1"') && html1.includes("transform:rotate(30deg)") &&
        html1.includes(`background:${W.scentUiAccent("S-GLIMMER")};`) && html1.includes("height:25%") && html1.includes("renewed 2 times since EE 100") &&
        R.last() && R.last().filledSegments === 3;
      clock = msAt(102, 175); R.row26StepIdentity(0);
      const stepped = box.innerHTML.includes('data-twelfths="5"') && R.last().filledSegments === 5;
      clock = msAt(103, 1); R.row26StepIdentity(0);
      const renewed = box.innerHTML.includes('data-twelfths="0"') && box.innerHTML.includes("renewed 3 times");
      R.row26RenderIdentity(el, { issued: false });
      const cleared = R.last() === null && R.row26StepIdentity(0) === null && el.dataset.row26scent === undefined;
      run = drawn && stepped && renewed && cleared;
      runNote = JSON.stringify({ drawn, stepped, renewed, cleared });
    } catch (e) { run = false; runNote = String(e && e.message); }
  }
  pin("PIN-R26-4: DRAWN on the identity section and stepped in play, never data-only: renderIdentity calls row26RenderIdentity at both of its writes; row26StepIdentity rides animate() beside row75StepGrid; the identity26 play hook exposes the frame; run against a fake DOM the real runtime draws the ba2-26 token under the section heading (TURN 30 deg for $2, FILL 3/12 two EEs and 105 s on, S-GLIMMER fill and left rule through scentUiAccent, the renewal line), steps it to 5/12 70 s later, renews it empty in the next EE, and clears it for an unissued account",
    run &&
      (g.match(/row26RenderIdentity\(el, acct\); /g) || []).length === 2 &&
      /  row75StepGrid\(now\);[^\n]*\n  row26StepIdentity\(now\); \/\/ ROW26/.test(g) &&
      g.includes("identity26: () => row26IdentityLast || null"), runNote);

  pin("PIN-R26-G (GUARD): row 26's shipped legs stand as shipped — maybeIssueIdentity still sounds m4Touch(26) and m5Seam(26, 'ui', 'accept') at issuance, renderIdentity still writes the 'Your account' section from accountSummary, and M4_ROWS[26] still names the issuance seam (A7, CRYSTAL)",
    g.includes('if (id) { m4Touch(26, {}); persistIdentity(); queueIdentityLine(); renderIdentity(); m5Seam(26, "ui", "accept"); }') &&
      g.includes("const acct = accountSummary(identity, playerName, isGenerator(eco));") &&
      g.includes("let acctHtml = `<h3>Your account</h3>`;") &&
      g.includes('26: { fam: "M4-F6", feature: "Player identity", action: "A7", mat: "blockname:CRYSTAL", force: 0.4, seam: "maybeIssueIdentity: the identity issued (DERIVED, weak)" }'));
  return { pins };
}
