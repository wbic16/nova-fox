// Nova Fox stage 4: correctness tests + bench for Kernel 1.8 Queues.
// Copyright (c) Phext, Inc.
// In-repo home since EE 5583 (panel fix F5): formerly /tmp/nfstage4.mjs,
// run by unit-gate.sh from here - no /tmp copies, no path rewriting.
import { Router, Lane, LANE, FLAG, LEGACY_MAP } from './kernel-1.8-queues.mjs';
import { performance } from 'node:perf_hooks';
let fails = 0; const ok = (cond, name) => { console.log((cond ? 'PASS ' : 'FAIL ') + name); if (!cond) fails++; };

// FIFO + wraparound
{ const r = new Router(8); const seen = []; r.register(1, LANE.INPUT, FLAG.NONE, (o,s,t,a)=>seen.push(a));
  for (let i=0;i<20;i++){ r.send(1,0,0,i); r.drainInput(); } ok(seen.length===20 && seen.every((v,i)=>v===i), 'FIFO wraparound 20 through cap-8 ring'); }
// Coalesce: latest wins, one slot
{ const r = new Router(64); const seen=[]; r.register(2, LANE.PERSIST, FLAG.COALESCE, (o,s,t,a)=>seen.push(a));
  for (let i=0;i<10;i++) r.send(2,0,0,i); const n=r.drainPersist();
  ok(n===1 && seen[0]===9 && r.lanes[LANE.PERSIST].stats.coalesced===9, 'coalesce latest-wins (10 sends -> 1 drain, value 9)'); }
// One-shots never coalesce, never drop silently: full ring returns false
{ const r = new Router(4); r.register(3, LANE.SENSE, FLAG.ONESHOT, ()=>{});
  const res=[0,0,0,0,0].map(()=>r.send(3,0,0,1)); ok(res.join()=== 'true,true,true,true,false' && r.drainSense()===4, 'oneshot full-ring surfaces false, all 4 drain'); }
// Telemetry never queues
{ const r = new Router(64); r.register(4, LANE.SYNC, FLAG.TELEMETRY, ()=>{ throw new Error('telemetry handler must not run'); });
  ok(r.send(4,0,0,1)===false && r.lanes[LANE.SYNC].count===0, 'telemetry never queues'); }
// Sync cadence gate
{ const r = new Router(64); let got=0; r.register(5, LANE.SYNC, FLAG.NONE, ()=>got++);
  r.send(5,0,0,1); let drained=0; for(let i=0;i<5;i++) drained+=r.drainSync(); ok(drained===0 && got===0, 'sync holds before cadence');
  drained=r.drainSync(); ok(drained===1 && got===1, 'sync drains on 6th step (cadence)'); }
// Phase gating: Sense does not drain via Input
{ const r = new Router(64); let got=0; r.register(6, LANE.SENSE, FLAG.NONE, ()=>got++); r.send(6,0,0,1);
  r.drainInput(); ok(got===0, 'sense not drained at input phase'); r.drainSense(); ok(got===1, 'sense drains after snapshot gate'); }
// Legacy map covers census queues, all in 4 lanes
ok(LEGACY_MAP.length===16 && new Set(LEGACY_MAP.map(x=>x[1])).size<=4, `legacy collapse: ${LEGACY_MAP.length} named queues -> 4 lanes`);
// No .shift() in the router source (checked by runner via grep, reported separately)

// ---- Bench: same workload through three routers ----
const N = 200000, OPS = 64;
function benchRing(){ const r=new Router(4096); let sum=0; const hs=[];
  for(let o=0;o<OPS;o++){ r.register(o, LANE.INPUT, FLAG.NONE, (op,s,t,a)=>{ sum+=a; }); }
  const t0=performance.now(); let sent=0;
  for(let i=0;i<N;i++){ if(r.send(i%OPS,1,2,i,0,0)) sent++; if((i&1023)===1023) r.drainInput(); }
  r.drainInput(); const t1=performance.now(); return {ns:(t1-t0)*1e6/N, sent, sum}; }
function benchMap(){ const q=[]; const handlers={}; let sum=0;
  for(let o=0;o<OPS;o++) handlers['op'+o]=(m)=>{ sum+=m.a0; };
  const t0=performance.now();
  for(let i=0;i<N;i++){ q.push({name:'op'+(i%OPS), source:1, target:2, a0:i, a1:0, a2:0}); if((i&1023)===1023){ while(q.length){ const m=q.shift(); handlers[m.name](m); } } }
  while(q.length){ const m=q.shift(); handlers[m.name](m); } const t1=performance.now(); return {ns:(t1-t0)*1e6/N, sum}; }
function benchEvent(){ const et=new EventTarget(); let sum=0;
  for(let o=0;o<OPS;o++) et.addEventListener('op'+o, e=>{ sum+=e.detail.a0; });
  const t0=performance.now();
  for(let i=0;i<N;i++){ et.dispatchEvent(new CustomEvent('op'+(i%OPS), {detail:{source:1,target:2,a0:i}})); }
  const t1=performance.now(); return {ns:(t1-t0)*1e6/N, sum}; }
// warmup + 3 runs, report median
const med=a=>a.sort((x,y)=>x-y)[1];
const ring=[], map=[], ev=[];
for(let k=0;k<3;k++){ ring.push(benchRing()); map.push(benchMap()); ev.push(benchEvent()); }
const R=med(ring.map(x=>x.ns)), M=med(map.map(x=>x.ns)), E=med(ev.map(x=>x.ns));
console.log(`BENCH n=${N} median-of-3: ring=${R.toFixed(1)} ns/msg | string-map+object+shift=${M.toFixed(1)} ns/msg | EventTarget+CustomEvent=${E.toFixed(1)} ns/msg`);
console.log(`BENCH ratios: ring is ${(M/R).toFixed(2)}x string-map, ${(E/R).toFixed(2)}x EventTarget`);
ok(ring[0].sent>0 && ring[0].sum===map[0].sum, 'bench workloads equivalent (same delivered sum)');
console.log(fails===0 ? 'ALL TESTS PASS' : `${fails} FAILURES`);
process.exit(fails===0?0:1);
