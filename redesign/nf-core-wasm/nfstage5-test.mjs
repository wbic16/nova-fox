// Stage 5 verification — run on quacked-hill against the installed WASM.
// node nfstage5-test.mjs <wasm-path> <phext-path>
import { readFileSync } from 'fs';
const [wasmPath, phextPath] = process.argv.slice(2);
const bytes = readFileSync(wasmPath);
const { instance } = await WebAssembly.instantiate(bytes, {});
const ex = instance.exports, mem = ex.memory;
const enc = new TextEncoder(), dec = new TextDecoder();
let pass = 0, fail = 0;
const t = (name, cond, extra = '') => { if (cond) { pass++; console.log('PASS', name, extra); } else { fail++; console.log('FAIL', name, extra); } };
const write = (ptr, s) => { const b = enc.encode(s); new Uint8Array(mem.buffer, ptr, b.length).set(b); return b.length; };
const readOut = (n) => dec.decode(new Uint8Array(mem.buffer, ex.out_ptr(), n));

// --- A. phext verbs on a synthetic phext
const syn = 'alpha\x17beta\x18gamma'; // scroll, scroll, section->scroll
let n = write(ex.in_ptr(), syn);
t('synthetic scroll_count=3', ex.scroll_count(n) === 3, `got ${ex.scroll_count(n)}`);
let cl = write(ex.coord_ptr(), '1.1.1/1.1.1/1.1.1');
let fl = ex.fetch_scroll(n, cl);
t('fetch 1.1.1/1.1.1/1.1.1 = alpha', readOut(fl) === 'alpha', JSON.stringify(readOut(fl)));
cl = write(ex.coord_ptr(), '1.1.1/1.1.1/1.1.2');
fl = ex.fetch_scroll(n, cl);
t('fetch 1.1.1/1.1.1/1.1.2 = beta', readOut(fl) === 'beta', JSON.stringify(readOut(fl)));
// replace beta -> BETA2, then fetch it back out of the RESULT phext
cl = write(ex.coord_ptr(), '1.1.1/1.1.1/1.1.2');
const sl = write(ex.scroll_ptr(), 'BETA2');
const rl = ex.replace_scroll(n, cl, sl);
const replaced = readOut(rl);
t('replace returns a phext', rl > 0 && replaced.includes('BETA2') && replaced.includes('alpha'));
n = write(ex.in_ptr(), replaced);
fl = ex.fetch_scroll(n, cl);
t('fetch after replace = BETA2', readOut(fl) === 'BETA2', JSON.stringify(readOut(fl)));
t('count unchanged after replace', ex.scroll_count(n) === 3);
// insert a new scroll at 1.1.1/1.1.1/1.1.4 into the synthetic, count grows
cl = write(ex.coord_ptr(), '1.1.1/1.1.1/1.1.4');
const il = ex.insert_scroll(n, cl, write(ex.scroll_ptr(), 'delta'));
const inserted = readOut(il);
t('insert returns a phext with delta', il > 0 && inserted.includes('delta'));
n = write(ex.in_ptr(), inserted);
t('count after insert = 4', ex.scroll_count(n) === 4, `got ${ex.scroll_count(n)}`);
// next_scroll from the start coordinate
n = write(ex.in_ptr(), syn);
cl = write(ex.coord_ptr(), '1.1.1/1.1.1/1.1.1');
const nl = ex.next_scroll(n, cl);
const nxt = readOut(nl);
t('next_scroll returns coord+alpha', nxt.startsWith('1.1.1/1.1.1/1.1.1') && nxt.includes('alpha'), JSON.stringify(nxt.slice(0, 40)));

// --- A2. phext verbs on the real nova-fox.phext
const real = readFileSync(phextPath);
new Uint8Array(mem.buffer, ex.in_ptr(), real.length).set(real);
t('real phext scroll_count=3575', ex.scroll_count(real.length) === 3575, `got ${ex.scroll_count(real.length)}`);
cl = write(ex.coord_ptr(), '1.1.1/1.1.1/1.1.1');
fl = ex.fetch_scroll(real.length, cl);
t('real home scroll fetched, non-empty', fl > 100, `bytes=${fl} head=${JSON.stringify(readOut(fl).slice(0, 60))}`);

// --- B/C. Step/Timing + Render/Cull/Batch, state in linear memory
ex.clear_entities(); ex.reset_clock();
const a = ex.spawn_entity(0, 0, 0, 60, 0, 0, 1, 2, 1);   // moves +x 1/step, mat 2
const b = ex.spawn_entity(3, 0, 0, 0, 0, 0, 1, 1, 9);    // mat 1 scent 9
const c = ex.spawn_entity(4, 0, 0, 0, 0, 0, 1, 1, 2);    // mat 1 scent 2 (nearer than b? dist 4 > 3)
const d = ex.spawn_entity(500, 0, 0, 0, 0, 0, 1, 0, 0);  // outside view radius
t('spawned 4 entities', [a, b, c, d].join() === '0,1,2,3' && ex.entity_count() === 4);
let dc = ex.cull_batch(0, 0, 0, 10);
t('cull excludes far entity: draw=3', dc === 3 && ex.draw_count() === 3, `got ${dc}`);
const draw = new Float32Array(mem.buffer, ex.draw_ptr(), dc * 8);
const ids = [draw[0], draw[8], draw[16]];
t('batch order material,scent,dist = [c,b,a]', ids.join() === '2,1,0', `got ${ids.join()}`);
// frame(): one crossing — 50ms at 60Hz fixed step = 3 steps; a moves 3 units
const before = ex.step_count();
dc = ex.frame(0, 0, 0, 10, 50);
t('frame ran 3 fixed steps', ex.step_count() - before === 3, `steps=${ex.step_count() - before}`);
const pos = new Float32Array(mem.buffer, ex.pos_ptr(), 3);
t('entity a integrated to x=3', Math.abs(pos[0] - 3) < 1e-4, `x=${pos[0]}`);
t('twelfth in 1..=12', ex.twelfth() >= 1 && ex.twelfth() <= 12, `=${ex.twelfth()}`);
// timing cap: a 1000ms frame drops excess steps instead of spiralling
const db = ex.dropped_steps();
ex.frame(0, 0, 0, 10, 1000);
t('oversized frame drops steps', ex.dropped_steps() > db, `dropped=${ex.dropped_steps()}`);

console.log(`RESULT ${pass} passed, ${fail} failed`);
process.exit(fail ? 1 : 0);
