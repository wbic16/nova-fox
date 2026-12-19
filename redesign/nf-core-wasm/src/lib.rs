// Nova Fox — Rust/WASM layer (stage 5 of the redesign).
// Copyright (c) Phext, Inc.
//
// One WASM module, three parts:
//   A. libphext wrapper — fixed-buffer ABI (extends the EE 5555 feasibility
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
// All verb signatures take explicit lengths and return the OUT byte length
// (0 = result did not fit / error).

use libphext::phext;

// ---------------------------------------------------------------- A. phext
const CAP: usize = 4_200_000;
const CCAP: usize = 128;
const SCAP: usize = 1_048_576;
static mut IN: [u8; CAP] = [0; CAP];
static mut OUT: [u8; CAP] = [0; CAP];
static mut CBUF: [u8; CCAP] = [0; CCAP];
static mut SBUF: [u8; SCAP] = [0; SCAP];

#[no_mangle]
pub extern "C" fn in_ptr() -> *mut u8 { unsafe { IN.as_mut_ptr() } }
#[no_mangle]
pub extern "C" fn out_ptr() -> *mut u8 { unsafe { OUT.as_mut_ptr() } }
#[no_mangle]
pub extern "C" fn coord_ptr() -> *mut u8 { unsafe { CBUF.as_mut_ptr() } }
#[no_mangle]
pub extern "C" fn scroll_ptr() -> *mut u8 { unsafe { SBUF.as_mut_ptr() } }

fn input(len: usize) -> String {
    let n = len.min(CAP);
    unsafe { String::from_utf8_lossy(&IN[..n]).into_owned() }
}
fn coord_arg(len: usize) -> phext::Coordinate {
    let n = len.min(CCAP);
    let s = unsafe { String::from_utf8_lossy(&CBUF[..n]).into_owned() };
    phext::to_coordinate(&s)
}
fn scroll_arg(len: usize) -> String {
    let n = len.min(SCAP);
    unsafe { String::from_utf8_lossy(&SBUF[..n]).into_owned() }
}
fn emit(s: &str) -> u32 {
    let b = s.as_bytes();
    if b.len() > CAP { return 0; }
    unsafe { OUT[..b.len()].copy_from_slice(b); }
    b.len() as u32
}

/// Number of scrolls in the phext text in IN[..len].
#[no_mangle]
pub extern "C" fn scroll_count(len: usize) -> u32 {
    phext::phokenize(&input(len)).len() as u32
}

/// Index of the phext text in IN[..len] -> OUT, returns byte length.
#[no_mangle]
pub extern "C" fn phext_index(len: usize) -> u32 {
    emit(&phext::index(&input(len)))
}

/// fetch: scroll at CBUF coordinate -> OUT.
#[no_mangle]
pub extern "C" fn fetch_scroll(len: usize, clen: usize) -> u32 {
    emit(&phext::fetch(&input(len), coord_arg(clen)))
}

/// replace: scroll at CBUF coordinate with SBUF text -> full phext in OUT.
#[no_mangle]
pub extern "C" fn replace_scroll(len: usize, clen: usize, slen: usize) -> u32 {
    let text = input(len);
    emit(&phext::replace(&text, coord_arg(clen), &scroll_arg(slen)))
}

/// insert: SBUF text at CBUF coordinate -> full phext in OUT.
#[no_mangle]
pub extern "C" fn insert_scroll(len: usize, clen: usize, slen: usize) -> u32 {
    let text = input(len);
    emit(&phext::insert(text, coord_arg(clen), &scroll_arg(slen)))
}

/// next_scroll: first scroll at/after CBUF coordinate in IN text ->
/// OUT as "<coordinate>\n<scroll text>".
#[no_mangle]
pub extern "C" fn next_scroll(len: usize, clen: usize) -> u32 {
    let text = input(len);
    let (ps, _next, _remaining) = phext::next_scroll(&text, coord_arg(clen));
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
        let mut vis: Vec<usize> = Vec::with_capacity(NENT);
        for i in 0..NENT {
            if ALIVE[i] == 0 { continue; }
            let dx = POS[i * 3] - cx;
            let dy = POS[i * 3 + 1] - cy;
            let dz = POS[i * 3 + 2] - cz;
            if dx * dx + dy * dy + dz * dz <= r2 { vis.push(i); }
        }
        vis.sort_by(|&a, &b| {
            MAT[a].cmp(&MAT[b])
                .then(SCENT[a].cmp(&SCENT[b]))
                .then(dist2(a, cx, cy, cz).partial_cmp(&dist2(b, cx, cy, cz)).unwrap())
        });
        NDRAW = vis.len();
        for (k, &i) in vis.iter().enumerate() {
            let o = k * 8;
            DRAW[o] = i as f32;
            DRAW[o + 1] = POS[i * 3];
            DRAW[o + 2] = POS[i * 3 + 1];
            DRAW[o + 3] = POS[i * 3 + 2];
            DRAW[o + 4] = RAD[i];
            DRAW[o + 5] = MAT[i] as f32;
            DRAW[o + 6] = SCENT[i] as f32;
            DRAW[o + 7] = dist2(i, cx, cy, cz).sqrt();
        }
        NDRAW as u32
    }
}

fn dist2(i: usize, cx: f32, cy: f32, cz: f32) -> f32 {
    unsafe {
        let dx = POS[i * 3] - cx;
        let dy = POS[i * 3 + 1] - cy;
        let dz = POS[i * 3 + 2] - cz;
        dx * dx + dy * dy + dz * dz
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
