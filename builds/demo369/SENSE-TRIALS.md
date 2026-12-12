# Can the fox read the world?

Open **Esc → Sense trials & previews**. Select an event, pick any signals you want to
rehearse, and choose **Practice**. Try contrasting Earth, Stone and Metal,
then listen to the difference between the first knock and the two later notes.
Leave fields blank to randomize them.

**Blind trial** draws six independent values. **Replay** repeats that exact
sample. Submit one choice for each channel. Only a completed blind round
changes the score. A miss reveals the expected value. Each effect turns on
when every channel has at least four hits in its latest five rounds. Two
misses on the same channel in that window close the gate again. You can
also turn off a recognized effect or reset its history.

## Playtest an unreleased effect

Pick one effect and check **Preview this unreleased effect for this session**.
For a quick test, pick Stride and walk with sound on. When the preview
indicator changes, reopen the panel. The first delivered cue stays pending
until you record or discard it. Answer each question from memory. Choose
**Didn't notice** for any signal you missed. There is no replay or unlock
credit for live observations.

Uncheck preview to stop, discard an unanswered cue and restore the normal
gate. Reloading also clears the mode and report. The report holds at most
20 observations, including build, event and presented versus perceived
signals. **Copy report** and **Open feedback** are separate actions. Paste
the report into the game's feedback page to share it, or copy it elsewhere
if that page is unavailable. No player name or automatic upload is included.

## What changed in demo369

The [EE 2817 amendment](../../nova-fox-restructure/immersion-gate-program-ee2816/AMENDMENT-EE2817.md)
recorded nine fully present features and a gap of 118 at that historical cut.
The current tree has since added numerous individual legs, through the row
11 portrait at EE 4193. Source pins can verify frame values, render sites and
audio calls. They cannot tell us what a player can distinguish. No new
population-wide presence count follows from those tests.

These ten optional effects use their existing event's scent class and measure.
The dial stays outside the crosshair. One sweep owns the mix at a time.
Events during a sweep update the next comparison without layering extra tones.

| Row | Event | Motion | Measure |
| --- | --- | --- | --- |
| 88 | Stride | Paw settles into place | Steps |
| 92 | Swing | Crescent sweeps across | Swings |
| 93 | Strike | Fracture expands and settles | Proximity |
| 100 | Fold | Fan opens | Staged controls |
| 106 | Press | Ripples spread | Presses |
| 112 | Fall | Chevron drops and compresses | Descent |
| 113 | Crossing | Horizons slide | Pull duration |
| 119 | Arrival | Constellation traces a route | Crossings |
| 10 | Portal | Prism turns | Portal digit sum |
| 11 | Portrait | Mask rises | Showings, capped at twelve |

Sight tracks the event count modulo four with a diamond. Touch uses the
opening thud, tap or ping. Smell uses the existing non-state scent palette.
Sound follows the change from the preceding measure. Taste uses three
fill bands. Time follows the interval between events. Reduced motion
suppresses the icon movement while retaining the clock. Muted or unavailable
game audio holds back the entire enhancement. Existing gameplay remains
available. Scores are local to the browser, player name and trial module
revision. Only the player can share the preview report.

## Adding a feature

Register each new player-facing feature in sense-trials.mjs with a numeric
row, a name, a unique vector path and a contact index. Give it a motion
in animateMark. In game3.js, route its event through a row handler.
Use the guard before any optional feature work, with a frame containing
scentClass and normalized fill. For example, after registering row 200:

```js
function row200BloomFire(frame) {
  if (!signalFoxSense(200, frame)) return;
  // F-GAME-200
  showBloom(frame);
}
```

Run `python3 build3.py --lite` with Node 24. Both build modes run
`node --test sense-trials.test.mjs`. The check compares hooks with the
registry, exercises all scent classes, and checks new numbered row handlers,
M4 material entries and F-GAME tags against the demo369 inventory including the upstream EE 4200 row 35 release.
Unmarked code outside those conventions still needs review. Keep the
original inventory fixed. The existing ten hooks leave pre-existing actions
intact. The separate producer hash checks reverse only the exact bundling
edits before comparing the historical bytes.

## Playtest before promotion

Test on speakers and headphones, on desktop and touch. Record misses by
channel for each effect. After calibration, ask the player to describe
the same signals during real events with the rest of the world audible.
The trial uses the same dial and audio renderer, with synthetic combinations
to prevent guessing from event identity. A pass measures that exercise.
It does not establish recognition under combat load or certify total
immersion. The 4/5 threshold is an initial design choice.
