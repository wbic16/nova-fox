// CLF probe tracer behaviour harness (renderer R3, queue 3.5, 4.1/4.8).
// Executes the real WASM exports: a probe ray deposits along its
// step sequence, the bounded budget caps rays per window and counts
// the skipped remainder, a zero-change trace traces nothing, and
// traced cells land in the bridge buffer in trace order.
// Usage: node clf-probe-test.mjs [wasm-path]
// Copyright (c) Phext, Inc.
import { readFileSync } from 'fs';
import { fileURLToPath } from 'url';
import { dirname, join } from 'path';
const wasmPath = process.argv[2] || join(dirname(fileURLToPath(import.meta.url)), 'nf_core_wasm.wasm');
const bytes = readFileSync(wasmPath);
const { instance } = await WebAssembly.instantiate(bytes, {});
const ex = instance.exports;
let pass = 0, fail = 0;
const t = (name, cond, extra='') => { if (cond) { pass++; console.log('PASS', name, extra); } else { fail++; console.log('FAIL', name, extra); } };
const near = (a,b) => Math.abs(a-b) < 1e-4;
t('exports present', ['clf_probe_set_budget','clf_probe_budget','clf_probe_used','clf_probe_remaining','clf_probe_traced','clf_probe_skipped','clf_probe_trace','clf_bridge_count','clf_bridge_cell_at','clf_bridge_light_at','clf_bridge_clear'].every(k => typeof ex[k]==='function'));
ex.clf_clear();
t('default budget is the bounded constant 64', ex.clf_probe_budget()===64 && ex.clf_probe_used()===0 && ex.clf_probe_traced()===0, `budget=${ex.clf_probe_budget()}`);
ex.clf_set_baseline(10,0,1.0); ex.clf_set_baseline(11,0,1.0); ex.clf_set_baseline(12,0,1.0);
t('set_budget opens a window', ex.clf_probe_set_budget(64)===64 && ex.clf_probe_remaining()===64);
const n1 = ex.clf_probe_trace(10, 1, 3, 0.6);
t('probe ray deposits along its step sequence', n1===3 && near(ex.clf_excess(10),0.6) && near(ex.clf_excess(11),0.6) && near(ex.clf_excess(12),0.6), `n=${n1}`);
t('probed light is sampled from the field', near(ex.clf_sample(11,0),1.6), `got ${ex.clf_sample(11,0)}`);
t('counters: traced / used measured, none skipped', ex.clf_probe_traced()===3 && ex.clf_probe_used()===3 && ex.clf_probe_skipped()===0 && ex.clf_probe_remaining()===61, `traced=${ex.clf_probe_traced()} used=${ex.clf_probe_used()}`);
t('bridge buffer carries traced cells in order as data', ex.clf_bridge_count()===3 && ex.clf_bridge_cell_at(0)===10 && ex.clf_bridge_cell_at(1)===11 && ex.clf_bridge_cell_at(2)===12 && near(ex.clf_bridge_light_at(0),1.6), `count=${ex.clf_bridge_count()}`);
const n2 = ex.clf_probe_trace(20, 2, 3, 0.5);
t('step/direction: ray visits start, start+step, start+2*step only', n2===3 && near(ex.clf_excess(20),0.5) && near(ex.clf_excess(22),0.5) && near(ex.clf_excess(24),0.5) && near(ex.clf_excess(21),0.0) && near(ex.clf_excess(23),0.0), `n=${n2}`);
const tr0 = ex.clf_probe_traced(), us0 = ex.clf_probe_used();
t('zero-change zero-trace: no amount traces nothing', ex.clf_probe_trace(40,1,4,0.0)===0 && ex.clf_probe_traced()===tr0 && ex.clf_probe_used()===us0 && near(ex.clf_excess(40),0.0));
t('zero-change zero-trace: no steps / no step traces nothing', ex.clf_probe_trace(40,1,0,0.5)===0 && ex.clf_probe_trace(40,0,4,0.5)===0 && ex.clf_probe_traced()===tr0 && ex.clf_probe_used()===us0);
ex.clf_probe_set_budget(2);
const n3 = ex.clf_probe_trace(30, 1, 5, 0.25);
t('bounded budget: rays capped at budget, remainder skipped and counted', n3===2 && ex.clf_probe_used()===2 && ex.clf_probe_remaining()===0 && ex.clf_probe_skipped()===3, `n=${n3} skipped=${ex.clf_probe_skipped()}`);
t('bounded budget: only traced cells received light', near(ex.clf_excess(30),0.25) && near(ex.clf_excess(31),0.25) && near(ex.clf_excess(32),0.0) && near(ex.clf_excess(34),0.0));
t('exhausted window traces nothing more', ex.clf_probe_trace(50,1,2,0.5)===0 && near(ex.clf_excess(50),0.0) && ex.clf_probe_skipped()===5, `skipped=${ex.clf_probe_skipped()}`);
ex.clf_probe_set_budget(8);
t('new window (staggered refresh slice) restores the allowance', ex.clf_probe_used()===0 && ex.clf_probe_trace(50,1,2,0.5)===2 && near(ex.clf_excess(50),0.5) && near(ex.clf_excess(51),0.5));
t('reuse measured: field samples still counted as reuse', ex.clf_samples() > 0 && ex.clf_reuse() === ex.clf_samples(), `samples=${ex.clf_samples()} reuse=${ex.clf_reuse()}`);
console.log(`CLF-PROBE-TEST ${pass} passed, ${fail} failed`);
process.exit(fail ? 1 : 0);
