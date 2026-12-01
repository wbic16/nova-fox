#!/usr/bin/env python3
import pathlib, sys
WT = pathlib.Path.home() / "nf-port-mw3" / "builds" / "demo73"
CHAT = pathlib.Path.home() / "nf-mw3" / "builds" / "demo73"
def rep(text, old, new, label):
    n = text.count(old)
    if n != 1:
        print(f"ABORT: {label}: expected 1 hit, got {n}"); sys.exit(1)
    return text.replace(old, new)

# ---------- test3.mjs: MW-2 pin reword + MW-3 pins ----------
t = (WT / "test3.mjs").read_text()
t = rep(t,
    'check("MW-2: musicState() is the probe surface, exposed on NOVA_FOX3, motif null until MW-3",',
    'check("MW-2: musicState() is the probe surface, exposed on NOVA_FOX3, motif via motifInfo (MW-3 port)",',
    "MW-2 pin label")
t = rep(t,
    'mwGame.includes("duckDb: this.duckDb, motif: null,"));',
    'mwGame.includes("duckDb: this.duckDb, motif: this.motifInfo,"));',
    "MW-2 pin motif string")

chat_test = (CHAT / "test3.mjs").read_text()
t0 = chat_test.index("// === MW-3 SHIFT pins (demo73)")
t1 = chat_test.index("console.log(`\\n${pass} passed")
block = chat_test[t0:t1].rstrip() + "\n"
# Adaptation: the loop's narration section marker differs from chat's.
block = rep(block,
    'game.indexOf("const narration = {")',
    'game.indexOf("// ---------- narration audio")',
    "pin section slice marker")
# Adaptation: the mock engine drives the loop's curState (via a getter
# over the same env.engine the chat pins set), not resolveState().
block = rep(block,
    """    env.music = {
      resolveState: () => env.engine,
      setMotif: (i) => { env.probe = i; },""",
    """    env.music = {
      setMotif: (i) => { env.probe = i; },""",
    "pin mock music")
block = rep(block,
    "    env.paletteFor = paletteFor;",
    '    Object.defineProperty(env.music, "curState", { get: () => env.engine });\n'
    "    env.paletteFor = paletteFor;",
    "pin mock curState getter")

extra = """
// === MW-3 PORT additions (loop adaptations, EE 1329+) ===
{
  console.log("\\n== MW-3 port: loop-engine adaptations ==");
  const game = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const build = readFileSync(new URL("./build3.py", import.meta.url), "utf8");
  check("MW-3 port: barGrid reads the BASE voice's recorded start + manifest tempo, null when nothing plays",
    game.includes("this.baseStartedAt = t;") &&
    game.includes("this.baseTempoBpm = this.tempoForFile(file);") &&
    game.includes('if (this.curState !== "BASE" || this.baseStartedAt === null') &&
    game.includes("return e ? (e.tempoBpm || 0) : 0;"));
  check("MW-3 port: motifDest is a gain node created in ensure(), connected to the BASE slot gain, gain 1",
    game.includes("this.motifGain = ctx.createGain(); this.motifGain.gain.value = 1;") &&
    game.includes("this.motifGain.connect(this.slots.BASE.gain);") &&
    game.includes("motifDest() {"));
  check("MW-3 port: musicBar test hook stands beside musicState, and state() reports motifInfo",
    game.includes("musicBar: () => music.barGrid(),") &&
    game.includes("musicState: () => musicState(),") &&
    game.includes("duckDb: this.duckDb, motif: this.motifInfo,"));
  const coreAt = game.indexOf("// MUSIC-CORE-BEGIN");
  const coreEnd = game.indexOf("// MUSIC-CORE-END");
  const coreSrc = (coreAt >= 0 && coreEnd > coreAt) ? game.slice(coreAt, coreEnd) : "";
  const ph = coreSrc ? new Function(coreSrc +
    "\\nreturn { musicBarPhase };")().musicBarPhase : null;
  check("MW-3 port: bar phase math — 4 beats at 92 BPM is one 2.61 s fight bar; at 60 BPM a 4.0 s bar",
    !!ph && Math.abs(ph(92, 0).barSeconds - 240 / 92) < 1e-9 &&
    ph(92, 240 / 92).barIndex === 1 && Math.abs(ph(92, 240 / 92).phaseS) < 1e-9 &&
    ph(60, 5).barSeconds === 4 && ph(60, 5).barIndex === 1 && ph(60, 5).phaseS === 1);
  const eeM = game.match(/NF_SHIP_EE:(\\d+)/);
  let man = null;
  try {
    man = JSON.parse(readFileSync(new URL(`./assets/${eeM[1]}/music/manifest.json`, import.meta.url), "utf8"));
  } catch (e) { /* named by the check */ }
  const novaE = man && man.tracks ? man.tracks.find((x) => x.file === "01-nova-prime.ogg") : null;
  const fightE = man && man.tracks ? man.tracks.find((x) => x.file === "11-monster-fight.ogg") : null;
  check("MW-3 port: MUSIC_MANIFEST track data carries tempoBpm/loopSeconds from the set of record (Nova 79 BPM, fight 92 BPM)",
    build.includes('"tempoBpm": _tempo, "loopSeconds": _loop,') &&
    !!novaE && novaE.tempoBpm === 79 && novaE.loopSeconds === 48.6 &&
    !!fightE && fightE.tempoBpm === 92);
}
"""
anchor = "\nconsole.log(`\\n${pass} passed"
if t.count(anchor) != 1:
    print("ABORT: test summary anchor count", t.count(anchor)); sys.exit(1)
t = t.replace(anchor, "\n" + block + extra + anchor)
(WT / "test3.mjs").write_text(t)
print("PORT APPLIED OK")
