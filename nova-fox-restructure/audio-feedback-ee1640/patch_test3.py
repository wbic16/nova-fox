#!/usr/bin/env python3
# EE 1641 audio-feedback pins for test3.mjs (demo146).
p = "test3.mjs"
src = open(p, encoding="utf-8").read()

def rep(old, new, count=1, label=""):
    global src
    n = src.count(old)
    assert n == count, f"{label}: anchor found {n}x, expected {count}: {old[:80]!r}"
    src = src.replace(old, new)

rep('import { existsSync, readFileSync, readdirSync } from "node:fs";',
    'import { existsSync, readFileSync, readdirSync } from "node:fs";\n'
    'import { surfaceClassFromBlock, hopLiftProfile, hopLandProfile, stepProfile, swingProfile, hitProfile, meetProfile } from "./audiofx.js";',
    label="audiofx import")

PINS = r'''
  // AUDIO FEEDBACK (EE 1641, F-GAME-106..109 + F-GAME-34..39 wiring):
  // the profile engine is pure and deterministic; the wiring pins
  // read the glue the way this suite reads every glue seam.
  {
    const landSand = hopLandProfile({ impact: 8, surface: "sand", seq: 1 });
    const landStone = hopLandProfile({ impact: 8, surface: "stone", seq: 1 });
    check("afx: an ordinary hop's landing profiles a sound (peak > 0 at hop impact, no hard-fall gate in the profile)",
      landSand.peak > 0 && landStone.peak > 0);
    check("afx: sand lands softer and lower than stone",
      landSand.noiseHz < landStone.noiseHz && landSand.peak < landStone.peak,
      `sand ${landSand.noiseHz}/${landSand.peak} stone ${landStone.noiseHz}/${landStone.peak}`);
    const danceLand = hopLandProfile({ impact: 8, surface: "stone", dance: true, seq: 3 });
    check("afx: a dance landing is quieter than the same landing in travel, and pitches on the pentatonic",
      danceLand.peak < landStone.peak && danceLand.dance === true && danceLand.thumpHz > 100,
      `dance peak ${danceLand.peak} thump ${danceLand.thumpHz}`);
    const liftA = hopLiftProfile({ vy: 8.8, seq: 1 }), liftB = hopLiftProfile({ vy: 8.8, seq: 2 });
    check("afx: liftoff is deterministic and varies per hop in sequence",
      liftA.hz === hopLiftProfile({ vy: 8.8, seq: 1 }).hz && liftA.hz !== liftB.hz,
      `${liftA.hz} vs ${liftB.hz}`);
    check("afx: liftoff pitch rises with takeoff speed",
      hopLiftProfile({ vy: 12, seq: 1 }).hz > hopLiftProfile({ vy: 6, seq: 1 }).hz);
    check("afx: surface classes read the BLOCK table (sandstone is sand, stone is stone, crystal is glass)",
      surfaceClassFromBlock(BLOCK.SANDSTONE, BLOCK) === "sand" &&
      surfaceClassFromBlock(BLOCK.STONE, BLOCK) === "stone" &&
      surfaceClassFromBlock(BLOCK.CRYSTAL, BLOCK) === "glass");
    check("afx: steps are priced by surface (sand below stone)",
      stepProfile({ surface: "sand" }).freq < stepProfile({ surface: "stone" }).freq);
    check("afx: swing and hit profiles vary per instance and stay near the shipped voices",
      swingProfile({ seq: 1 }).freq !== swingProfile({ seq: 2 }).freq &&
      Math.abs(swingProfile({ seq: 1 }).freq - 2000) < 200 &&
      Math.abs(hitProfile({ seq: 1 }).freq - 1400) < 200);
    const m1 = meetProfile("joy", "first"), m2 = meetProfile("joy", "first");
    check("afx: a meeting profile is the same for the same traveler on every return",
      m1.semiA === m2.semiA && m1.semiB === m2.semiB && m1.first === true);
    const gsrc = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
    check("afx wiring: landings sound through the profile — the impact-9 gate is gone (F-GAME-106)",
      gsrc.includes("hopLandProfile({ impact:") && !gsrc.includes("Math.abs(prevVy) > 9) sfx.land()"));
    check("afx wiring: liftoff and steps ride their profiles (F-GAME-106)",
      gsrc.includes("hopLiftProfile({ vy: 8.8") && gsrc.includes("stepProfile({ surface: afxSurfaceHere()"));
    check("afx wiring: the pulse sounds on send, inside mpPulse (F-GAME-107)",
      gsrc.includes("mp.pulsesSent++;\n  sfx.pulse();"));
    check("afx wiring: panels answer the hand (F-GAME-108)",
      (gsrc.match(/sfx\.panel\(show\);/g) || []).length >= 3);
    check("afx wiring: the sign-in card answers in the card (F-GAME-108)",
      gsrc.includes("sfx.chime(); // F-GAME-108") && gsrc.includes("sfx.refuse(); // F-GAME-108"));
    check("afx wiring: a Homecoming meeting sounds (F-GAME-109)",
      gsrc.includes("sfx.meet(mprof.semiA, mprof.semiB, mprof.first);"));
    check("char wiring: hurt assets ride both strike sites and the fox's own hurt (F-GAME-35)",
      gsrc.includes("charHurt(m.kind);") && gsrc.includes("charHurt(best.kind);") &&
      gsrc.includes('charPlay("fox-hurt"'));
    check("char wiring: keeper-call rides the roar and the morph seam, glimmer-call the morph (F-GAME-37)",
      (gsrc.match(/charPlay\("keeper-call"/g) || []).length >= 2 && gsrc.includes('charPlay("glimmer-call"'));
    check("char wiring: joy-call fires on the speaking edge and joy-idle only in the quiet leg (F-GAME-36)",
      gsrc.includes('charPlay("joy-call"') && gsrc.includes('charPlayLoop("joy-idle"') &&
      gsrc.includes("if (live && joyMesh && !speaking)"));
    check("char wiring: motifs loop on their surfaces — splash fox, guide Joy, intro kinds (F-GAME-34)",
      gsrc.includes('charPlayLoop("fox-motif"') && gsrc.includes('charPlayLoop("joy-motif"') &&
      gsrc.includes("CHAR_KIND_MOTIF") && gsrc.includes('charStop("fox-motif")'));
    check("char wiring: playback rides the sfx master and the manifest is the surface (F-GAME-38/39)",
      gsrc.includes("connect(sfx.master)") && gsrc.includes("CHAR_AUDIO_MANIFEST"));
    const bsrc = readFileSync(new URL("./build3.py", import.meta.url), "utf8");
    check("char build: build3.py verifies the set against its MANIFEST and fails closed (F-GAME-34)",
      bsrc.includes("CHAR_NAMES") && bsrc.includes("fails closed") && bsrc.includes("CHAR_DIR"));
  }
'''

rep("console.log(`\\n${pass} passed, ${fail} failed`);",
    PINS + "\nconsole.log(`\\n${pass} passed, ${fail} failed`);",
    label="pins block")

open(p, "w", encoding="utf-8").write(src)
print("test3.mjs patched OK")
