#!/usr/bin/env python3
"""patch_house_test — the household (EE ~1157) unit pins for the
MP-1 area tree's test3.mjs: import the house functions, move the
two existing mpTogether calls to the union signature, and add the
house checks before the summary print. Fail-closed throughout."""
import sys

p = sys.argv[1]
s = open(p, encoding="utf-8").read()

def sub(old, new, want=1):
    global s
    if new in s and old not in s:
        return
    assert s.count(old) == want, "anchor miss (%d): %s" % (s.count(old), old[:60])
    s = s.replace(old, new)

sub("  mpNewRoster, mpRosterApply, mpSampleAt,\n",
    "  mpNewRoster, mpRosterApply, mpSampleAt,\n"
    "  mpNewHouse, mpHouseApply, mpHouseNote,\n")
sub("mpTogether(room, [0, 0, 0], 10000)",
    "mpTogether(room, mpNewHouse(), [0, 0, 0], 10000)")
sub("mpTogether(new Map(), [0, 0, 0], 10000)",
    "mpTogether(new Map(), mpNewHouse(), [0, 0, 0], 10000)")

CHECKS = '''
// ---------- MP-1 household: your house is your party (EE ~1157) --
{
  const H = mpNewHouse();
  mpHouseApply(H, { t: "house", roster: [
    { id: "kin", name: "Kin", realm: "ashfall" },
    { id: "me", name: "Me", realm: "nova" }] }, "me", 5000);
  check("mp-house: the sync seats the household, never the fox itself",
    H.size === 1 && H.has("kin") && H.get("kin").realm === "ashfall");
  mpHouseApply(H, { t: "house", roster: [] }, "me", 6000);
  check("mp-house: a later sync replaces the set — the departed leave",
    H.size === 0);
  mpHouseApply(H, { t: "house", roster: [
    { id: "kin", name: "Kin", realm: "ashfall" }] }, "me", 7000);
  let tgH = mpTogether(mpNewRoster(), H, [0, 0, 0], 7500);
  check("mp-house: a household fox counts toward together from another realm",
    tgH.count === 1 && Math.abs(tgH.bonus - 0.1) < 1e-9, JSON.stringify(tgH));
  tgH = mpTogether(mpNewRoster(), H, [0, 0, 0], 7000 + 3001);
  check("mp-house: a household fox gone silent stops counting",
    tgH.count === 0, JSON.stringify(tgH));
  mpHouseNote(H, { t: "s", id: "kin", p: [900, 0, 900], h: 0 }, 9000);
  tgH = mpTogether(mpNewRoster(), H, [0, 0, 0], 9500);
  check("mp-house: a household fox's relayed word keeps it present",
    tgH.count === 1, JSON.stringify(tgH));
  const both = mpNewRoster();
  mpRosterApply(both, { t: "welcome", id: "me",
    roster: [{ id: "kin", name: "Kin", p: [1, 0, 1], h: 0 }] }, "me", 9000);
  tgH = mpTogether(both, H, [0, 0, 0], 9500);
  check("mp-house: a fox both near and household counts once, not twice",
    tgH.count === 1, JSON.stringify(tgH));
  const vHouse = mpPulseJudge("me", [0, 0, 0],
    { t: "pulse", id: "kin", name: "Kin", p: [900, 0, 900] }, new Map(), 10000, H);
  check("mp-house: a household pulse heals across the realm",
    vHouse.ok === true && vHouse.heal === MP_PULSE_HEAL, JSON.stringify(vHouse));
  const vFar = mpPulseJudge("me", [0, 0, 0],
    { t: "pulse", id: "stranger", name: "S", p: [900, 0, 900] }, new Map(), 10000, H);
  check("mp-house: a stranger's far pulse is still refused",
    vFar.ok === false && vFar.reason === "too-far", JSON.stringify(vFar));
  const vCool = mpPulseJudge("me", [0, 0, 0],
    { t: "pulse", id: "kin", name: "Kin", p: [900, 0, 900] },
    new Map([["kin", 9500]]), 10000, H);
  check("mp-house: the household does not beat the cooldown",
    vCool.ok === false && vCool.reason === "cooldown", JSON.stringify(vCool));
  check("mp-house: a malformed house frame is judged null",
    mpDecode('{"t":"house","roster":"kin"}') === null &&
    (mpDecode('{"t":"house","roster":[{"id":"kin"}]}') || {}).t === "house");
  const gSrc = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const mSrc = readFileSync(new URL("./_built_module3.mjs", import.meta.url), "utf8");
  check("mp-house: the built game carries the household law",
    mSrc.includes("mpHouseApply") &&
    gSrc.includes("mpTogether(mp.roster, mp.house") &&
    gSrc.includes("house: [...mp.house.values()]"));
}

'''
anchor = 'console.log(`\\n${pass} passed, ${fail} failed`);'
assert s.count(anchor) == 1
s = s.replace(anchor, CHECKS + "\n" + anchor)
open(p, "w").write(s)
print("test3.mjs patched: household pins installed")
