#!/usr/bin/env python3
# S6 Penelope unit pins for builds/demo118/test3.mjs.
import pathlib, sys

p = pathlib.Path.home() / "nf-qg-s6" / "builds" / "demo118" / "test3.mjs"
t = p.read_text(encoding="utf-8")

def rep(old, new):
    global t
    n = t.count(old)
    if n != 1:
        print(f"FAIL: anchor hit {n}x: {old[:70]!r}")
        sys.exit(1)
    t = t.replace(old, new)

# 1. Extend the questgivers import.
rep("""  qgRecordMaterial, qgMaterialGain, qgQuestReady,
} from "./questgivers.js";""",
"""  qgRecordMaterial, qgMaterialGain, qgQuestReady,
  qgRecordOrderedMeet, qgOrderedAcceptCheck, qgComposedBeatText,
} from "./questgivers.js";""")

# 2. Append the S6 block before the final summary lines.
rep("""console.log(`\\n${pass} passed, ${fail} failed`);
process.exit(fail ? 1 : 0);""",
"""// ---------- F-GAME-84 S6 (EE 1586): quest givers \\u2014 Penelope ----------
// A and B below are the live registry read-back of EE 1586 (the game's
// own gateway route: index 1.1.1/1.1.6/1.1.1, records at
// 1.1.1/1.2.1/1.1.<k>): the first two Nova Prime characters in
// registry order are k=2 elestria ("Elestria") and k=7
// penelope-emberi-mirrorborn ("Penelope Emberi Mirrorborn"). The
// pins assert the quest definition carries exactly that read-back.
{
  const game = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const build = readFileSync(new URL("./build3.py", import.meta.url), "utf8");
  const pen = giverById("penelope");
  const bard = giverById("the-bard");
  check("F-GAME-84 S6 pin: Penelope role line verbatim from the cast",
    pen && pen.role === "The letter keeper who remembers who promised to meet whom and which invitations are still unanswered.");
  check("F-GAME-84 S6 pin: Penelope stands in Nova Prime by the telling door \\u2014 her own cell, not the Bard's, not blocking the door",
    pen.realm === "nova" && pen.bx === 13 && pen.bz === 12 &&
    !(pen.bx === bard.bx && pen.bz === bard.bz) &&
    Math.max(Math.abs(pen.bx - 13), Math.abs(pen.bz - 10)) <= 2 && pen.bz > 10);
  check("F-GAME-84 S6 pin: no offer fires at spawn for Penelope (her centre is outside the meet range of the Arrival point)",
    Math.hypot(pen.bx + 0.5 - 8.5, pen.bz + 0.5 - 8.5) > COLLECT_MEET_RANGE &&
    qgNearestGiver(QUEST_GIVERS, "nova", 8.5, 8.5, COLLECT_MEET_RANGE) === null);
  check("F-GAME-84 S6 pin: offer fires at Penelope's placement (nearest giver at her cell is Penelope)",
    qgNearestGiver(QUEST_GIVERS, "nova", pen.bx + 0.5, pen.bz + 0.5, COLLECT_MEET_RANGE).giver.id === "penelope");
  check("F-GAME-84 S6 pin: the Bard's cell still offers the Bard (the placements do not collide or stomp)",
    qgNearestGiver(QUEST_GIVERS, "nova", bard.bx + 0.5, bard.bz + 0.5, COLLECT_MEET_RANGE).giver.id === "the-bard");
  check("F-GAME-84 S6 pin: Penelope's quest is an ordered-meet quest, target 2 (A, then B)",
    pen.counter === "ordered-meet" && pen.target === 2);
  check("F-GAME-84 S6 pin: A is the registry read-back's first Nova Prime character (k=2, elestria, Elestria)",
    pen.meetA.k === 2 && pen.meetA.id === "elestria" && pen.meetA.name === "Elestria");
  check("F-GAME-84 S6 pin: B is the registry read-back's second Nova Prime character (k=7, penelope-emberi-mirrorborn, Penelope Emberi Mirrorborn)",
    pen.meetB.k === 7 && pen.meetB.id === "penelope-emberi-mirrorborn" && pen.meetB.name === "Penelope Emberi Mirrorborn");
  // One definition site for the names: no static BEAT_LINES copy, and
  // B's full name appears nowhere in game3.js at all.
  check("F-GAME-84 S6 pin: Penelope has NO static BEAT_LINES entries (her texts compose from the definition \\u2014 one name site)",
    !game.includes('"BEAT-giver-penelope-offer":') && !game.includes('"BEAT-giver-penelope-complete":'));
  check("F-GAME-84 S6 pin: B's name is not hardcoded anywhere in game3.js (it lives only in the quest definition)",
    !game.includes("Penelope Emberi Mirrorborn"));
  check("F-GAME-84 S6 pin: Penelope beats are NOT in build3 EXPECTED_BEATS (no recorded takes exist \\u2014 gap G9)",
    !build.slice(build.indexOf("EXPECTED_BEATS = ["), build.indexOf("]", build.indexOf("EXPECTED_BEATS = ["))).includes("BEAT-giver-penelope"));
  check("F-GAME-84 S6 pin: the composed offer text names A and B verbatim, in order, in the letter keeper's voice",
    (() => { const s = qgComposedBeatText(pen, "offer"); return s.startsWith("Penelope: I am the letter keeper who remembers who promised to meet whom") &&
      s.includes("meet Elestria first") && s.includes("carry it to Penelope Emberi Mirrorborn") &&
      s.indexOf("Elestria") < s.indexOf("Penelope Emberi Mirrorborn"); })());
  check("F-GAME-84 S6 pin: the composed completion text names A then B and fits the letter-keeper role",
    (() => { const s = qgComposedBeatText(pen, "complete"); return s.includes("You met Elestria first") &&
      s.includes("the word reached Penelope Emberi Mirrorborn") && s.includes("one less invitation left unanswered"); })());
  check("F-GAME-84 S6 pin: composed text exists ONLY for the ordered-meet giver (every other giver returns null)",
    qgComposedBeatText(giverById("seren"), "offer") === null && qgComposedBeatText(giverById("elestria"), "complete") === null &&
    qgComposedBeatText(pen, "sideways") === null && qgComposedBeatText(null, "offer") === null);
  // The seams, in source.
  const meetSeg = game.slice(game.indexOf("function collectMeet(entry)"), game.indexOf("function collectTick()"));
  check("F-GAME-84 S6 pin: collectMeet's first-meeting branch feeds the ordered counter (the ONLY ordered-meet call site)",
    meetSeg.includes('if (variant !== "first") return null;') &&
    meetSeg.includes("qgNoteOrderedMeet(entry.id)") &&
    meetSeg.indexOf('variant !== "first"') < meetSeg.indexOf("qgNoteOrderedMeet(entry.id)"));
  check("F-GAME-84 S6 pin: the accept-time spent check rides the giver seam with the live grants record",
    game.includes("qgOrderedAcceptCheck(qgState, collectState.grants)"));
  check("F-GAME-84 S6 pin: giver toasts fall back to the composed text when no static line exists",
    game.includes('toast(BEAT_LINES[giver.offerBeat] || qgComposedBeatText(giver, "offer"), 9000)') &&
    game.includes('toast(BEAT_LINES[giver.completeBeat] || qgComposedBeatText(giver, "complete"), 9000)'));
  // The ordered truth table.
  {
    const st = newQuestGiverState();
    check("F-GAME-84 S6 pin: a first meeting with no active quest counts nothing",
      qgRecordOrderedMeet(st, "elestria") === false && st.progress === 0);
    check("F-GAME-84 S6 pin: no active quest offers Penelope", qgApproach(st, "penelope").action === "offer");
    check("F-GAME-84 S6 pin: accept takes the quest, unspent, with both names unmet",
      qgAccept(st, "penelope", 0) === true && qgOrderedAcceptCheck(st, {}) === false &&
      st.active === "penelope" && st.orderedSpent === false && st.progress === 0);
    check("F-GAME-84 S6 pin: the HUD's first leg names A (meet Elestria first) and does not yet say carry word to B",
      (() => { const tx = giverObjectiveText(st); return tx.includes("meet Elestria first") && !tx.includes("carry word to"); })());
    check("F-GAME-84 S6 pin: meeting someone else first counts nothing",
      qgRecordOrderedMeet(st, "theia") === false && st.progress === 0 && st.orderedMet.length === 0);
    check("F-GAME-84 S6 pin: meeting A advances leg one",
      qgRecordOrderedMeet(st, "elestria") === true && st.progress === 1 && st.orderedMet.join() === "elestria");
    check("F-GAME-84 S6 pin: the HUD's second leg shows only after A (carry word to B)",
      giverObjectiveText(st).includes("carry word to Penelope Emberi Mirrorborn"));
    check("F-GAME-84 S6 pin: meeting A again counts nothing (a first meeting is unrepeatable)",
      qgRecordOrderedMeet(st, "elestria") === false && st.progress === 1);
    check("F-GAME-84 S6 pin: a defeat, a place visit, a material gain, and a grants sync never move an ordered-meet quest",
      qgRecordDefeat(st, "husk") === false && qgVisitPlace(st, "hall") === false &&
      qgRecordMaterial(st, 3, 5) === false && qgSyncProgress(st, 99) === false && st.progress === 1);
    check("F-GAME-84 S6 pin: below the full sequence the quest does not complete",
      qgQuestReady(st, pen) === false && qgComplete(st, "penelope").done === false && st.active === "penelope");
    check("F-GAME-84 S6 pin: meeting B after A completes the sequence",
      qgRecordOrderedMeet(st, "penelope-emberi-mirrorborn") === true && st.progress === 2 && qgQuestReady(st, pen) === true);
    check("F-GAME-84 S6 pin: at the full sequence, returning to Penelope completes (approach decision)",
      qgApproach(st, "penelope").action === "complete");
    const res = qgComplete(st, "penelope");
    check("F-GAME-84 S6 pin: Penelope completion fires once, firstTime, clears the HUD line and the ordered record",
      res.done === true && res.firstTime === true && st.active === null &&
      giverObjectiveText(st) === null && st.orderedMet.length === 0 && st.orderedSpent === false);
    check("F-GAME-84 S6 pin: completion inscribes at the giver weight via totalScore",
      totalScore({ wal: [{ seq: 1, op: QG_OP, where: "Nova Prime \\u2014 Penelope", detail: pen.completeDetail }] }) === SCORE_WEIGHTS.giver);
    check("F-GAME-84 S6 pin: a repeat completion never re-inscribes (firstTime false the second time)",
      (() => { const s2 = newQuestGiverState(); s2.completed = ["penelope"]; qgAccept(s2, "penelope", 0);
        qgRecordOrderedMeet(s2, "elestria"); qgRecordOrderedMeet(s2, "penelope-emberi-mirrorborn");
        const r = qgComplete(s2, "penelope"); return r.done === true && r.firstTime === false; })());
  }
  // The pinned edge: B before A spends the word.
  {
    const st = newQuestGiverState();
    qgAccept(st, "penelope", 0);
    check("F-GAME-84 S6 pin: meeting B before A does NOT advance the quest \\u2014 it spends the word (pinned edge reading)",
      qgRecordOrderedMeet(st, "penelope-emberi-mirrorborn") === true && st.progress === 0 &&
      st.orderedMet.length === 0 && st.orderedSpent === true);
    check("F-GAME-84 S6 pin: a spent quest can never ready \\u2014 meeting A afterwards cannot repair the order",
      qgRecordOrderedMeet(st, "elestria") === false && st.progress === 0 &&
      qgQuestReady(st, pen) === false && qgComplete(st, "penelope").done === false);
    check("F-GAME-84 S6 pin: a spent quest stays active and graceful (no completion, no re-offer, the HUD says why)",
      st.active === "penelope" && qgApproach(st, "penelope").action === "none" &&
      giverObjectiveText(st).includes("can no longer be carried in order"));
  }
  // The accept-time half of the edge: A or B already home at accept.
  check("F-GAME-84 S6 pin: accepting with A already home spends the word at accept (A's first meeting already happened)",
    (() => { const s2 = newQuestGiverState(); qgAccept(s2, "penelope", 1);
      return qgOrderedAcceptCheck(s2, { elestria: 1500 }) === true && s2.orderedSpent === true &&
      qgRecordOrderedMeet(s2, "penelope-emberi-mirrorborn") === false && qgQuestReady(s2, pen) === false; })());
  check("F-GAME-84 S6 pin: accepting with B already home spends the word at accept",
    (() => { const s2 = newQuestGiverState(); qgAccept(s2, "penelope", 1);
      return qgOrderedAcceptCheck(s2, { "penelope-emberi-mirrorborn": 1500 }) === true && s2.orderedSpent === true; })());
  check("F-GAME-84 S6 pin: accepting with only strangers home spends nothing",
    (() => { const s2 = newQuestGiverState(); qgAccept(s2, "penelope", 2);
      return qgOrderedAcceptCheck(s2, { theia: 1500, lumen: 1501 }) === false && s2.orderedSpent === false; })());
  check("F-GAME-84 S6 pin: the accept check is a no-op for every other giver's quest",
    (() => { const s2 = newQuestGiverState(); qgAccept(s2, "seren", 1);
      return qgOrderedAcceptCheck(s2, { elestria: 1500 }) === false; })());
  // One-active rule, both directions; ordered events under another quest.
  {
    const st = newQuestGiverState();
    qgAccept(st, "penelope", 0);
    check("F-GAME-84 S6 pin: while Penelope's quest is active another giver does not offer (busy \\u2014 one-active rule)",
      qgApproach(st, "seren").action === "busy" && qgApproach(st, "emi").action === "busy" &&
      qgAccept(st, "seren", 0) === false);
    const st2 = newQuestGiverState();
    qgAccept(st2, "seren", 0);
    check("F-GAME-84 S6 pin: while another giver's quest is active Penelope does not offer (busy)",
      qgApproach(st2, "penelope").action === "busy" && qgAccept(st2, "penelope", 0) === false);
    check("F-GAME-84 S6 pin: ordered meetings under another giver's quest never count",
      qgRecordOrderedMeet(st2, "elestria") === false && qgRecordOrderedMeet(st2, "penelope-emberi-mirrorborn") === false);
  }
  // Persistence: the ordered record round-trips; a corrupt sequence sanitises to its valid prefix.
  {
    const st = newQuestGiverState();
    qgAccept(st, "penelope", 0); qgRecordOrderedMeet(st, "elestria");
    const rt = loadQuestGiverState(JSON.parse(JSON.stringify(st)));
    check("F-GAME-84 S6 pin: an ordered-meet record survives a save/load round-trip (leg one kept)",
      rt.active === "penelope" && rt.orderedMet.join() === "elestria" && rt.progress === 1 && rt.orderedSpent === false);
    const bad = loadQuestGiverState({ active: "penelope", orderedMet: ["penelope-emberi-mirrorborn"], progress: 2, orderedSpent: false });
    check("F-GAME-84 S6 pin: a corrupt record (B recorded first) sanitises to the valid prefix \\u2014 empty, progress 0",
      bad.orderedMet.length === 0 && bad.progress === 0);
    const spent = loadQuestGiverState({ active: "penelope", orderedMet: [], progress: 0, orderedSpent: true });
    check("F-GAME-84 S6 pin: a spent record survives a save/load round-trip (the graceful state persists)",
      spent.orderedSpent === true && qgQuestReady(spent, pen) === false);
  }
}

console.log(`\\n${pass} passed, ${fail} failed`);
process.exit(fail ? 1 : 0);""")

p.write_text(t, encoding="utf-8")
print("OK test3.mjs: imports + S6 block")
