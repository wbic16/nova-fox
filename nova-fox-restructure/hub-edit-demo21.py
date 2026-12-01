import pathlib
p = pathlib.Path("/home/wbic16/nf-repo/builds/demo21/cdp_test3.mjs")
s = p.read_text()

def rep(old, new, count=1):
    global s
    assert old in s, "NOT FOUND: " + old[:140]
    assert s.count(old) == count, f"COUNT {s.count(old)} != {count} for: {old[:140]}"
    s = s.replace(old, new)

# 1) demo21 private CDP port: 9369 (9361 is demo20's, 9353 demo14's,
#    9335 the shared sibling port that caused the EE 955 abort).
rep(
'const PORT = Number(process.env.NF_PORT || 9361); // demo14: a private port',
'const PORT = Number(process.env.NF_PORT || 9369); // demo21: its own private port (9361 is demo20\'s, 9353 demo14\'s) — demo14: a private port'
)

# 2) Viewport: pin 1280x800 before navigation. Diagnosis (a), EE 972
#    BUILD return: the hub Playwright Chromium's default headless
#    viewport is 780x380 (probe21.mjs, hub-side). The harness's
#    triangle vertices reach y=420 — outside a 380px-tall window, so
#    those mousemove events never reach the page (probe: 23 of 43
#    moves delivered), the stroke arrives truncated and unclosed,
#    and classifyStroke rightly returns null. The same small window
#    puts a HUD <p> (#readout subtree, a TOUCH_UI exception) under
#    the canvas centre, so world touch-drags are ignored (yaw 0->0).
#    Hatch's meta-chromium defaults larger, which hid this. Pinning
#    the viewport makes the geometry the checks were written for.
rep(
'''  await send("Page.enable");
  await send("Page.navigate", { url: URL });''',
'''  await send("Page.enable");
  await send("Emulation.setDeviceMetricsOverride", {
    width: 1280, height: 800, deviceScaleFactor: 1, mobile: false,
  });
  await send("Page.navigate", { url: URL });'''
)

# 3) Mouse gesture: denser, slower draw (realistic pacing) and poll
#    for the rift instead of one instant read.
rep(
'''    const steps = 14;
    for (let i = 0; i < steps; i++) {
      tri.push([x0 + (x1 - x0) * (i / steps), y0 + (y1 - y0) * (i / steps)]);
    }''',
'''    const steps = 20;
    for (let i = 0; i < steps; i++) {
      tri.push([x0 + (x1 - x0) * (i / steps), y0 + (y1 - y0) * (i / steps)]);
    }'''
)
rep(
'''  await mouse("mousePressed", tri[0][0], tri[0][1], "right", 2);
  for (const [x, y] of tri.slice(1)) {
    await mouse("mouseMoved", x, y, "none", 2);
    await sleep(16);
  }
  await mouse("mouseReleased", tri[tri.length - 1][0], tri[tri.length - 1][1], "right", 0);
  check("a drawn triangle opens the bridge rift (drawn, not keyed)",
    await evalJs("!!NOVA_FOX3.state.rift") === true);''',
'''  await mouse("mousePressed", tri[0][0], tri[0][1], "right", 2);
  for (const [x, y] of tri.slice(1)) {
    await mouse("mouseMoved", x, y, "none", 2);
    await sleep(25);
  }
  await mouse("mouseReleased", tri[tri.length - 1][0], tri[tri.length - 1][1], "right", 0);
  check("a drawn triangle opens the bridge rift (drawn, not keyed)",
    await waitFor("!!NOVA_FOX3.state.rift", 8000, "drawn rift opens"));'''
)

# 4) Touch look-drag: stepped moves with small delays instead of two
#    instant jumps (same total drag, same yaw assertion).
rep(
'''  const yawBefore = await evalJs("NOVA_FOX3.state.yaw");
  await touchEv("touchStart", [[canvasC.x, canvasC.y]]);
  await touchEv("touchMove", [[canvasC.x - 60, canvasC.y]]);
  await touchEv("touchMove", [[canvasC.x - 130, canvasC.y]]);
  await touchEv("touchEnd", []);''',
'''  const yawBefore = await evalJs("NOVA_FOX3.state.yaw");
  await touchEv("touchStart", [[canvasC.x, canvasC.y]]);
  for (let i = 1; i <= 10; i++) {
    await touchEv("touchMove", [[Math.round(canvasC.x - i * 13), canvasC.y]]);
    await sleep(40);
  }
  await touchEv("touchEnd", []);'''
)

# 5) Touch draw-arming / triangle / flute: poll for the same states
#    instead of single instant reads.
rep(
'''  await tap("t-draw");
  check("touch: the draw button arms the second instrument",
    await evalJs("NOVA_FOX3.touchState().mode") === "draw");''',
'''  await tap("t-draw");
  check("touch: the draw button arms the second instrument",
    await waitFor("NOVA_FOX3.touchState().mode === 'draw'", 6000, "touch draw armed"));'''
)
rep(
'''  await touchEv("touchStart", [tTriPts[0]]);
  for (const p of tTriPts.slice(1)) { await touchEv("touchMove", [p]); await sleep(16); }
  await touchEv("touchEnd", []);
  check("touch: a drawn triangle opens the bridge rift, and spends the arming",
    await evalJs("!!NOVA_FOX3.state.rift") === true &&
    await evalJs("NOVA_FOX3.touchState().mode") === null);''',
'''  await touchEv("touchStart", [tTriPts[0]]);
  for (const p of tTriPts.slice(1)) { await touchEv("touchMove", [p]); await sleep(25); }
  await touchEv("touchEnd", []);
  check("touch: a drawn triangle opens the bridge rift, and spends the arming",
    await waitFor("!!NOVA_FOX3.state.rift && NOVA_FOX3.touchState().mode === null",
      8000, "touch-drawn rift opens"));'''
)
# (flute check left as written: its drag already steps with sleeps;
#  its EE 972 failure follows the draw-arming failure above it.)

# 6) Idea flush (diagnosis b): the game's queues drain oldest-first
#    under ONE shared 115/min insert budget (game3.js insertBudget /
#    backendFlush: marks, board, eco, then ideas). By this section
#    the suite has queued ~125 marks; one backendFlush() spends the
#    whole budget on the first 115 log inserts (TEST evidence: log
#    inserts #11-#125, exactly 115) and the idea insert — last in
#    line — never lands in that call. Probe21 (fresh page, no marks
#    backlog) lands exactly one IDEA insert in one flush, so the
#    game code is right and the harness must keep flushing while
#    the 60 s budget window slides, exactly as the game's own 20 s
#    cycle does in real play. Assertions unchanged: exactly one
#    insert TO THE IDEAS COORD and a drained queue; the failure
#    detail now isolates inserts by coordinate too.
rep(
'''  await evalJs("localStorage.setItem('nova-phox-token', JSON.stringify('e2e-door-token'))");
  await evalJs("NOVA_FOX3.backendFlush()");
  check("idea door: signing in flushes exactly one insert to the ideas scroll",
    await evalJs("window.__ideaNet.inserts.filter(i => i.coord === '1.1.1/1.1.6/1.1.1').length") === 1 &&
    await evalJs("NOVA_FOX3.ideaState().queued") === 0,
    JSON.stringify(await evalJs("window.__ideaNet.inserts")));''',
'''  await evalJs("localStorage.setItem('nova-phox-token', JSON.stringify('e2e-door-token'))");
  let ideaFlushed = false;
  for (let i = 0; i < 40 && !ideaFlushed; i++) {
    await evalJs("NOVA_FOX3.backendFlush()");
    ideaFlushed =
      (await evalJs("window.__ideaNet.inserts.filter(i => i.coord === '1.1.1/1.1.6/1.1.1').length")) === 1 &&
      (await evalJs("NOVA_FOX3.ideaState().queued")) === 0;
    if (!ideaFlushed) await sleep(5000);
  }
  check("idea door: signing in flushes exactly one insert to the ideas scroll",
    ideaFlushed,
    "idea-coord inserts: " +
      JSON.stringify(await evalJs("window.__ideaNet.inserts.filter(i => i.coord === '1.1.1/1.1.6/1.1.1')")) +
      " queued=" + (await evalJs("NOVA_FOX3.ideaState().queued")) +
      " log-coord inserts=" +
      (await evalJs("window.__ideaNet.inserts.filter(i => i.coord === '1.1.1/1.1.1/1.1.1').length")));'''
)

# 7) Picked / shipped read-backs: re-flush while polling, so the
#    read-back has actually run before the state is judged (the
#    assertion itself is unchanged).
rep(
'''  await evalJs("NOVA_FOX3.backendFlush()");
  check("idea door: a picked STATUS on the chart reads back as taken up",''',
'''  for (let i = 0; i < 10; i++) {
    await evalJs("NOVA_FOX3.backendFlush()");
    if ((await evalJs("(NOVA_FOX3.ideaState().rows[0] || {}).status")) === "picked") break;
    await sleep(2000);
  }
  check("idea door: a picked STATUS on the chart reads back as taken up",'''
)
rep(
'''  await evalJs("NOVA_FOX3.backendFlush()");
  check("idea door: a shipped STATUS reads back as in the world, with its EE",''',
'''  for (let i = 0; i < 10; i++) {
    await evalJs("NOVA_FOX3.backendFlush()");
    if ((await evalJs("(NOVA_FOX3.ideaState().rows[0] || {}).status")) === "shipped") break;
    await sleep(2000);
  }
  check("idea door: a shipped STATUS reads back as in the world, with its EE",'''
)

p.write_text(s)
print("edit ok")
