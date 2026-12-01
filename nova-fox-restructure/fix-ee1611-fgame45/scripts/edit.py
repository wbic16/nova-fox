import pathlib, sys
root = pathlib.Path(sys.argv[1])  # builds/demo129
def edit(path, old, new, count=1):
    p = root/path
    t = p.read_text()
    assert t.count(old) == count, f"{path}: count {t.count(old)} != {count} for {old[:80]!r}"
    p.write_text(t.replace(old, new))
    print(f"edited {path}")

# 1. identity.js — pure account summary helper, after homeSelectionOffered
edit("identity.js",
"""export function homeSelectionOffered(st, isPaid) {
  return !!(isPaid && st && st.id);
}""",
"""export function homeSelectionOffered(st, isPaid) {
  return !!(isPaid && st && st.id);
}
// ---------- the account surface (F-GAME-45, EE 1611 fix) -----------------------
// What a player is shown about his own account, derived ONLY from
// the identity record — never placeholders. An unissued state
// reports issued:false with null fields; the glue renders the
// honest paid-pending / free-tier wording from `paid` + `issued`.
// n/ee fall back to parsing the standing ID string for saves that
// carry the ID without its parts.
export function accountSummary(st, name, isPaid) {
  const issued = !!(st && st.id);
  let n = st && Number.isInteger(st.n) ? st.n : null;
  let ee = st && Number.isInteger(st.ee) ? st.ee : null;
  if (issued && (n === null || ee === null)) {
    const m = /^\\$(\\d+):(\\d+)\\//.exec(st.id);
    if (m) { if (n === null) n = +m[1]; if (ee === null) ee = +m[2]; }
  }
  return {
    name: typeof name === "string" ? name : "",
    paid: !!isPaid,
    issued,
    id: issued ? st.id : null,
    n: issued ? n : null,
    ee: issued ? ee : null,
    coord: issued && st.coord ? [...st.coord] : null,
    home: issued && st.home ? [...st.home] : null,
    homeChosen: !!(st && st.homeChosen),
  };
}""")

# 2. game3.js — renderIdentity: always render the account section
edit("game3.js",
"""function renderIdentity() {
  const el = document.getElementById("board-identity");
  if (!el) return;
  if (!homeSelectionOffered(identity, isGenerator(eco))) { el.innerHTML = ""; return; }""",
"""function renderIdentity() {
  const el = document.getElementById("board-identity");
  if (!el) return;
  // F-GAME-45 (EE 1611 fix): the account section ALWAYS renders —
  // a granted player sees his own issued values read back from the
  // identity record; an ungranted/free player sees the honest
  // free-tier state. (Before this fix the section blanked itself
  // unless home selection was offered, so no player ever saw his
  // account anywhere.)
  const acct = accountSummary(identity, playerName, isGenerator(eco));
  let acctHtml = `<h3>Your account</h3>`;
  if (acct.issued) {
    acctHtml +=
      `<div class="sub">${acct.name} — ${acct.id} — yours: the number never changes and never moves.</div>` +
      `<div class="sub">Your number: $${acct.n} \\u00b7 Arrived: EE ${acct.ee}</div>` +
      `<div class="sub">Home: ${formatCoordinate(acct.home)}${acct.homeChosen ? " (chosen)" : " (your holographic default)"}</div>`;
  } else if (acct.paid) {
    acctHtml += `<div class="sub">${acct.name} — a generator. Your written ID is issued when your claim is read back from the written record, and it will stand here: your number, your arrival epoch, and your home coordinate.</div>`;
  } else {
    acctHtml += `<div class="sub">${acct.name} — you play free, so no written ID has been issued yet. An unlock key (a purchase, or a friend's gift) makes you a generator: your ID — your number, your arrival epoch, and your home coordinate — is issued then and stands here.</div>`;
  }
  if (!homeSelectionOffered(identity, isGenerator(eco))) { el.innerHTML = acctHtml; return; }""")

edit("game3.js",
"""  el.innerHTML =
    `<h3>Your written ID</h3>` +
    `<div class="sub">${identity.id} — yours: the number never changes and never moves.</div>` +
    `<div class="sub">Home: ${formatCoordinate(identity.home)}${identity.homeChosen ? " (chosen)" : " (your holographic default)"}</div>` +
    `<div class="sub">Choose your home coordinate — nine components, each 1–999. A home another generator holds is nudged (last component +1) until free.</div>` +""",
"""  el.innerHTML = acctHtml +
    `<div class="sub">Choose your home coordinate — nine components, each 1–999. A home another generator holds is nudged (last component +1) until free.</div>` +""")

# 3. test3.mjs — import + pins
edit("test3.mjs",
"""  homeSelectionOffered, chooseHome, resetHome,""",
"""  homeSelectionOffered, chooseHome, resetHome, accountSummary,""")

edit("test3.mjs",
"""  check("F-GAME-45: the client save carries its copy — the identity state round-trips whole",
    (() => { const st = issued("dakami", 1);
      const back = loadIdentityState(JSON.parse(JSON.stringify(st)));
      return back.id === st.id && eq(back.coord, st.coord) && eq(back.home, st.home); })());
""",
"""  check("F-GAME-45: the client save carries its copy — the identity state round-trips whole",
    (() => { const st = issued("dakami", 1);
      const back = loadIdentityState(JSON.parse(JSON.stringify(st)));
      return back.id === st.id && eq(back.coord, st.coord) && eq(back.home, st.home); })());
  // F-GAME-45 (EE 1611 fix): the account surface — a granted player
  // opening the board sees his own issued values read back from the
  // identity record; a free player sees the honest free-tier state.
  check("F-GAME-45 account: an issued summary reads back the record's own values (name, $N, EE, id, home)",
    (() => { const st = issued("dakami", 1);
      const a = accountSummary(st, "dakami", true);
      return a.issued === true && a.paid === true && a.name === "dakami" &&
        a.n === 2 && a.ee === 2001 && a.id === st.id &&
        eq(a.home, st.home) && eq(a.coord, st.coord) && a.homeChosen === false; })());
  check("F-GAME-45 account: a chosen home is the home the account shows",
    (() => { const st = issued("dakami", 1);
      chooseHome(st, [9, 8, 7, 6, 5, 4, 3, 2, 1], new Set());
      const a = accountSummary(st, "dakami", true);
      return eq(a.home, [9, 8, 7, 6, 5, 4, 3, 2, 1]) && a.homeChosen === true; })());
  check("F-GAME-45 account: a free player has no issued values — nulls, not placeholders",
    (() => { const a = accountSummary(newIdentityState(), "dakami", false);
      return a.issued === false && a.paid === false && a.id === null &&
        a.n === null && a.ee === null && a.home === null && a.coord === null; })());
  check("F-GAME-45 account: a paid-but-unissued player is pending, never issued",
    (() => { const a = accountSummary(newIdentityState(), "dakami", true);
      return a.issued === false && a.paid === true && a.id === null && a.n === null; })());
  check("F-GAME-45 account: the board's identity section renders the account from the record (glue pin)",
    game.includes("accountSummary(identity, playerName, isGenerator(eco))") &&
    game.includes("Your account") && game.includes("Your number:") &&
    game.includes("Arrived: EE") && game.includes("you play free, so no written ID has been issued"));
""")
print("all edits ok")
