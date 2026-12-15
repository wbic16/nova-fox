import { test } from "node:test";
import assert from "node:assert/strict";
import { foxSenses as gate, installFoxSenses } from "./sense-trials.mjs";
import { SCENT_CLASSES } from "./world.js";
import { verifyCoverage } from "./sense-gate.mjs";

const cue = [0,0,0,0,0,0];
const perfect = Array.from({length:5},()=>cue.map(()=>true));
test("each channel independently blocks and restores the rolling gate", () => {
  for (let i=0;i<6;i++) {
    const wrong = cue.with(i,1);
    const once = gate.grade(perfect,cue,wrong);
    assert.ok(gate.passed(once));
    let history = gate.grade(once,cue,wrong);
    assert.equal(gate.passed(history),false);
    for (let n=0;n<4;n++) history=gate.grade(history,cue,cue);
    assert.ok(gate.passed(history));
  }
});
test("incomplete, missing, stale and malformed evidence fail closed", () => {
  for (const bad of [null, [], perfect.slice(1), [...perfect,...perfect], perfect.with(2,[true]),
    perfect.with(2,cue),perfect.with(2,null)]) assert.equal(gate.passed(bad),false);
  assert.throws(()=>gate.grade([],cue,[0]));
  assert.throws(()=>gate.grade([],cue,cue.with(3,3)));
  assert.equal(gate.encode(999,{},null,0),null);
  assert.equal(gate.encode(88,{scentClass:"S-DANGER",fill:0},null,0),null);
});
test("real frames distinguish measure, change, cadence and scent", () => {
  const a=gate.encode(88,{scentClass:"S-WATER",fill:0.1},null,10);
  const b=gate.encode(88,{scentClass:"S-STONE",fill:0.9},a,210);
  const c=gate.encode(88,{scentClass:"S-GROWTH",fill:0.5},b,1300);
  assert.deepEqual(a.cue,[0,1,7,1,0,2]);
  assert.deepEqual(b.cue,[1,1,3,2,2,0]);
  assert.deepEqual(c.cue,[2,1,5,0,1,1]);
});
test("practice, replay, scoring, reset, mute, restore and live dispatch", t => {
  const elements = {}, storage = new Map(), tones=[], paths=[];
  const context = new Proxy({createRadialGradient:()=>({addColorStop(){}}),
    stroke:path=>{if(path)paths.push(path.d)}}, {get:(o,k)=>o[k]??(()=>{})});
  function element() {
    return {width:300,addEventListener(){},children:[],firstChild:{},getContext:()=>context,
      add(o){this.value ??=o.value},append(o){if(typeof o==="object"){o.parentNode=this;this.children.push(o)}},
      showModal(){this.open=true},close(){this.open=false;this.onclose()},reset(){}};
  }
  const el = id => elements[id] ??= element();
  const get = id => el("sense-"+id);
  const audio={ctx:{state:"running"},master:{gain:{value:1}},unlock(){},tone(hz){tones.push(hz)}};
  const frame={scentClass:"S-EMBER",fill:0.5};
  let opened=0;
  let clock = 100;
  t.mock.method(performance,"now",()=>clock);
  const mocks={
    SHIP_EE:"4200",openFeedbackDoor:()=>opened++,
    document:{getElementById:el,createElement:element},window:{addEventListener(){}},
    Option:class {constructor(name,value){this.value=value}},
    Path2D:class {constructor(d){this.d=d}},
    localStorage:{getItem:k=>storage.get(k)??null,setItem:(k,v)=>storage.set(k,v)},
    requestAnimationFrame:()=>1,cancelAnimationFrame:()=>{},setTimeout:fn=>fn(),clearTimeout:()=>{}
  };
  for(const [k,v] of Object.entries(mocks)) {
    const saved=globalThis[k];
    globalThis[k]=v;
    t.after(()=>{if(saved===undefined) delete globalThis[k]; else globalThis[k]=saved});
  }
  t.mock.method(crypto,"getRandomValues", a=>a.fill(0));
  const boot=()=>installFoxSenses(audio,SCENT_CLASSES,"test.");
  const fire=boot();
  const open=()=>el("menu-senses").onclick();
  open();
  // Live preview bypasses only the chosen dial and cannot earn blind credit.
  assert.equal(get("preview").checked,false);
  get("feature").value="88";
  get("preview").checked=true;
  get("preview").onchange();
  assert.equal(get("training").hidden,true);
  assert.equal(fire(88,frame),false);
  get("close").onclick();
  assert.equal(fire(92,frame),false);
  audio.muted=true;
  assert.equal(fire(88,frame),false);
  audio.muted=false;
  assert.equal(fire(88,frame),true);
  assert.equal(get("response").hidden,false);
  clock += 3000;
  assert.equal(fire(88,{scentClass:"S-WATER",fill:1}),false);
  open();
  const answers=get("live-fields").children.map(line=>line.children[0]);
  get("response").onsubmit({preventDefault(){}});
  assert.equal(get("sharing").hidden,true);
  answers.forEach(f=>f.value="miss");
  get("response").onsubmit({preventDefault(){}});
  const report=get("report").value;
  assert.match(report,/EE 4200 · preview row 88/);
  assert.equal(report.match(/unnoticed/g).length,6);
  assert.match(report,/Ember → unnoticed/);
  assert.doesNotMatch(report,/test\./);
  assert.equal(storage.size,0);
  assert.equal(opened,0);
  get("feedback").onclick();
  assert.equal(opened,1);
  get("erase").onclick();
  assert.equal(get("report").value,"");
  get("preview").checked=false;
  get("preview").onchange();
  assert.equal(get("feature").disabled,false);
  assert.equal(get("training").hidden,false);
  get("close").onclick();
  assert.equal(fire(88,frame),false);
  open();
  const fields=get("fields").children.map(line=>line.children[0]);
  for(const [id,[,path]] of Object.entries(gate.features)){
    get("feature").value=id;
    get("feature").onchange();
    fields[2].value="7";
    get("practice").onclick();
    assert.match(get("message").textContent,/Water/);
    assert.ok(paths.includes(path));
    assert.match(get("message").textContent,/Practice/);
    assert.equal(storage.size,0);
  }
  get("feature").value="88";
  get("feature").onchange();
  for(let i=0;i<5;i++) {
    get("start").onclick();
    assert.doesNotMatch(get("message").textContent,/Ember/);
    assert.equal(get("enabled").disabled,true);
    const sample=tones.slice(-3);
    get("replay").onclick();
    assert.deepEqual(tones.slice(-3),sample);
    fields.forEach(f=>f.value="0");
    get("form").onsubmit({preventDefault(){}});
  }
  assert.equal(get("enabled").checked,true);
  assert.equal(fire(88,frame),false);
  get("close").onclick();
  assert.equal(fire(92,frame),false);
  audio.muted=true;
  assert.equal(fire(88,frame),false);
  audio.muted=false;
  assert.ok(fire(88,frame));
  assert.equal(fire(88,frame),false);
  const restored=boot();
  assert.ok(restored(88,frame));
  open();
  get("reset").onclick();
  get("close").onclick();
  assert.equal(boot()(88,frame),false);
});
test("undeclared features cannot silently join the current row pipeline", () => {
  assert.throws(()=>verifyCoverage("function row900NewFire(frame) {\n  paint();\n}"), /recognition guard/);
  assert.throws(()=>verifyCoverage('900: { fam: "M4-F1" }'), /Ungated/);
  assert.throws(()=>verifyCoverage("// F-GAME-900"), /No guarded/);
});
