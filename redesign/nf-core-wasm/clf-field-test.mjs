// CLF field behaviour harness (renderer R2, queue 3.5, module 4.5).
// Executes the real WASM exports: deposits grow stored light, phase
// selects the phased baseline, decay moves stored light toward the
// phased baseline and stops there, deposits accumulate, and sampling
// is read-only (zero-change returns stored light unchanged).
// Usage: node clf-field-test.mjs [wasm-path]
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
t('exports present', ['clf_clear','clf_set_baseline','clf_baseline','clf_deposit_lamp','clf_deposit_spark','clf_sample','clf_decay','clf_excess','clf_cell_count','clf_samples','clf_reuse'].every(k => typeof ex[k]==='function'));
ex.clf_clear();
t('empty field: sample unknown cell = 0', ex.clf_sample(7,0)===0);
t('set_baseline returns a slot', ex.clf_set_baseline(7,0,1.0) >= 0 && ex.clf_set_baseline(7,1,2.0) >= 0 && ex.clf_set_baseline(7,2,3.0) >= 0);
t('phase selects the phased value (phase 0)', near(ex.clf_sample(7,0),1.0), `got ${ex.clf_sample(7,0)}`);
t('phase selects the phased value (phase 1)', near(ex.clf_sample(7,1),2.0), `got ${ex.clf_sample(7,1)}`);
t('phase selects the phased value (phase 2)', near(ex.clf_sample(7,2),3.0), `got ${ex.clf_sample(7,2)}`);
const d1 = ex.clf_deposit_lamp(7, 0.5);
t('lamp deposit grows stored light', near(d1,0.5) && near(ex.clf_excess(7),0.5) && near(ex.clf_sample(7,0),1.5), `excess=${ex.clf_excess(7)} sample=${ex.clf_sample(7,0)}`);
const d2 = ex.clf_deposit_spark(7, 0.25);
t('second deposit (spark) accumulates', near(d2,0.75) && near(ex.clf_sample(7,1),2.75), `excess=${ex.clf_excess(7)}`);
const s1 = ex.clf_sample(7,1), s2 = ex.clf_sample(7,1);
t('zero-change sampling returns stored light unchanged', near(s1,s2) && near(ex.clf_excess(7),0.75), `s1=${s1} s2=${s2}`);
t('reuse measured: samples counted and served from store', ex.clf_samples() > 0 && ex.clf_reuse() === ex.clf_samples(), `samples=${ex.clf_samples()} reuse=${ex.clf_reuse()}`);
const after1 = ex.clf_decay(7,1,0.25);
t('decay moves stored light toward the phased baseline', near(after1,2.5) && near(ex.clf_excess(7),0.5), `got ${after1}`);
const after2 = ex.clf_decay(7,1,10.0);
t('decay stops at the phased baseline (no overshoot)', near(after2,2.0) && near(ex.clf_excess(7),0.0), `got ${after2}`);
const after3 = ex.clf_decay(7,1,1.0);
t('decay at baseline stays at baseline', near(after3,2.0), `got ${after3}`);
t('cells are keyed separately', (()=>{ ex.clf_set_baseline(9,0,4.0); ex.clf_deposit_lamp(9,1.0); return near(ex.clf_sample(9,0),5.0) && near(ex.clf_sample(7,0),1.0); })());
console.log(`CLF-FIELD-TEST ${pass} passed, ${fail} failed`);
process.exit(fail ? 1 : 0);
