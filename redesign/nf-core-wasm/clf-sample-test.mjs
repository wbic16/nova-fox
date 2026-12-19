// CLF sampling-surfaces behaviour harness (renderer R5, queue 3.5,
// 4.4/4.10/4.9). Executes the real WASM exports: materials modulate
// sampled field light (once per call), unregistered kinds are the
// identity, glass glint samples the field once per call modulated
// by the glass factor, zero probe rays are traced across all
// sampling, reuse == samples, and the 4.9 evidence accessors report
// the measured counters.
// Usage: node clf-sample-test.mjs [wasm-path]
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
t('exports present', ['clf_register_material','clf_material_count','clf_material_modulation','clf_sample_material','clf_set_glass_factor','clf_glass_factor','clf_glass_glint','clf_evidence_samples','clf_evidence_reuse','clf_evidence_traced_delta','clf_evidence_budget_honoured','clf_evidence_verdict'].every(k => typeof ex[k]==='function'));
// Worked example: baseline 1.0 at phase 0 + lamp deposit 0.5 = 1.5 stored light.
ex.clf_clear();
ex.clf_set_baseline(10,0,1.0);
ex.clf_deposit_lamp(10,0.5);
ex.clf_set_baseline(10,1,4.0);
const traced0 = ex.clf_probe_traced();
let surf = 0;
// Materials (4.4)
t('register material kind 7', ex.clf_register_material(7,2.0)===0 && ex.clf_material_count()===1 && near(ex.clf_material_modulation(7),2.0));
t('unregistered material is identity 1.0', near(ex.clf_material_modulation(999),1.0));
let sBefore = ex.clf_samples();
const m1 = ex.clf_sample_material(10,0,7); surf++;
t('material modulation applied to sampled field light (1.5 x 2.0 = 3.0)', near(m1,3.0), `got=${m1}`);
t('material sample samples the field exactly once', ex.clf_samples()-sBefore===1, `delta=${ex.clf_samples()-sBefore}`);
sBefore = ex.clf_samples();
const m2 = ex.clf_sample_material(10,0,999); surf++;
t('identity material returns sampled light unchanged (1.5)', near(m2,1.5) && ex.clf_samples()-sBefore===1, `got=${m2}`);
t('re-register updates modulation, count unchanged', ex.clf_register_material(7,0.5)===0 && ex.clf_material_count()===1 && near(ex.clf_material_modulation(7),0.5));
const m3 = ex.clf_sample_material(10,0,7); surf++;
t('updated modulation applied (1.5 x 0.5 = 0.75)', near(m3,0.75), `got=${m3}`);
const m4 = ex.clf_sample_material(10,1,999); surf++;
t('phase selects phased baseline in surface sample (4.0 + 0.5 = 4.5)', near(m4,4.5), `got=${m4}`);
// Glass & post (4.10)
t('glass factor default is 1.0 after clear', near(ex.clf_glass_factor(),1.0));
sBefore = ex.clf_samples();
const g1 = ex.clf_glass_glint(10,0); surf++;
t('glass glint at default factor returns sampled light (1.5), one field sample', near(g1,1.5) && ex.clf_samples()-sBefore===1, `got=${g1}`);
t('set glass factor', near(ex.clf_set_glass_factor(0.25),0.25) && near(ex.clf_glass_factor(),0.25));
sBefore = ex.clf_samples();
const g2 = ex.clf_glass_glint(10,0); surf++;
t('glass glint modulated by glass factor (1.5 x 0.25 = 0.375), one field sample', near(g2,0.375) && ex.clf_samples()-sBefore===1, `got=${g2}`);
// Zero-trace + reuse
t('zero probe rays traced across all sampling', ex.clf_probe_traced()===traced0, `traced=${ex.clf_probe_traced()} before=${traced0}`);
t('reuse measured: reuse == samples after sampling', ex.clf_reuse()===ex.clf_samples() && ex.clf_samples()===surf, `samples=${ex.clf_samples()} reuse=${ex.clf_reuse()} surf=${surf}`);
// Evidence (4.9)
t('evidence samples matches surface calls served', ex.clf_evidence_samples()===surf, `ev=${ex.clf_evidence_samples()} surf=${surf}`);
t('evidence reuse matches measured field reuse counter', ex.clf_evidence_reuse()===ex.clf_reuse());
t('evidence traced delta is zero (measured)', ex.clf_evidence_traced_delta()===0);
t('evidence budget honoured and verdict pass', ex.clf_evidence_budget_honoured()===1 && ex.clf_evidence_verdict()===1);
t('drawn set untouched by sampling surfaces', ex.draw_count()===0, `draw=${ex.draw_count()}`);
console.log(`CLF-SAMPLE-TEST ${pass} passed, ${fail} failed`);
process.exit(fail ? 1 : 0);
