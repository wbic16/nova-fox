// CLF cull/batch behaviour harness (renderer R4, queue 3.5, 4.2/4.3).
// Executes the real WASM exports: field-aware culling on precomputed
// keys keeps in-view lit cells near-to-far and culls outside-view
// and zero-light cells (counted); draw-list batching groups by
// (field cell, material) and samples the field once per batch, not
// per item; the drawn set from cull_batch is byte-identical after
// both; and a cull+batch traces zero probe rays.
// Usage: node clf-cull-batch-test.mjs [wasm-path]
// Copyright (c) Phext, Inc.
import { readFileSync } from 'fs';
import { fileURLToPath } from 'url';
import { dirname, join } from 'path';
const wasmPath = process.argv[2] || join(dirname(fileURLToPath(import.meta.url)), 'nf_core_wasm.wasm');
const bytes = readFileSync(wasmPath);
const { instance } = await WebAssembly.instantiate(bytes, {});
const ex = instance.exports;
const mem = ex.memory;
let pass = 0, fail = 0;
const t = (name, cond, extra='') => { if (cond) { pass++; console.log('PASS', name, extra); } else { fail++; console.log('FAIL', name, extra); } };
const near = (a,b) => Math.abs(a-b) < 1e-4;
t('exports present', ['clf_assign_cell','clf_assigned_cell','clf_cull_cells','clf_cull_count','clf_cull_cell_at','clf_cull_light_at','clf_kept_count','clf_culled_count','clf_batch_field','clf_batch_count','clf_batch_cell_at','clf_batch_material_at','clf_batch_items_at','clf_batch_light_at','clf_batch_samples'].every(k => typeof ex[k]==='function'));
// --- Cull leg (4.2) ---
ex.clf_clear();
ex.clf_set_baseline(10,0,1.0);
ex.clf_set_baseline(11,0,0.5); ex.clf_deposit_lamp(11,0.5);
ex.clf_set_baseline(20,0,0.0);
ex.clf_set_baseline(30,0,2.0);
const kept1 = ex.clf_cull_cells(10, 5, 0);
t('cull keeps in-view lit cells only', kept1===2 && ex.clf_cull_count()===2 && ex.clf_kept_count()===2, `kept=${kept1}`);
t('cull buffer ordered near-to-far by precomputed key', ex.clf_cull_cell_at(0)===10 && ex.clf_cull_cell_at(1)===11, `cells=${ex.clf_cull_cell_at(0)},${ex.clf_cull_cell_at(1)}`);
t('cull buffer carries stored light per kept cell', near(ex.clf_cull_light_at(0),1.0) && near(ex.clf_cull_light_at(1),1.0), `lights=${ex.clf_cull_light_at(0)},${ex.clf_cull_light_at(1)}`);
t('outside-view cells culled and counted', ex.clf_culled_count()===2, `culled=${ex.clf_culled_count()}`);
const kept2 = ex.clf_cull_cells(10, 25, 0);
t('zero-light cell inside the view is culled (light cannot reach the view)', kept2===3 && ex.clf_cull_cell_at(0)===10 && ex.clf_cull_cell_at(1)===11 && ex.clf_cull_cell_at(2)===30 && ex.clf_culled_count()===3, `kept=${kept2} culled=${ex.clf_culled_count()}`);
t('phase selects the phased baseline in the cull', (()=>{ ex.clf_set_baseline(12,1,3.0); const k0 = ex.clf_cull_cells(10,5,0); const c0 = ex.clf_cull_count(); const k1 = ex.clf_cull_cells(10,5,1); return k0===2 && c0===2 && k1===2 && ex.clf_cull_cell_at(1)===12 && near(ex.clf_cull_light_at(1),3.0); })());
// --- Batch leg (4.3) over the real draw list ---
ex.clear_entities(); ex.clf_clear();
ex.clf_set_baseline(10,0,1.0); ex.clf_set_baseline(11,0,2.0);
const e0 = ex.spawn_entity(0,0,0, 0,0,0, 1, 1, 0);
const e1 = ex.spawn_entity(1,0,0, 0,0,0, 1, 2, 0);
const e2 = ex.spawn_entity(2,0,0, 0,0,0, 1, 1, 0);
const e3 = ex.spawn_entity(3,0,0, 0,0,0, 1, 1, 0);
const e4 = ex.spawn_entity(500,0,0, 0,0,0, 1, 0, 0);
t('assign field cells to entities', ex.clf_assign_cell(e0,10)===10 && ex.clf_assign_cell(e1,10)===10 && ex.clf_assign_cell(e2,10)===10 && ex.clf_assign_cell(e3,11)===11 && ex.clf_assigned_cell(e3)===11 && ex.clf_assign_cell(999,10)===-1);
const dc = ex.cull_batch(0,0,0,10);
t('cull_batch drawn set is the 4 in-view entities', dc===4 && ex.draw_count()===4, `dc=${dc}`);
const drawBefore = Array.from(new Float32Array(mem.buffer, ex.draw_ptr(), dc*8));
const tracedBefore = ex.clf_probe_traced(), samplesBefore = ex.clf_samples();
const nb = ex.clf_batch_field(0);
t('batch groups by field cell and material', nb===3 && ex.clf_batch_count()===3, `batches=${nb}`);
t('batch order is first-appearance: (10,mat1) (11,mat1) (10,mat2)', ex.clf_batch_cell_at(0)===10 && ex.clf_batch_material_at(0)===1 && ex.clf_batch_cell_at(1)===11 && ex.clf_batch_material_at(1)===1 && ex.clf_batch_cell_at(2)===10 && ex.clf_batch_material_at(2)===2);
t('batch item counts carry the whole group', ex.clf_batch_items_at(0)===2 && ex.clf_batch_items_at(1)===1 && ex.clf_batch_items_at(2)===1, `counts=${ex.clf_batch_items_at(0)},${ex.clf_batch_items_at(1)},${ex.clf_batch_items_at(2)}`);
t('batch samples the field once per batch, not per item', ex.clf_batch_samples()===3 && (ex.clf_samples()-samplesBefore)===3, `batchSamples=${ex.clf_batch_samples()} fieldDelta=${ex.clf_samples()-samplesBefore}`);
t('batch light is the sampled field light for its cell', near(ex.clf_batch_light_at(0),1.0) && near(ex.clf_batch_light_at(1),2.0) && near(ex.clf_batch_light_at(2),1.0));
const drawAfter = Array.from(new Float32Array(mem.buffer, ex.draw_ptr(), ex.draw_count()*8));
t('drawn set unchanged by batching', ex.draw_count()===4 && drawBefore.length===drawAfter.length && drawBefore.every((v,i)=>v===drawAfter[i]));
ex.clf_cull_cells(10, 5, 0);
const drawAfterCull = Array.from(new Float32Array(mem.buffer, ex.draw_ptr(), ex.draw_count()*8));
t('drawn set unchanged by the field cull', ex.draw_count()===4 && drawBefore.every((v,i)=>v===drawAfterCull[i]));
t('zero-change zero-trace: cull+batch traced no probe rays', ex.clf_probe_traced()===tracedBefore, `traced=${ex.clf_probe_traced()}`);
t('reuse measured: batch samples served from stored light', ex.clf_reuse()===ex.clf_samples() && ex.clf_samples()>0, `samples=${ex.clf_samples()} reuse=${ex.clf_reuse()}`);
console.log(`CLF-CULL-BATCH-TEST ${pass} passed, ${fail} failed`);
process.exit(fail ? 1 : 0);
