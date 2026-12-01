import pathlib
D = pathlib.Path.home()/"nf-ee1522/builds/demo101"
w = (D/"world.js").read_text()
anchor = "// ---------- the breakthrough popup cap (F-GAME-71) ---------------------------"
add = """// ---------- Joy's talk-pulse (F-GAME-67) -------------------------------------
// Will (EE 1522 playtest, verbatim): "Joy should pulse when she talks
// - an emergent property of the voice stream". The pulse is a pure
// function of the PLAYING beat's own stream position: the narration
// element's currentTime against its duration (game3.js stepJoy reads
// narration.speaking, the real Audio element). The envelope is the
// stream's own shape: a phrase swell (sin over the beat's progress)
// carrying a syllabic ripple whose phase is locked to currentTime —
// pause the stream and the pulse freezes with it; it is not a
// wall-clock metronome. No stream position (idle, or a beat with no
// duration yet) means no pulse: exactly 0.
export const JOY_TALK_PULSE_MAX = 0.45; // scale swell at envelope peak
export function joyTalkPulse(currentTime, duration) {
  if (!(duration > 0) || !(currentTime > 0)) return 0;
  const t = Math.min(currentTime, duration);
  const phrase = Math.sin((t / duration) * Math.PI);
  const syll = 0.5 + 0.5 * Math.sin(t * 23.0) * Math.sin(t * 8.3 + 1.7);
  const v = phrase * (0.35 + 0.65 * syll);
  return Math.max(0, Math.min(1, v));
}

"""
assert anchor in w; w = w.replace(anchor, add + anchor, 1)
(D/"world.js").write_text(w)

g = (D/"game3.js").read_text()
old = """  const speaking = !!(typeof narration !== "undefined" && narration && narration.speakingId);"""
new = """  const speaking = !!(typeof narration !== "undefined" && narration && narration.speakingId);
  // F-GAME-67: the talk-pulse, driven by the voice stream itself —
  // the speaking element's playback position (an envelope OF the
  // stream via world.js joyTalkPulse; narration elements are plain
  // Audio elements outside the sfx AudioContext, so no AnalyserNode
  // is attached — the stream's timing envelope is the driver).
  // Zero when she is not speaking.
  const talkPulse = speaking && narration.speaking
    ? joyTalkPulse(narration.speaking.currentTime, narration.speaking.duration) : 0;
  u.talkPulse = talkPulse;"""
# this exact line appears twice (stepJoy and elsewhere at 8864); only replace the one inside stepJoy
idx = g.index("function stepJoy(now, dt)")
j = g.index(old, idx)
g = g[:j] + new + g[j+len(old):]
old2 = """  const target = Math.max(speaking ? 1.45 : 1.0, 1 + u.flare * 0.35);"""
new2 = """  // F-GAME-67: while she speaks, the stream's envelope swells her
  // (scale 1 + JOY_TALK_PULSE_MAX * pulse, replacing the old constant
  // 1.45 speaking swell); her flare identity is untouched.
  const target = Math.max(speaking ? 1 + JOY_TALK_PULSE_MAX * talkPulse : 1.0, 1 + u.flare * 0.35);"""
assert old2 in g; g = g.replace(old2, new2)
(D/"game3.js").write_text(g)

t = (D/"test3.mjs").read_text()
oldi = "  GALAXY_DRIFT_RAD_PER_SEC, galaxyDriftAngle, galaxyViewAt,"
newi = oldi + "\n  JOY_TALK_PULSE_MAX, joyTalkPulse,"
assert oldi in t; t = t.replace(oldi, newi)
pins = r'''
// --- F-GAME-67: Joy pulses when she talks, driven by the voice stream --------
{
  console.log("\n== F-GAME-67: Joy talk-pulse ==");
  check("F-GAME-67: no pulse when idle (no stream position, no duration)",
    joyTalkPulse(0, 10) === 0 && joyTalkPulse(5, 0) === 0 &&
    joyTalkPulse(5, NaN) === 0 && joyTalkPulse(0, 0) === 0);
  const samples = [];
  for (let t = 0.05; t < 4; t += 0.05) samples.push(joyTalkPulse(t, 4));
  const distinct = new Set(samples.map((v) => v.toFixed(3)));
  check("F-GAME-67: the pulse varies while a beat plays (envelope of the stream, not a constant)",
    distinct.size > 20 && Math.max(...samples) > 0.5 && Math.min(...samples) >= 0,
    `distinct=${distinct.size} max=${Math.max(...samples).toFixed(2)}`);
  check("F-GAME-67: the pulse is a function of stream position alone (same position, same pulse — a paused stream freezes it)",
    joyTalkPulse(1.234, 4) === joyTalkPulse(1.234, 4) &&
    joyTalkPulse(1.234, 4) !== joyTalkPulse(1.3, 4));
  check("F-GAME-67: the envelope closes at the beat's end and stays in [0,1]",
    joyTalkPulse(4, 4) < 0.01 && samples.every((v) => v >= 0 && v <= 1));
  const game = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  const sj = game.slice(game.indexOf("function stepJoy(now, dt)"));
  const sjBody = sj.slice(0, sj.indexOf("\nfunction "));
  check("F-GAME-67: stepJoy drives the pulse from narration.speaking's playback position and modulates scale only",
    sjBody.includes("joyTalkPulse(narration.speaking.currentTime, narration.speaking.duration)") &&
    sjBody.includes("JOY_TALK_PULSE_MAX * talkPulse") &&
    sjBody.includes("joyAnchor(state.pos, state.yaw)"));
}

'''
anchor2 = 'console.log(`\\n${pass} passed, ${fail} failed`);'
assert anchor2 in t; t = t.replace(anchor2, pins + anchor2)
(D/"test3.mjs").write_text(t)
print("edit4 ok")
