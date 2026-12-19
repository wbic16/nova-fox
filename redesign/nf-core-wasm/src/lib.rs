// Nova Fox — Rust/WASM layer (stage 5 of the redesign).
// Copyright (c) Phext, Inc.
//
// One WASM module, three parts:
//   A. libphext wrapper — dynamic-buffer ABI (extends the EE 5555 feasibility
//      wrapper, which had scroll_count + phext_index, with the remaining
//      verbs: fetch, replace, insert, next_scroll).
//   B. Step/Timing (modules 5.1 Step, 5.8 Timing) — Rust owns the clock:
//      a fixed-step scheduler with a twelfths stage counter. No JS timers
//      on this path.
//   C. Render Core / Cull / Batch (modules 4.1, 4.2, 4.3) — entity state
//      lives in WASM linear memory as structure-of-arrays; the snapshot
//      gate is the JS<->WASM boundary and `frame()` is the ONE crossing
//      per frame: camera + frame dt in, sorted draw list out.
//
// Phext ABI buffers:
//   IN    — phext text written by JS            (in_ptr)
//   OUT   — result text written by Rust         (out_ptr)
//   CBUF  — coordinate string, e.g. "1.1.1/1.1.1/1.1.1" (coord_ptr)
//   SBUF  — scroll text argument for replace/insert     (scroll_ptr)
// IN / OUT / SBUF are dynamically sized: JS calls in_reserve(n) /
// scroll_reserve(n) before writing, the buffer grows to exactly n bytes,
// and emit() grows OUT to exactly the result size. The bound is
// libphext's MAX_PHEXT_BYTES (1 GB) — a limit, never an allocation.
// Phext verbs return i32: >0 = OUT byte length, 0 = legitimately empty
// result, <0 = error (see the ERR_* constants below). Nothing is
// silently truncated.

use libphext::phext;

// ---------------------------------------------------------------- A. phext
// Error codes for the phext verbs (negative, mutually distinguishable):
pub const ERR_INPUT_OVER_CAP: i32 = -1; // input length > MAX_PHEXT_BYTES
pub const ERR_OUTPUT_OVER_CAP: i32 = -2; // result length > MAX_PHEXT_BYTES
pub const ERR_INVALID_UTF8: i32 = -3; // input bytes are not valid UTF-8
pub const ERR_NOT_RESERVED: i32 = -4; // length beyond the reserved buffer

const CCAP: usize = 128;
static mut INBUF: Vec<u8> = Vec::new();
static mut OUTBUF: Vec<u8> = Vec::new();
static mut SBUF: Vec<u8> = Vec::new();
static mut CBUF: [u8; CCAP] = [0; CCAP];

fn reserve(buf: &mut Vec<u8>, len: usize) -> i32 {
    if !phext::phext_within_cap(len) { return ERR_INPUT_OVER_CAP; }
    buf.resize(len, 0);
    0
}

/// Grow IN to exactly len bytes so JS can write the phext text at
/// in_ptr(). Returns 0 on success, ERR_INPUT_OVER_CAP when len exceeds
/// MAX_PHEXT_BYTES (refused before any allocation is attempted).
#[no_mangle]
pub extern "C" fn in_reserve(len: usize) -> i32 { unsafe { reserve(&mut INBUF, len) } }

/// Grow SBUF to exactly len bytes for the scroll argument at
/// scroll_ptr(). Same contract as in_reserve.
#[no_mangle]
pub extern "C" fn scroll_reserve(len: usize) -> i32 { unsafe { reserve(&mut SBUF, len) } }

/// The library cap this ABI answers to: phext::MAX_PHEXT_BYTES.
#[no_mangle]
pub extern "C" fn max_phext_bytes() -> u32 { phext::MAX_PHEXT_BYTES as u32 }

#[no_mangle]
pub extern "C" fn in_ptr() -> *mut u8 { unsafe { INBUF.as_mut_ptr() } }
#[no_mangle]
pub extern "C" fn out_ptr() -> *mut u8 { unsafe { OUTBUF.as_mut_ptr() } }
#[no_mangle]
pub extern "C" fn coord_ptr() -> *mut u8 { unsafe { CBUF.as_mut_ptr() } }
#[no_mangle]
pub extern "C" fn scroll_ptr() -> *mut u8 { unsafe { SBUF.as_mut_ptr() } }

fn buf_text(buf: &Vec<u8>, len: usize) -> Result<String, i32> {
    if !phext::phext_within_cap(len) { return Err(ERR_INPUT_OVER_CAP); }
    if len > buf.len() { return Err(ERR_NOT_RESERVED); }
    String::from_utf8(buf[..len].to_vec()).map_err(|_| ERR_INVALID_UTF8)
}
fn input(len: usize) -> Result<String, i32> { unsafe { buf_text(&INBUF, len) } }
fn scroll_arg(len: usize) -> Result<String, i32> { unsafe { buf_text(&SBUF, len) } }
fn coord_arg(len: usize) -> Result<phext::Coordinate, i32> {
    if len > CCAP { return Err(ERR_NOT_RESERVED); }
    let s = unsafe { String::from_utf8(CBUF[..len].to_vec()).map_err(|_| ERR_INVALID_UTF8)? };
    Ok(phext::to_coordinate(&s))
}
fn emit(s: &str) -> i32 {
    let b = s.as_bytes();
    if !phext::phext_within_cap(b.len()) { return ERR_OUTPUT_OVER_CAP; }
    unsafe {
        OUTBUF.resize(b.len(), 0);
        OUTBUF[..b.len()].copy_from_slice(b);
    }
    b.len() as i32
}

/// Number of scrolls in the phext text in IN[..len].
/// Returns the count, or a negative ERR_* code.
#[no_mangle]
pub extern "C" fn scroll_count(len: usize) -> i32 {
    match input(len) {
        Ok(text) => phext::phokenize(&text).len() as i32,
        Err(e) => e,
    }
}

/// Index of the phext text in IN[..len] -> OUT, returns byte length.
#[no_mangle]
pub extern "C" fn phext_index(len: usize) -> i32 {
    match input(len) {
        Ok(text) => emit(&phext::index(&text)),
        Err(e) => e,
    }
}

/// fetch: scroll at CBUF coordinate -> OUT.
#[no_mangle]
pub extern "C" fn fetch_scroll(len: usize, clen: usize) -> i32 {
    let text = match input(len) { Ok(t) => t, Err(e) => return e };
    let coord = match coord_arg(clen) { Ok(c) => c, Err(e) => return e };
    emit(&phext::fetch(&text, coord))
}

/// replace: scroll at CBUF coordinate with SBUF text -> full phext in OUT.
#[no_mangle]
pub extern "C" fn replace_scroll(len: usize, clen: usize, slen: usize) -> i32 {
    let text = match input(len) { Ok(t) => t, Err(e) => return e };
    let coord = match coord_arg(clen) { Ok(c) => c, Err(e) => return e };
    let scroll = match scroll_arg(slen) { Ok(s) => s, Err(e) => return e };
    emit(&phext::replace(&text, coord, &scroll))
}

/// insert: SBUF text at CBUF coordinate -> full phext in OUT.
#[no_mangle]
pub extern "C" fn insert_scroll(len: usize, clen: usize, slen: usize) -> i32 {
    let text = match input(len) { Ok(t) => t, Err(e) => return e };
    let coord = match coord_arg(clen) { Ok(c) => c, Err(e) => return e };
    let scroll = match scroll_arg(slen) { Ok(s) => s, Err(e) => return e };
    emit(&phext::insert(text, coord, &scroll))
}

/// next_scroll: first scroll at/after CBUF coordinate in IN text ->
/// OUT as "<coordinate>\n<scroll text>".
#[no_mangle]
pub extern "C" fn next_scroll(len: usize, clen: usize) -> i32 {
    let text = match input(len) { Ok(t) => t, Err(e) => return e };
    let coord = match coord_arg(clen) { Ok(c) => c, Err(e) => return e };
    let (ps, _next, _remaining) = phext::next_scroll(&text, coord);
    emit(&format!("{}\n{}", ps.coord.to_string(), ps.scroll))
}

// ------------------------------------------------------- B/C. sim + render
pub const ECAP: usize = 1024;
static mut POS: [f32; ECAP * 3] = [0.0; ECAP * 3];
static mut VEL: [f32; ECAP * 3] = [0.0; ECAP * 3];
static mut RAD: [f32; ECAP] = [0.0; ECAP];
static mut MAT: [u16; ECAP] = [0; ECAP];
static mut SCENT: [u16; ECAP] = [0; ECAP];
static mut ALIVE: [u8; ECAP] = [0; ECAP];
static mut NENT: usize = 0;
// Draw list record: 8 f32 slots [id, x, y, z, radius, material, scent, dist]
static mut DRAW: [f32; ECAP * 8] = [0.0; ECAP * 8];
// F8 cull scratch (panel fix F8): the visible-index list and the per-entity
// precomputed distance keys live in static memory, sized by ECAP. cull_batch
// writes them in place; nothing in the cull path allocates per frame.
static mut VIS: [usize; ECAP] = [0; ECAP];
static mut DKEY: [f32; ECAP] = [0.0; ECAP];
static mut NDRAW: usize = 0;

// Step/Timing state (5.1 / 5.8): Rust owns the clock.
const STEP_MS: f64 = 1000.0 / 60.0; // fixed 60 Hz step
const MAX_STEPS_PER_FRAME: u32 = 5;
static mut STEP_COUNT: u64 = 0;
static mut ACC_MS: f64 = 0.0;
static mut DROPPED: u64 = 0;

#[no_mangle]
pub extern "C" fn pos_ptr() -> *mut f32 { unsafe { POS.as_mut_ptr() } }
#[no_mangle]
pub extern "C" fn draw_ptr() -> *mut f32 { unsafe { DRAW.as_mut_ptr() } }
#[no_mangle]
pub extern "C" fn draw_count() -> u32 { unsafe { NDRAW as u32 } }
#[no_mangle]
pub extern "C" fn entity_count() -> u32 { unsafe { NENT as u32 } }
#[no_mangle]
pub extern "C" fn step_count() -> u32 { unsafe { STEP_COUNT as u32 } }
#[no_mangle]
pub extern "C" fn dropped_steps() -> u32 { unsafe { DROPPED as u32 } }
/// Twelfths stage of the current step: 1..=12 (module 1.1 staging, owned here).
#[no_mangle]
pub extern "C" fn twelfth() -> u32 { unsafe { (STEP_COUNT % 12) as u32 + 1 } }

#[no_mangle]
pub extern "C" fn clear_entities() {
    unsafe {
        NENT = 0; NDRAW = 0;
        ALIVE = [0; ECAP];
    }
}

#[no_mangle]
pub extern "C" fn reset_clock() {
    unsafe { STEP_COUNT = 0; ACC_MS = 0.0; DROPPED = 0; }
}

/// Spawn one entity into linear memory; returns its index, or -1 when full.
#[no_mangle]
pub extern "C" fn spawn_entity(
    x: f32, y: f32, z: f32, vx: f32, vy: f32, vz: f32,
    radius: f32, material: u32, scent: u32,
) -> i32 {
    unsafe {
        if NENT >= ECAP { return -1; }
        let i = NENT;
        POS[i * 3] = x; POS[i * 3 + 1] = y; POS[i * 3 + 2] = z;
        VEL[i * 3] = vx; VEL[i * 3 + 1] = vy; VEL[i * 3 + 2] = vz;
        RAD[i] = radius; MAT[i] = material as u16; SCENT[i] = scent as u16;
        ALIVE[i] = 1;
        NENT += 1;
        i as i32
    }
}

fn step_once() {
    unsafe {
        let dt = (STEP_MS / 1000.0) as f32;
        for i in 0..NENT {
            if ALIVE[i] == 0 { continue; }
            POS[i * 3] += VEL[i * 3] * dt;
            POS[i * 3 + 1] += VEL[i * 3 + 1] * dt;
            POS[i * 3 + 2] += VEL[i * 3 + 2] * dt;
        }
        STEP_COUNT += 1;
    }
}

/// Advance the fixed-step clock by a frame delta; returns steps executed.
/// Whole steps beyond MAX_STEPS_PER_FRAME are dropped and counted, never
/// spiralled (5.8 Timing rule).
#[no_mangle]
pub extern "C" fn advance(frame_dt_ms: f64) -> u32 {
    unsafe {
        ACC_MS += frame_dt_ms.max(0.0);
        let mut steps = 0u32;
        // Epsilon: 50 ms / (1000/60) ms lands one ulp below STEP_MS in f64;
        // without the tolerance the third step of an exact frame is lost.
        while ACC_MS >= STEP_MS - 1e-9 {
            if steps >= MAX_STEPS_PER_FRAME {
                let extra = (ACC_MS / STEP_MS) as u64;
                DROPPED += extra;
                ACC_MS = 0.0;
                break;
            }
            step_once();
            ACC_MS -= STEP_MS;
            steps += 1;
        }
        steps
    }
}

/// Cull (4.2) + Batch (4.3) only — no stepping. Returns draw count.
/// Visible = alive and centre within view_radius of the camera point.
/// Batch order: material, then scent class, then near-to-far.
#[no_mangle]
pub extern "C" fn cull_batch(cx: f32, cy: f32, cz: f32, view_radius: f32) -> u32 {
    unsafe {
        let r2 = view_radius * view_radius;
        // One distance computation per entity per cull: the key is stored
        // in DKEY[i] and the entity index in the static VIS scratch buffer.
        // No heap allocation in this path (F8; the per-frame Vec is gone).
        let mut nvis = 0usize;
        for i in 0..NENT {
            if ALIVE[i] == 0 { continue; }
            let dx = POS[i * 3] - cx;
            let dy = POS[i * 3 + 1] - cy;
            let dz = POS[i * 3 + 2] - cz;
            let d2 = dx * dx + dy * dy + dz * dz;
            if d2 <= r2 { DKEY[i] = d2; VIS[nvis] = i; nvis += 1; }
        }
        // Sort on the precomputed keys only: no distance recomputation in
        // the comparator, and the DRAW fill reuses the same keys.
        let vis = &mut VIS[..nvis];
        vis.sort_by(|&a, &b| {
            MAT[a].cmp(&MAT[b])
                .then(SCENT[a].cmp(&SCENT[b]))
                .then(DKEY[a].partial_cmp(&DKEY[b]).unwrap())
        });
        NDRAW = nvis;
        for (k, &i) in vis.iter().enumerate() {
            let o = k * 8;
            DRAW[o] = i as f32;
            DRAW[o + 1] = POS[i * 3];
            DRAW[o + 2] = POS[i * 3 + 1];
            DRAW[o + 3] = POS[i * 3 + 2];
            DRAW[o + 4] = RAD[i];
            DRAW[o + 5] = MAT[i] as f32;
            DRAW[o + 6] = SCENT[i] as f32;
            DRAW[o + 7] = DKEY[i].sqrt();
        }
        NDRAW as u32
    }
}


// ------------------------------------------------- D. CLF field (4.5)
// Cultivated Light Field (renderer R2, queue 3.5): persistent field
// storage + deposits behind the existing 4.5 names. A cell's light is
// its phased baseline (the phasedLightFor / phasedAppliedLight seed
// API: baseline selected by lightPhaseFor) plus a stored excess grown
// by deposits (applyLamp lamps, sparksTrailLight sparks). Decay moves
// the excess toward zero, so sampled light moves toward the phased
// baseline and stops there. Sampling never mutates the field: a
// zero-change frame is served entirely from stored light, and the
// reuse counters below measure that (samples / stored-served).
// All state is static, sized by FCAP x NPHASE; no allocation in any
// field path (the F8 pattern). Nothing here fires at game start:
// every entry point is called explicitly by an emitter or a sampler.
pub const FCAP: usize = 256;
pub const NPHASE: usize = 4;
static mut CLF_CELL: [i32; FCAP] = [-1; FCAP];
static mut CLF_BASE: [f32; FCAP * NPHASE] = [0.0; FCAP * NPHASE];
static mut CLF_EXCESS: [f32; FCAP] = [0.0; FCAP];
static mut CLF_NCELL: usize = 0;
static mut CLF_SAMPLES: u64 = 0;
static mut CLF_REUSE: u64 = 0;

fn clf_find(cell: i32) -> Option<usize> {
    unsafe {
        for i in 0..CLF_NCELL { if CLF_CELL[i] == cell { return Some(i); } }
        None
    }
}
fn clf_slot(cell: i32) -> Option<usize> {
    if let Some(i) = clf_find(cell) { return Some(i); }
    unsafe {
        if CLF_NCELL >= FCAP { return None; }
        let i = CLF_NCELL;
        CLF_CELL[i] = cell;
        CLF_EXCESS[i] = 0.0;
        for ph in 0..NPHASE { CLF_BASE[i * NPHASE + ph] = 0.0; }
        CLF_NCELL += 1;
        Some(i)
    }
}
fn clf_base_at(i: usize, phase: u32) -> f32 {
    let ph = (phase as usize) % NPHASE;
    unsafe { CLF_BASE[i * NPHASE + ph] }
}

/// Clear the whole field (world build / test reset). Not a start hook.
#[no_mangle]
pub extern "C" fn clf_clear() {
    unsafe {
        CLF_CELL = [-1; FCAP];
        CLF_BASE = [0.0; FCAP * NPHASE];
        CLF_EXCESS = [0.0; FCAP];
        CLF_NCELL = 0; CLF_SAMPLES = 0; CLF_REUSE = 0;
    }
}

#[no_mangle]
pub extern "C" fn clf_cell_count() -> u32 { unsafe { CLF_NCELL as u32 } }
#[no_mangle]
pub extern "C" fn clf_samples() -> u32 { unsafe { CLF_SAMPLES as u32 } }
#[no_mangle]
pub extern "C" fn clf_reuse() -> u32 { unsafe { CLF_REUSE as u32 } }

/// Set a cell's phased baseline (its phasedAppliedLight target for a
/// phase). Returns the cell slot, or -1 when the field is full.
#[no_mangle]
pub extern "C" fn clf_set_baseline(cell: i32, phase: u32, value: f32) -> i32 {
    match clf_slot(cell) {
        Some(i) => { let ph = (phase as usize) % NPHASE; unsafe { CLF_BASE[i * NPHASE + ph] = value; } i as i32 }
        None => -1,
    }
}

/// The phased baseline alone for (cell, phase); 0 for an unknown cell.
#[no_mangle]
pub extern "C" fn clf_baseline(cell: i32, phase: u32) -> f32 {
    match clf_find(cell) { Some(i) => clf_base_at(i, phase), None => 0.0 }
}

/// The stored excess for a cell; 0 for an unknown cell.
#[no_mangle]
pub extern "C" fn clf_excess(cell: i32) -> f32 {
    match clf_find(cell) { Some(i) => unsafe { CLF_EXCESS[i] }, None => 0.0 }
}

fn clf_deposit(cell: i32, amount: f32) -> f32 {
    if amount <= 0.0 { return clf_excess(cell); }
    match clf_slot(cell) {
        Some(i) => unsafe { CLF_EXCESS[i] += amount; CLF_EXCESS[i] },
        None => 0.0,
    }
}

/// Lamp deposit (applyLamp / lampIntensity behind the 4.5 names):
/// grows the cell's stored light by amount; returns the new excess.
#[no_mangle]
pub extern "C" fn clf_deposit_lamp(cell: i32, amount: f32) -> f32 { clf_deposit(cell, amount) }

/// Spark deposit (sparksTrailLight / sparkCastsLight): a spark grows
/// the light of the cell it trails through; returns the new excess.
#[no_mangle]
pub extern "C" fn clf_deposit_spark(cell: i32, amount: f32) -> f32 { clf_deposit(cell, amount) }

/// Sample the field: phased baseline for the given phase plus the
/// stored excess. Sampling is read-only (zero-change zero-trace for
/// the field itself) and is counted as reuse: the sample is served
/// from stored light, never recomputed.
#[no_mangle]
pub extern "C" fn clf_sample(cell: i32, phase: u32) -> f32 {
    unsafe { CLF_SAMPLES += 1; CLF_REUSE += 1; }
    match clf_find(cell) {
        Some(i) => clf_base_at(i, phase) + unsafe { CLF_EXCESS[i] },
        None => 0.0,
    }
}

/// Decay one cell toward its phased baseline by amount: the excess
/// shrinks toward zero and clamps there, never overshooting the
/// baseline. Returns the sampled light after decay.
#[no_mangle]
pub extern "C" fn clf_decay(cell: i32, phase: u32, amount: f32) -> f32 {
    if amount > 0.0 {
        if let Some(i) = clf_find(cell) {
            unsafe {
                CLF_EXCESS[i] -= amount;
                if CLF_EXCESS[i] < 0.0 { CLF_EXCESS[i] = 0.0; }
            }
        }
    }
    match clf_find(cell) {
        Some(i) => clf_base_at(i, phase) + unsafe { CLF_EXCESS[i] },
        None => 0.0,
    }
}

/// THE snapshot gate (4.1 Render Core): one crossing per frame.
/// Steps the sim by frame_dt_ms, then culls and batches; the draw list is
/// read back from draw_ptr()/draw_count(). Returns the draw count.
#[no_mangle]
pub extern "C" fn frame(cx: f32, cy: f32, cz: f32, view_radius: f32, frame_dt_ms: f64) -> u32 {
    advance(frame_dt_ms);
    cull_batch(cx, cy, cz, view_radius)
}
