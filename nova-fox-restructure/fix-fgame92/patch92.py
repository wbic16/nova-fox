#!/usr/bin/env python3
"""F-GAME-92: bound Joy's hum, name it, make it cancellable. demo128 only."""
import pathlib, sys

root = pathlib.Path.home() / "nf-hum-ee1611" / "builds" / "demo128"
world = root / "world.js"
game = root / "game3.js"
test = root / "test3.mjs"

def sub(path, old, new, count=1):
    s = path.read_text()
    n = s.count(old)
    assert n == count, f"{path.name}: expected {count} of {old[:60]!r}, found {n}"
    path.write_text(s.replace(old, new))
    print(f"OK {path.name}: {old[:50]!r}...")

# ---------------- world.js: bounded budget in the pure core ----------------
sub(world,
"""export function danceCueAllowed(g) {
  return !!(g && g.episodeActions >= HUM_DANCE_ACTIONS && !g.firedThisEpisode && g.sessionShown < DANCE_CUE_CAP);
}""",
"""export function danceCueAllowed(g) {
  return !!(g && g.episodeActions >= HUM_DANCE_ACTIONS && !g.firedThisEpisode && g.sessionShown < DANCE_CUE_CAP);
}
// F-GAME-92 (EE 1611): the hum is BOUNDED. A phrase is one episode of
// accompanied action: after HUM_EPISODE_NOTE_CAP notes Joy rests for
// the rest of that episode instead of laddering on while the fox
// acts. Across a session she sings at most HUM_SESSION_NOTE_CAP
// notes in total, then rests for the session. 16 notes is a full
// ten-step ladder and half again — a normal stretch of accompanied
// play (the Hall exit, a surface roam) still hums end to end; what
// ends is the endless repeat. Session-scoped, never persisted —
// the DANCE_CUE_CAP discipline, applied to the hum itself.
export const HUM_EPISODE_NOTE_CAP = 16;
export const HUM_SESSION_NOTE_CAP = 48;
export function humBudgetAllowed(g) {
  return !!(g && !g.silenced && g.episodeNotes < HUM_EPISODE_NOTE_CAP && g.sessionNotes < HUM_SESSION_NOTE_CAP);
}""")

# ---------------- game3.js: hum glue state + tick ----------------
sub(game,
"""let humDanceFiredEpisode = false;
let danceCuesShown = 0;""",
"""let humDanceFiredEpisode = false;
let danceCuesShown = 0;
// F-GAME-92 (EE 1611): the hum's bounds and its hush — module state,
// session-scoped, never persisted (the danceCuesShown discipline).
let humEpisodeNotes = 0;
let humSessionNotes = 0;
let humSilenced = false;
let humNamedShown = false;
// The dismiss idiom reaches the hum: while an episode is sounding,
// Esc / the guide-line click / Enter set the latch and Joy stops —
// mid-episode included. With no episode live there is nothing to
// hush, and the latch stays unset, so an idle Esc keeps only its
// menu meaning and the hum can still begin later.
function humHush() {
  if (!humEpisodeActive || humSilenced) return false;
  humSilenced = true;
  return true;
}""")

sub(game,
"""  if (!humEpisodeActive) { humEpisodeActive = true; humEpisodeActions = 0; humDanceFiredEpisode = false; humNextNoteAt = 0; }""",
"""  if (!humEpisodeActive) { humEpisodeActive = true; humEpisodeActions = 0; humDanceFiredEpisode = false; humEpisodeNotes = 0; humNextNoteAt = 0; }""")

sub(game,
"""  if (!gate) return;
  if (danceCueAllowed({ episodeActions: humEpisodeActions, firedThisEpisode: humDanceFiredEpisode, sessionShown: danceCuesShown })) {
    humDanceFiredEpisode = true; danceCuesShown++;
    playBeat("BEAT-dance");
    toast(BEAT_LINES["BEAT-dance"], 4000);
  }
  if (now >= humNextNoteAt) {
    sfx.humTone(humNoteHz(humNoteStep++), { peak: 0.06, decay: Math.max(0.25, sched.noteLengthMs / 1000) });
    humNextNoteAt = now + sched.spacingMs;
  }""",
"""  if (!gate) return;
  if (!humBudgetAllowed({ silenced: humSilenced, episodeNotes: humEpisodeNotes, sessionNotes: humSessionNotes })) return;
  if (danceCueAllowed({ episodeActions: humEpisodeActions, firedThisEpisode: humDanceFiredEpisode, sessionShown: danceCuesShown })) {
    humDanceFiredEpisode = true; danceCuesShown++;
    playBeat("BEAT-dance");
    toast(BEAT_LINES["BEAT-dance"], 4000);
  }
  if (now >= humNextNoteAt) {
    if (!humNamedShown) {
      humNamedShown = true;
      toast("Joy is humming along with you, Fox \\u2014 she does that when you move. Press Esc to hush her.", 6500);
    }
    sfx.humTone(humNoteHz(humNoteStep++), { peak: 0.06, decay: Math.max(0.25, sched.noteLengthMs / 1000) });
    humEpisodeNotes++; humSessionNotes++;
    humNextNoteAt = now + sched.spacingMs;
  }""")

# ---------------- game3.js: cancel wiring (Esc / click / Enter) ----------------
sub(game,
"""    case "Escape":
      if (state.introOpen) closeIntroViewer(); else toggleMenu();
      break;""",
"""    case "Escape":
      humHush();
      if (state.introOpen) closeIntroViewer(); else toggleMenu();
      break;""")

sub(game,
"""$("guide-lines").addEventListener("click", () => { narration.skipLine(); });""",
"""$("guide-lines").addEventListener("click", () => { humHush(); narration.skipLine(); });""")

sub(game,
"""  if (e.code !== "Enter") return;
  if (e.target && (e.target.tagName === "INPUT" || e.target.tagName === "TEXTAREA")) return;
  const panel = $("guide");""",
"""  if (e.code !== "Enter") return;
  if (e.target && (e.target.tagName === "INPUT" || e.target.tagName === "TEXTAREA")) return;
  humHush();
  const panel = $("guide");""")

# ---------------- test3.mjs: imports + F-GAME-92 pins ----------------
sub(test,
"HUM_DANCE_ACTIONS, DANCE_CUE_CAP, humNoteHz, humMedianDeltaMs, humPhraseStep, humGateAllowed, danceCueAllowed,",
"HUM_DANCE_ACTIONS, DANCE_CUE_CAP, humNoteHz, humMedianDeltaMs, humPhraseStep, humGateAllowed, danceCueAllowed, HUM_EPISODE_NOTE_CAP, HUM_SESSION_NOTE_CAP, humBudgetAllowed,")

anchor = """// ---------- F-GAME-84 S1 (EE 1576): quest givers — the shared system + Seren ----------"""
new_section = """// ---------- F-GAME-92 (EE 1611): the hum is bounded, named, and hushable ----------
{
  const game = readFileSync(new URL("./game3.js", import.meta.url), "utf8");
  // (a) BOUND: a sustained-action run (one episode) is capped at the named bound.
  let runNotes = 0;
  while (humBudgetAllowed({ silenced: false, episodeNotes: runNotes, sessionNotes: runNotes })) runNotes++;
  check("F-GAME-92 pin: sustained-action hum run capped at HUM_EPISODE_NOTE_CAP", runNotes === HUM_EPISODE_NOTE_CAP && HUM_EPISODE_NOTE_CAP === 16);
  // (a) BOUND: across episodes the session total is capped too, then she rests.
  let sessNotes = 0, epNotes = 0;
  while (humBudgetAllowed({ silenced: false, episodeNotes: epNotes, sessionNotes: sessNotes })) { sessNotes++; epNotes++; if (epNotes >= HUM_EPISODE_NOTE_CAP) epNotes = 0; }
  check("F-GAME-92 pin: session hum total capped at HUM_SESSION_NOTE_CAP", sessNotes === HUM_SESSION_NOTE_CAP && HUM_SESSION_NOTE_CAP === 48);
  check("F-GAME-92 pin: budget still allows a normal stretch (first notes allowed)", humBudgetAllowed({ silenced: false, episodeNotes: 0, sessionNotes: 0 }) && humBudgetAllowed({ silenced: false, episodeNotes: 15, sessionNotes: 47 }));
  check("F-GAME-92 pin: humTick checks the budget before sounding", game.slice(game.indexOf("function humTick"), game.indexOf("function humTick") + 1200).includes("humBudgetAllowed"));
  check("F-GAME-92 pin: hum notes counted per episode and per session in humTick", game.includes("humEpisodeNotes++; humSessionNotes++;") && game.includes("humEpisodeNotes = 0; humNextNoteAt = 0;"));
  // (b) CANCEL: the latch refuses every further note, mid-episode included.
  check("F-GAME-92 pin: silenced latch refuses the hum at any count", !humBudgetAllowed({ silenced: true, episodeNotes: 0, sessionNotes: 0 }) && !humBudgetAllowed({ silenced: true, episodeNotes: 3, sessionNotes: 3 }));
  check("F-GAME-92 pin: humSilenced is a session latch, never persisted", game.includes("let humSilenced = false;") && !/LS\\.set\\([^)]*humSilenced/.test(game) && !/localStorage[^;]*humSilenced/.test(game));
  check("F-GAME-92 pin: humHush only latches while an episode is live", game.includes("function humHush()") && game.includes("if (!humEpisodeActive || humSilenced) return false;"));
  check("F-GAME-92 pin: Esc hushes first, menu behaviour unchanged after", game.includes('case "Escape":\\n      humHush();\\n      if (state.introOpen) closeIntroViewer(); else toggleMenu();'));
  check("F-GAME-92 pin: guide-line click (narration-skip idiom) also hushes", game.includes('$("guide-lines").addEventListener("click", () => { humHush(); narration.skipLine(); });'));
  check("F-GAME-92 pin: Enter (narration-skip idiom) also hushes", game.includes('humHush();\\n  const panel = $("guide");'));
  // (c) NAME: the naming toast fires exactly once per session, at the first note.
  check("F-GAME-92 pin: naming toast text appears exactly once in the game", game.split("Joy is humming along with you, Fox").length - 1 === 1);
  check("F-GAME-92 pin: naming toast names the hush input on the same surface", game.includes("Press Esc to hush her."));
  check("F-GAME-92 pin: naming toast guarded once per session, never persisted", game.includes("let humNamedShown = false;") && game.includes("if (!humNamedShown) {") && !/LS\\.set\\([^)]*humNamedShown/.test(game));
  check("F-GAME-92 pin: naming toast fires inside humTick at the note seam", game.slice(game.indexOf("function humTick"), game.indexOf("function humTick") + 1600).includes("Joy is humming along with you, Fox"));
  // (d) NEIGHBOURS: the once-only and delta legs of F-GAME-87 stand unweakened.
  check("F-GAME-92 pin: dance cap precedent untouched (DANCE_CUE_CAP still 2)", DANCE_CUE_CAP === 2 && danceCueAllowed({ episodeActions: 8, firedThisEpisode: false, sessionShown: 0 }) && !danceCueAllowed({ episodeActions: 9, firedThisEpisode: false, sessionShown: 2 }));
  check("F-GAME-92 pin: hum ladder untouched (step 9 is the top B, step 10 wraps to root)", Math.abs(humNoteHz(9) - 293.66 * 2) < 0.5 && Math.abs(humNoteHz(10) - humNoteHz(0)) < 0.01);
}


"""
sub(test, anchor, new_section + anchor)
print("ALL PATCHES APPLIED")
