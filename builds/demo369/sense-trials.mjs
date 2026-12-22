// One classification per channel, per presentation. No score pooling across rows.
export const foxSenses = (() => {
  // Paths use a 100-unit dial.
  const features = {
    88:  ["Stride · paw trail", "M37 57 Q50 33 63 57 Q74 74 50 67 Q26 74 37 57Z M32 49l-4-8 M43 40l-2-10 M57 40l2-10 M68 49l4-8", 1],
    92:  ["Swing · crescent", "M24 63 Q40 21 78 36 Q48 37 24 63Z M35 68 Q51 48 72 46", 2],
    93:  ["Strike · fracture", "M50 19 L54 42 73 31 59 48 80 54 57 56 52 80 45 58 23 66 40 51 27 37 46 43Z", 0],
    100: ["Fold · fan", "M50 74 L22 43 38 30 50 42 62 30 78 43Z M38 30L50 74 62 30 M50 42V74", 1],
    106: ["Press · ripples", "M50 43a7 7 0 1 0 .01 0 M38 38a17 17 0 1 0 24 0 M29 33a27 27 0 1 0 42 0", 2],
    112: ["Fall · shock front", "M50 21V58 M38 46L50 58 62 46 M25 56L37 67H63L75 56 M33 75H67", 0],
    113: ["Crossing · twin horizons", "M45 24Q11 50 45 76 M55 24Q89 50 55 76 M23 50H77 M64 40L77 50 64 60", 2],
    119: ["Arrival · constellation", "M22 60L37 42 53 56 70 33 M62 33H78 M70 25V41 M33 70Q50 60 67 70", 1],
    10:  ["Portal · prism", "M50 19L76 50 50 81 24 50Z M50 32L64 50 50 68 36 50Z M24 50H36 M64 50H76", 2],
    11:  ["Portrait · fox mask", "M23 27L43 38H57L77 27 70 58 50 75 30 58Z M35 49L44 54 M65 49L56 54 M46 64H54L50 68Z", 1],
  };
  const labels = ["Sight · diamond", "Touch · first knock", "Smell · halo",
                  "Sound · paired notes", "Taste · inner vessel", "Time · outer sweep"];
  const options = [
    ["Top", "Right", "Bottom", "Left"], ["Thud", "Tap", "Ping"],
    ["Ember","Earth","Metal","Stone","Rot","Growth","Cold","Water","Glimmer","Sweet"],
    ["Falling", "Level", "Rising"], ["Low", "Half", "High"], ["Quick", "Steady", "Long"]
  ];
  const classes = options[2].map(name => "S-" + name.toUpperCase());
  const valid = a => Array.isArray(a) && a.length === labels.length &&
    options.every((list,i) => Number.isInteger(a[i]) && a[i] >= 0 && a[i] < list.length);
  function scores(history) {
    if (!Array.isArray(history) || history.length > 5 ||
        !history.every(row => Array.isArray(row) && row.length === labels.length &&
          labels.every((_,i) => typeof row[i] === "boolean"))) return null;
    return labels.map((_,i) => history.filter(row => row[i]).length);
  }
  function passed(history) {
    const counts = scores(history);
    return !!counts && history.length === 5 && counts.every(n => n >= 4);
  }
  function grade(history, cue, answers) {
    if (!scores(history) || !valid(cue) || !valid(answers)) throw Error("Incomplete sense trial");
    return [...history.slice(-4), cue.map((v,i) => v === answers[i])];
  }
  // Live events carry their actual scent and measure. The dial counts events,
  // the interval sets sweep duration, and the notes track change in fill.
  function encode(id, frame, previous, now) {
    if (!Object.hasOwn(features,id) || !frame) return null;
    const smell = classes.indexOf(frame.scentClass);
    if (smell < 0 || !Number.isFinite(frame.fill)) return null;
    const fill = frame.fill;
    const elapsed = previous ? now - previous.at : Infinity;
    const star = previous ? (previous.star + 1) % 4 : 0;
    return {star, fill, at:now, cue:[star, features[id][2], smell,
      previous ? 1 + Math.sign(fill - previous.fill) : 1,
      fill < 1/3 ? 0 : fill < 2/3 ? 1 : 2, elapsed < 650 ? 0 : elapsed < 2000 ? 1 : 2]};
  }
  const durations = [800, 1500, 2400];
  // Each action has a different motion silhouette. Keep the measured rings fixed.
  function animateMark(ctx, id, phase) {
    const t = Math.min(1, phase * 2);
    const ease = (1-t)**3, pulse = Math.sin(Math.PI*t);
    ctx.translate(50,50);
    switch (+id) {
      case 88: ctx.translate(-8*ease, 12*ease); ctx.rotate(-0.3*ease); break;
      case 92: ctx.rotate(-1.4*ease); break;
      case 93: ctx.scale(1+0.14*pulse,1+0.14*pulse); break;
      case 100: ctx.scale(1-0.8*ease,1); break;
      case 106: ctx.scale(1-0.6*ease,1-0.6*ease); break;
      case 112: ctx.translate(0,-15*ease); ctx.scale(1,1-0.18*pulse); break;
      case 113: ctx.translate(-11*ease,0); break;
      case 119: ctx.setLineDash([240*t+1,300]); break;
      case 10: ctx.rotate(Math.PI*ease); ctx.scale(1-0.5*ease,1); break;
      case 11: ctx.scale(1,1-0.4*ease); ctx.translate(0,6*ease); break;
    }
    ctx.translate(-50,-50);
  }
  function play(canvas, id, cue, audio, palette) {
    const [star, knock, scent, notes, taste, time] = cue;
    const color = "#" + palette[classes[scent]].hex.toString(16).padStart(6,"0");
    const path = new Path2D(features[id][1]);
    const ctx = canvas.getContext("2d");
    const start = performance.now(), duration = durations[time], turn = 2*Math.PI;
    audio.tone([105,330,1080][knock], {type:["sine","triangle","sine"][knock],
      slide:[-60,-90,0][knock], peak:0.16, decay:[0.24,0.09,0.22][knock]});
    audio.tone(523, {type:"sine", delay:0.26, peak:0.09, decay:0.19});
    audio.tone([349,523,784][notes], {type:"sine", delay:0.48, peak:0.09, decay:0.23});
    const still = window.matchMedia?.("(prefers-reduced-motion: reduce)")?.matches;
    const diamond = new Path2D("M0 -49L6 -39 0 -29 -6 -39Z");
    function draw(now) {
      const p = Math.min(1, Math.max(0,(now-start)/duration));
      ctx.setTransform(canvas.width/100,0,0,canvas.height/100,0,0);
      ctx.clearRect(0,0,100,100);
      function arc(radius, fraction, ink, width) {
        ctx.beginPath();
        ctx.arc(50,50,radius,-turn/4,turn*(fraction-0.25));
        ctx.strokeStyle = ink;
        ctx.lineWidth = width;
        ctx.stroke();
      }
      const glow = ctx.createRadialGradient(50,50,6,50,50,48);
      glow.addColorStop(0,"#101829");
      glow.addColorStop(0.77,"#060d20");
      glow.addColorStop(1,color);
      ctx.beginPath();
      ctx.arc(50,50,43,0,turn);
      ctx.fillStyle = glow;
      ctx.fill();
      arc(39,1,color,6);
      arc(46,1,"#27334a",2);
      arc(46,p,"white",2);
      // The vessel fills from below. Its outline stays legible on bright terrain.
      ctx.save();
      ctx.beginPath();
      ctx.arc(50,50,34,0,turn);
      ctx.clip();
      ctx.fillStyle = color + "99";
      ctx.fillRect(15,[68,50,32][taste],70,70);
      ctx.restore();
      ctx.save();
      if (!still) animateMark(ctx,id,p);
      ctx.lineJoin = ctx.lineCap = "round";
      ctx.strokeStyle = "#081325";
      ctx.lineWidth = 5;
      ctx.stroke(path);
      ctx.strokeStyle = "white";
      ctx.lineWidth = 2;
      ctx.stroke(path);
      ctx.restore();
      ctx.save();
      ctx.translate(50,50);
      ctx.rotate(star*turn/4);
      ctx.fillStyle = "white";
      ctx.strokeStyle = "#091226";
      ctx.stroke(diamond);
      ctx.fill(diamond);
      ctx.restore();
      if (p < 1) raf = requestAnimationFrame(draw);
    }
    let raf;
    draw(start);
    return () => cancelAnimationFrame(raf);
  }
  return {features, labels, options, valid, scores, passed, grade, encode, play, durations};
})();

export function installFoxSenses(audio, palette, key) {
  const {features, labels, options, scores, passed, encode, grade, play, durations} = foxSenses;
  const get = id => document.getElementById("sense-" + id);
  const dialog = get("lab"), picker = get("feature"), form = get("form");
  const status = get("status"), message = get("message"), hud = get("hud");
  const histories = new Map(), previous = new Map(), enabled = new Set();
  let persistent = true;
  for (const [id,[name]] of Object.entries(features)) {
    picker.add(new Option(name,id));
    let record;
    try { record = JSON.parse(localStorage.getItem(key + id)); }
    catch { persistent = false; }
    const history = scores(record?.history) ? record.history : [];
    histories.set(id, history);
    if (passed(history) && record.enabled === true) enabled.add(id);
  }
  function save(id) {
    try {
      localStorage.setItem(key + id, JSON.stringify({history:histories.get(id), enabled:enabled.has(id)}));
    } catch { persistent = false; }
  }
  const fields = labels.map((label,i) => {
    const line = document.createElement("label");
    line.append(label);
    const field = document.createElement("select");
    field.required = true;
    field.add(new Option("Choose…",""));
    options[i].forEach((name,j) => field.add(new Option(name,String(j))));
    line.append(field);
    get("fields").append(line);
    return field;
  });
  // One session-only preview at a time. Freeze the first delivered cue so
  // another stride cannot replace the player's observation before review.
  const preview = get("preview"), beacon = get("beacon"), response = get("response");
  const hints = {
    88:"Walk until you hear a step.", 92:"Let auto-attack land a swing.",
    93:"Strike a target in range.", 100:"Toggle the More menu.",
    106:"Press the Run or Recall control.", 112:"Land after a fall that deals damage.",
    113:"Follow the Hall crossing to Best Willow.", 119:"Complete a rift transit.",
    10:"Travel using a portal code.", 11:"Encounter a new monster for its intro portrait."
  };
  const observations = [];
  let previewId = null, pending = null, previewPrevious = null, cancelPreview;
  const liveFields = labels.map((name,i) => {
    const line = document.createElement("label");
    line.append(name);
    const select = document.createElement("select");
    select.required = true;
    select.add(new Option("Choose…",""));
    select.add(new Option("Didn't notice","miss"));
    options[i].forEach((value,j) => select.add(new Option(value,String(j))));
    line.append(select);
    get("live-fields").append(line);
    return select;
  });
  function showPreview() {
    preview.checked = !!previewId;
    picker.disabled = !!previewId;
    get("training").hidden = !!previewId;
    response.hidden = !pending;
    beacon.hidden = !previewId;
    beacon.textContent = pending ? "Preview ready · Menu → Sense trials" :
      previewId ? "Preview · " + features[previewId][0] : "";
    get("preview-state").textContent = pending ?
      "What did you notice in play? Your answers won’t change unlock scores." :
      previewId ? "Play with sound on. " + (hints[previewId] || "") +
        " Return here after the first cue. Uncheck to stop or switch." :
      "Try a locked effect in play. No automatic sharing or score changes.";
    get("sharing").hidden = !observations.length;
    get("report").value = observations.join("\n\n");
    get("copy-state").textContent = "";
  }
  preview.onchange = () => {
    previewId = preview.checked ? picker.value : null;
    pending = previewPrevious = null;
    cancelPreview?.();
    cancelPreview = null;
    response.reset();
    clear();
    showPreview();
  };
  get("discard").onclick = () => {
    pending = null;
    response.reset();
    showPreview();
  };
  response.onsubmit = e => {
    e.preventDefault();
    if (!pending || !previewId || liveFields.some(f => !f.value)) return;
    const rows = liveFields.map((field,i) => {
      const seen = field.value === "miss" ? "unnoticed" : options[i][Number(field.value)];
      return labels[i] + " · " + options[i][pending[i]] + " → " + seen;
    });
    observations.push(["Nova Fox EE " + SHIP_EE + " · preview row " + previewId +
      " · " + features[previewId][0] + " · presented → perceived", ...rows].join("\n"));
    if (observations.length > 20) observations.shift();
    get("discard").onclick();
    get("copy-state").textContent = "Recorded locally. Return to play for another sample.";
  };
  get("copy").onclick = async () => {
    const report = get("report");
    try {
      await navigator.clipboard.writeText(report.value);
      get("copy-state").textContent = "Copied. Paste it on the feedback page.";
    } catch {
      report.select();
      get("copy-state").textContent = "Copy the selected report manually.";
    }
  };
  get("feedback").onclick = () => openFeedbackDoor();
  get("erase").onclick = () => { observations.length = 0; showPreview(); };
  showPreview();
  let trial, stop, readyTimer, liveTimer, liveUntil = 0;
  function refresh() {
    const id = picker.value, history = histories.get(id);
    const counts = scores(history);
    status.textContent = (passed(history) ? "Recognized" : "In training") +
      " · " + history.length + "/5 trials" + (persistent ? "" : " · This session only");
    get("enabled").disabled = !passed(history);
    get("enabled").checked = enabled.has(id);
    fields.forEach((field,i) => {
      field.parentNode.firstChild.data = labels[i] + "  " + counts[i] + "/" + history.length;
    });
  }
  function clear() {
    clearTimeout(readyTimer);
    stop?.();
    trial = null;
    get("sample").getContext("2d").clearRect(0,0,300,300);
    form.reset();
    get("check").disabled = get("replay").disabled = true;
    get("practice").disabled = get("start").disabled = false;
    message.textContent = "";
    refresh();
  }
  function audible() {
    return audio.ctx?.state === "running" && !audio.muted && audio.master?.gain.value > 0;
  }
  function present(practice) {
    if (!audible()) {
      message.textContent = "Enable game audio and try again. No score recorded.";
      return;
    }
    if (!trial) {
      // Separate from the world's seeded generator. Keep the same sample on replay.
      const random = crypto.getRandomValues(new Uint32Array(labels.length));
      trial = options.map((list,i) => practice && fields[i].value !== "" ?
        Number(fields[i].value) : random[i] % list.length);
    }
    const cue = trial;
    get("check").disabled = get("start").disabled = get("practice").disabled = get("replay").disabled = true;
    stop = play(get("sample"), picker.value, cue, audio, palette);
    message.textContent = practice ? "Practice · " + cue.map((v,i) => options[i][v]).join(" / ") :
      "Which six signals did you notice?";
    readyTimer = setTimeout(() => {
      if (practice) {
        trial = null;
        get("practice").disabled = get("start").disabled = false;
      } else {
        get("check").disabled = get("replay").disabled = false;
      }
    }, durations[cue[5]]);
  }
  function listen(practice) {
    audio.unlock();
    if (audio.ctx?.state === "suspended") {
      const id = picker.value;
      audio.ctx.resume().then(() => {
        if (dialog.open && picker.value === id && !get("start").disabled) present(practice);
      }).catch(() => { message.textContent = "Audio unavailable."; });
    } else present(practice);
  }
  get("start").onclick = () => { form.reset(); listen(false); };
  get("practice").onclick = () => listen(true);
  get("replay").onclick = () => present(false);
  form.onsubmit = event => {
    event.preventDefault();
    if (previewId || !trial || get("check").disabled) return;
    if (!audible()) { clear(); message.textContent = "Audio unavailable. Try again."; return; }
    const id = picker.value;
    const before = histories.get(id);
    const history = grade(before, trial, fields.map(field => Number(field.value)));
    histories.set(id, history);
    if (!passed(history)) enabled.delete(id);
    else if (!passed(before)) enabled.add(id);
    save(id);
    const misses = labels.flatMap((name,i) => history.at(-1)[i] ? [] : [name + " → " + options[i][trial[i]]]);
    clear();
    message.textContent = misses.length ? misses.join(" / ") : "All six recognized.";
  };
  picker.onchange = clear;
  get("enabled").onchange = () => {
    const id = picker.value;
    if (passed(histories.get(id)) && get("enabled").checked) enabled.add(id);
    else enabled.delete(id);
    save(id);
    refresh();
  };
  get("reset").onclick = () => {
    histories.set(picker.value, []);
    enabled.delete(picker.value);
    save(picker.value);
    clear();
  };
  document.getElementById("menu-senses").onclick = () => {
    clear();
    showPreview();
    dialog.showModal();
  };
  get("close").onclick = () => dialog.close();
  dialog.onclose = clear;
  // Native dialog input must not begin a look gesture or spend an action.
  for (const type of ["touchstart","touchmove","touchend","mousedown","mouseup","wheel"]) {
    dialog.addEventListener(type, e => e.stopPropagation());
  }
  // Native selects, Tab and Escape must not also operate the game behind the dialog.
  window.addEventListener("keydown", e => { if (dialog.open) e.stopImmediatePropagation(); }, true);
  return (row, frame) => {
    const id = String(row);
    if (dialog.open || !audible()) return false;
    const testing = id === previewId;
    if (testing ? pending : !enabled.has(id) || !passed(histories.get(id))) return false;
    const now = performance.now();
    const event = encode(id, frame, testing ? previewPrevious : previous.get(id), now);
    if (!event) return false;
    if (testing) previewPrevious = event;
    else previous.set(id,event);
    // A single dial owns the mix until its sweep ends.
    if (now < liveUntil) return false;
    const duration = durations[event.cue[5]];
    liveUntil = now + duration;
    hud.hidden = false;
    const stopDrawing = play(hud,id,event.cue,audio,palette);
    if (testing) {
      pending = event.cue;
      cancelPreview = () => {
        stopDrawing();
        clearTimeout(liveTimer);
        hud.hidden = true;
        liveUntil = 0;
      };
      showPreview();
    }
    clearTimeout(liveTimer);
    liveTimer = setTimeout(() => { hud.hidden = true; cancelPreview = null; },duration);
    return true;
  };
}
