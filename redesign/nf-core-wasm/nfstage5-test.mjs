// Stage 5 verification — run on quacked-hill against the installed WASM.
// node nfstage5-test.mjs <wasm-path> <phext-path> [expected-scroll-count]
// The expected count is derived, never pinned (panel fix F7): the unit
// gate passes the count the canonical merge builder computed from the
// phext; a standalone run computes it from the phext bytes (below).
import { readFileSync } from 'fs';
const [wasmPath, phextPath, expectedArg] = process.argv.slice(2);
const bytes = readFileSync(wasmPath);
const { instance } = await WebAssembly.instantiate(bytes, {});
const ex = instance.exports, mem = ex.memory;
const enc = new TextEncoder(), dec = new TextDecoder();
let pass = 0, fail = 0;
const t = (name, cond, extra = '') => { if (cond) { pass++; console.log('PASS', name, extra); } else { fail++; console.log('FAIL', name, extra); } };
const write = (ptr, s) => { const b = enc.encode(s); new Uint8Array(mem.buffer, ptr, b.length).set(b); return b.length; };
const writeIn = (s) => { const b = enc.encode(s); const rc = ex.in_reserve(b.length); if (rc !== 0) throw new Error('in_reserve rc=' + rc); new Uint8Array(mem.buffer, ex.in_ptr(), b.length).set(b); return b.length; };
const writeScroll = (s) => { const b = enc.encode(s); const rc = ex.scroll_reserve(b.length); if (rc !== 0) throw new Error('scroll_reserve rc=' + rc); new Uint8Array(mem.buffer, ex.scroll_ptr(), b.length).set(b); return b.length; };
const readOut = (n) => dec.decode(new Uint8Array(mem.buffer, ex.out_ptr(), n));
// Non-empty scroll count from raw phext bytes: the coordinate state
// machine over the real phext breaks (0x01, 0x1F, 0x1E, 0x1D, 0x1C,
// 0x1A, 0x19, 0x18, 0x17). Mirrors merge-build.py's explode, lengths only.
const BREAK_LEVEL = new Map([[0x01, 0], [0x1f, 1], [0x1e, 2], [0x1d, 3], [0x1c, 4], [0x1a, 5], [0x19, 6], [0x18, 7], [0x17, 8]]);
function countNonEmptyScrolls(buf) {
  const seen = new Map();
  const coord = [1, 1, 1, 1, 1, 1, 1, 1, 1];
  let cur = 0;
  const flush = () => { seen.set(coord.join(','), cur); cur = 0; };
  for (const b of buf) {
    const lvl = BREAK_LEVEL.get(b);
    if (lvl !== undefined) { flush(); coord[lvl]++; for (let j = lvl + 1; j < 9; j++) coord[j] = 1; }
    else cur++;
  }
  flush();
  let n = 0;
  for (const v of seen.values()) if (v > 0) n++;
  return n;
}

// --- A. phext verbs on a synthetic phext
const syn = 'alpha\x17beta\x18gamma'; // scroll, scroll, section->scroll
let n = writeIn(syn);
t('synthetic scroll_count=3', ex.scroll_count(n) === 3, `got ${ex.scroll_count(n)}`);
let cl = write(ex.coord_ptr(), '1.1.1/1.1.1/1.1.1');
let fl = ex.fetch_scroll(n, cl);
t('fetch 1.1.1/1.1.1/1.1.1 = alpha', readOut(fl) === 'alpha', JSON.stringify(readOut(fl)));
cl = write(ex.coord_ptr(), '1.1.1/1.1.1/1.1.2');
fl = ex.fetch_scroll(n, cl);
t('fetch 1.1.1/1.1.1/1.1.2 = beta', readOut(fl) === 'beta', JSON.stringify(readOut(fl)));
// replace beta -> BETA2, then fetch it back out of the RESULT phext
cl = write(ex.coord_ptr(), '1.1.1/1.1.1/1.1.2');
const sl = writeScroll('BETA2');
const rl = ex.replace_scroll(n, cl, sl);
const replaced = readOut(rl);
t('replace returns a phext', rl > 0 && replaced.includes('BETA2') && replaced.includes('alpha'));
n = writeIn(replaced);
fl = ex.fetch_scroll(n, cl);
t('fetch after replace = BETA2', readOut(fl) === 'BETA2', JSON.stringify(readOut(fl)));
t('count unchanged after replace', ex.scroll_count(n) === 3);
// insert a new scroll at 1.1.1/1.1.1/1.1.4 into the synthetic, count grows
cl = write(ex.coord_ptr(), '1.1.1/1.1.1/1.1.4');
const il = ex.insert_scroll(n, cl, writeScroll('delta'));
const inserted = readOut(il);
t('insert returns a phext with delta', il > 0 && inserted.includes('delta'));
n = writeIn(inserted);
t('count after insert = 4', ex.scroll_count(n) === 4, `got ${ex.scroll_count(n)}`);
// next_scroll from the start coordinate
n = writeIn(syn);
cl = write(ex.coord_ptr(), '1.1.1/1.1.1/1.1.1');
const nl = ex.next_scroll(n, cl);
const nxt = readOut(nl);
t('next_scroll returns coord+alpha', nxt.startsWith('1.1.1/1.1.1/1.1.1') && nxt.includes('alpha'), JSON.stringify(nxt.slice(0, 40)));
// phext_index: one index scroll per input scroll, holding the byte
// offset of that scroll in the input (alpha@0, beta@6, gamma@11).
const ixl = ex.phext_index(n);
const idxText = readOut(ixl);
const ni = write(ex.in_ptr(), idxText);
t('phext_index: one scroll per scroll', ixl > 0 && ex.scroll_count(ni) === 3, `index bytes=${ixl}`);
cl = write(ex.coord_ptr(), '1.1.1/1.1.1/1.1.1');
let fo = ex.fetch_scroll(ni, cl);
t('phext_index: offset of alpha = 0', readOut(fo) === '0', `got ${JSON.stringify(readOut(fo))}`);
cl = write(ex.coord_ptr(), '1.1.1/1.1.1/1.1.2');
fo = ex.fetch_scroll(ni, cl);
t('phext_index: offset of beta = 6', readOut(fo) === '6', `got ${JSON.stringify(readOut(fo))}`);
cl = write(ex.coord_ptr(), '1.1.1/1.1.1/1.2.1');
fo = ex.fetch_scroll(ni, cl);
t('phext_index: offset of gamma = 11', readOut(fo) === '11', `got ${JSON.stringify(readOut(fo))}`);

// --- A2. phext verbs on the real nova-fox.phext
const real = readFileSync(phextPath);
if (ex.in_reserve(real.length) !== 0) throw new Error('in_reserve real rc!=0');
new Uint8Array(mem.buffer, ex.in_ptr(), real.length).set(real);
const expected = expectedArg !== undefined ? Number(expectedArg) : countNonEmptyScrolls(real);
t(`real phext scroll_count=${expected}`, ex.scroll_count(real.length) === expected, `got ${ex.scroll_count(real.length)}`);
cl = write(ex.coord_ptr(), '1.1.1/1.1.1/1.1.1');
fl = ex.fetch_scroll(real.length, cl);
t('real home scroll fetched, non-empty', fl > 100, `bytes=${fl} head=${JSON.stringify(readOut(fl).slice(0, 60))}`);
// phext_index on the real phext: one index scroll per scroll, home at 0
const rixl = ex.phext_index(real.length);
const ridxText = readOut(rixl);
const rni = write(ex.in_ptr(), ridxText);
t('phext_index: real index count matches', rixl > 0 && ex.scroll_count(rni) === expected, `index bytes=${rixl} count=${ex.scroll_count(rni)}`);
cl = write(ex.coord_ptr(), '1.1.1/1.1.1/1.1.1');
const rfo = ex.fetch_scroll(rni, cl);
t('phext_index: real offset of home = 0', readOut(rfo) === '0', `got ${JSON.stringify(readOut(rfo))}`);


// --- A3. cap unleashed: >4.2 MB round-trips, >1 GB refused, errors distinct
t('max_phext_bytes = 1 GB (libphext 0.6.9)', ex.max_phext_bytes() === 1000000000, `got ${ex.max_phext_bytes()}`);
const big = new Uint8Array(real.length * 2 + 1);
big.set(real, 0); big[real.length] = 0x17; big.set(real, real.length + 1);
t('synthetic big phext exceeds the old 4,200,000 cap', big.length > 4200000, `bytes=${big.length}`);
const brc = ex.in_reserve(big.length);
t('in_reserve accepts >old-cap input', brc === 0, `rc=${brc}`);
new Uint8Array(mem.buffer, ex.in_ptr(), big.length).set(big);
const bigExpected = expected * 2;
t(`big phext scroll_count = ${bigExpected}`, ex.scroll_count(big.length) === bigExpected, `got ${ex.scroll_count(big.length)}`);
cl = write(ex.coord_ptr(), '1.1.1/1.1.1/1.1.1');
const bfl = ex.fetch_scroll(big.length, cl);
const rfl = ex.fetch_scroll(real.length, cl);
t('big phext home fetch matches real home fetch', bfl > 100 && bfl === rfl && readOut(bfl) === readOut(rfl), `big=${bfl} real=${rfl}`);
t('in_reserve refuses 1,000,000,001 without allocating', ex.in_reserve(1000000001) === -1, `rc=${ex.in_reserve(1000000001)}`);
t('scroll_count over-cap length = ERR_INPUT_OVER_CAP (-1)', ex.scroll_count(1000000001) === -1, `got ${ex.scroll_count(1000000001)}`);
t('scroll_reserve refuses over-cap scroll', ex.scroll_reserve(1000000001) === -1, `rc=${ex.scroll_reserve(1000000001)}`);
// empty result (0) is distinguishable from error (<0): fetch a coordinate with no scroll
n = writeIn(syn);
cl = write(ex.coord_ptr(), '9.9.9/9.9.9/9.9.9');
const efl = ex.fetch_scroll(n, cl);
t('empty fetch returns 0, not an error code', efl === 0, `got ${efl}`);
// invalid UTF-8 is refused explicitly, never lossy-decoded
if (ex.in_reserve(1) !== 0) throw new Error('in_reserve 1 rc!=0');
new Uint8Array(mem.buffer, ex.in_ptr(), 1).set([0xff]);
t('invalid UTF-8 input = ERR_INVALID_UTF8 (-3)', ex.scroll_count(1) === -3, `got ${ex.scroll_count(1)}`);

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
