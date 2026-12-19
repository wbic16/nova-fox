// Nova Fox redesign merge-for-shipment build - Rust streaming builder.
// Copyright (c) Phext, Inc.
//
// M6 evolution (complexity gate): the gate-invoked streaming builder
// (complexity-gate.py's M6 leg compiles and runs this file; the Python
// merge-build.py remains the canonical builder and the unit gate's
// byte-equivalence reference). The phext is never resident whole: two
// chunked passes over nova-fox.phext - pass 1 pins SHA-256/bytes and
// censuses the non-empty scrolls (asserting storage order IS 9D
// coordinate order, the precondition for streaming in sorted order);
// pass 2 writes dist/nova-fox-merged.js incrementally, buffering at
// most one scroll body, hashing output as written. Peak memory scales
// with the largest single scroll, not with the phext. Std-only;
// SHA-256 implemented here (FIPS 180-4) and verified at run time
// against the phext.pin hash of record.
//
// Output is byte-identical to the canonical Python builder's:
// header + kernel-1.8-queues.mjs (export keywords stripped) + every
// non-empty scroll body in 9D coordinate order, plus the manifest.
use std::env;
use std::fs::File;
use std::io::{self, BufReader, BufWriter, Read, Write};
use std::path::PathBuf;
use std::process::exit;

// ---------- SHA-256 (FIPS 180-4) ----------
const K: [u32; 64] = [
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
];
struct Sha256 {
    h: [u32; 8],
    buf: [u8; 64],
    buflen: usize,
    total: u64,
}
impl Sha256 {
    fn new() -> Self {
        Sha256 {
            h: [0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19],
            buf: [0u8; 64],
            buflen: 0,
            total: 0,
        }
    }
    fn block(&mut self, b: &[u8]) {
        let mut w = [0u32; 64];
        for i in 0..16 {
            w[i] = u32::from_be_bytes([b[i * 4], b[i * 4 + 1], b[i * 4 + 2], b[i * 4 + 3]]);
        }
        for i in 16..64 {
            let s0 = w[i - 15].rotate_right(7) ^ w[i - 15].rotate_right(18) ^ (w[i - 15] >> 3);
            let s1 = w[i - 2].rotate_right(17) ^ w[i - 2].rotate_right(19) ^ (w[i - 2] >> 10);
            w[i] = w[i - 16].wrapping_add(s0).wrapping_add(w[i - 7]).wrapping_add(s1);
        }
        let (mut a, mut b, mut c, mut d, mut e, mut f, mut g, mut hh) =
            (self.h[0], self.h[1], self.h[2], self.h[3], self.h[4], self.h[5], self.h[6], self.h[7]);
        for i in 0..64 {
            let s1 = e.rotate_right(6) ^ e.rotate_right(11) ^ e.rotate_right(25);
            let ch = (e & f) ^ ((!e) & g);
            let t1 = hh.wrapping_add(s1).wrapping_add(ch).wrapping_add(K[i]).wrapping_add(w[i]);
            let s0 = a.rotate_right(2) ^ a.rotate_right(13) ^ a.rotate_right(22);
            let maj = (a & b) ^ (a & c) ^ (b & c);
            let t2 = s0.wrapping_add(maj);
            hh = g; g = f; f = e; e = d.wrapping_add(t1); d = c; c = b; b = a; a = t1.wrapping_add(t2);
        }
        self.h[0] = self.h[0].wrapping_add(a);
        self.h[1] = self.h[1].wrapping_add(b);
        self.h[2] = self.h[2].wrapping_add(c);
        self.h[3] = self.h[3].wrapping_add(d);
        self.h[4] = self.h[4].wrapping_add(e);
        self.h[5] = self.h[5].wrapping_add(f);
        self.h[6] = self.h[6].wrapping_add(g);
        self.h[7] = self.h[7].wrapping_add(hh);
    }
    fn update(&mut self, mut data: &[u8]) {
        self.total = self.total.wrapping_add(data.len() as u64);
        if self.buflen > 0 {
            let need = 64 - self.buflen;
            let take = need.min(data.len());
            self.buf[self.buflen..self.buflen + take].copy_from_slice(&data[..take]);
            self.buflen += take;
            data = &data[take..];
            if self.buflen == 64 {
                let blk = self.buf;
                self.block(&blk);
                self.buflen = 0;
            }
        }
        while data.len() >= 64 {
            self.block(&data[..64]);
            data = &data[64..];
        }
        if !data.is_empty() {
            self.buf[..data.len()].copy_from_slice(data);
            self.buflen = data.len();
        }
    }
    fn finish(mut self) -> [u8; 32] {
        let bitlen = self.total.wrapping_mul(8);
        self.update(&[0x80]);
        while self.buflen != 56 {
            self.update(&[0]);
        }
        // buflen==56: append length manually (update would recurse on total)
        self.buf[56..64].copy_from_slice(&bitlen.to_be_bytes());
        let blk = self.buf;
        self.block(&blk);
        let mut out = [0u8; 32];
        for i in 0..8 {
            out[i * 4..i * 4 + 4].copy_from_slice(&self.h[i].to_be_bytes());
        }
        out
    }
}
fn hex(bytes: &[u8]) -> String {
    let mut s = String::with_capacity(bytes.len() * 2);
    for b in bytes {
        s.push_str(&format!("{:02x}", b));
    }
    s
}

// ---------- phext streaming scroll iterator ----------
const LEVEL: [u8; 9] = [0x01, 0x1F, 0x1E, 0x1D, 0x1C, 0x1A, 0x19, 0x18, 0x17];
fn lvl_of(b: u8) -> Option<usize> {
    LEVEL.iter().position(|&x| x == b)
}
struct ScrollIter {
    rdr: BufReader<File>,
    coord: [u32; 9],
    done: bool,
}
impl ScrollIter {
    fn new(path: &PathBuf) -> io::Result<Self> {
        Ok(ScrollIter { rdr: BufReader::with_capacity(1 << 16, File::open(path)?), coord: [1; 9], done: false })
    }
    // Returns next (coord, body); body buffered one scroll at a time.
    fn next_scroll(&mut self) -> io::Result<Option<([u32; 9], Vec<u8>)>> {
        if self.done {
            return Ok(None);
        }
        let mut cur: Vec<u8> = Vec::new();
        let mut byte = [0u8; 1];
        // Byte-at-a-time through a 64 KiB BufReader: cheap, bounded.
        loop {
            let n = self.rdr.read(&mut byte)?;
            if n == 0 {
                self.done = true;
                return Ok(Some((self.coord, cur)));
            }
            let b = byte[0];
            if let Some(lvl) = lvl_of(b) {
                let out_coord = self.coord;
                self.coord[lvl] += 1;
                for j in lvl + 1..9 {
                    self.coord[j] = 1;
                }
                return Ok(Some((out_coord, cur)));
            }
            cur.push(b);
        }
    }
}

fn is_data(coord: &[u32; 9]) -> bool {
    coord[8] == 2 || coord[8] == 3 || coord.iter().all(|&x| x == 1)
}
fn esc(txt: &str) -> String {
    let mut out = String::with_capacity(txt.len());
    for ch in txt.chars() {
        let o = ch as u32;
        match ch {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            '\n' => out.push_str("\\n"),
            '\r' => out.push_str("\\r"),
            '\t' => out.push_str("\\t"),
            _ if o < 0x20 || o == 0x2028 || o == 0x2029 => {
                out.push_str(&format!("\\u{:04x}", o));
            }
            _ => out.push(ch),
        }
    }
    out
}

fn fail(msg: &str) -> ! {
    eprintln!("merge-build.rs: {}", msg);
    exit(1);
}

fn main() {
    // Repo root derived from this binary's source location is not
    // available at run time; the builder is invoked from the repo root
    // (as the gate invokes it) or with the repo root as argv[1].
    let args: Vec<String> = env::args().collect();
    let repo = if args.len() > 1 {
        PathBuf::from(&args[1])
    } else {
        env::current_dir().unwrap_or_else(|_| fail("cwd"))
    };
    let here = repo.join("redesign");
    let phext_path = repo.join("nova-fox.phext");

    // Read pin.
    let pin_text = std::fs::read_to_string(here.join("phext.pin")).unwrap_or_else(|_| fail("phext.pin unreadable"));
    let (mut pin_sha, mut pin_bytes) = (String::new(), 0u64);
    for line in pin_text.lines() {
        let line = line.trim();
        if line.is_empty() || line.starts_with('#') {
            continue;
        }
        if let Some((k, v)) = line.split_once('=') {
            match k.trim() {
                "sha256" => pin_sha = v.trim().to_string(),
                "bytes" => pin_bytes = v.trim().parse().unwrap_or_else(|_| fail("pin bytes")),
                _ => {}
            }
        }
    }

    // Pass 1: pin check + census, chunked, no residency.
    let mut sha = Sha256::new();
    let mut total: u64 = 0;
    {
        let mut f = BufReader::with_capacity(1 << 16, File::open(&phext_path).unwrap_or_else(|_| fail("phext open")));
        let mut buf = [0u8; 1 << 16];
        loop {
            let n = f.read(&mut buf).unwrap_or_else(|_| fail("phext read"));
            if n == 0 {
                break;
            }
            sha.update(&buf[..n]);
            total += n as u64;
        }
    }
    let sha_hex = hex(&sha.finish());
    if sha_hex != pin_sha {
        fail(&format!("phext sha256 != phext.pin: {}", sha_hex));
    }
    if total != pin_bytes {
        fail(&format!("phext bytes != phext.pin: {}", total));
    }
    let mut coords: Vec<[u32; 9]> = Vec::new();
    let mut body_bytes: u64 = 0;
    {
        let mut it = ScrollIter::new(&phext_path).unwrap_or_else(|_| fail("phext open pass1"));
        let mut prev: Option<[u32; 9]> = None;
        while let Some((coord, body)) = it.next_scroll().unwrap_or_else(|_| fail("phext read pass1")) {
            if let Some(p) = prev {
                if !(p < coord) {
                    fail("phext storage order is not 9D coordinate order; streaming merge cannot proceed");
                }
            }
            prev = Some(coord);
            if !body.is_empty() {
                coords.push(coord);
                body_bytes += body.len() as u64;
            }
        }
    }
    let nonempty: std::collections::HashSet<[u32; 9]> = coords.iter().cloned().collect();

    // Queues module, export keywords stripped (canonical rule).
    let queues = std::fs::read_to_string(here.join("kernel-1.8-queues.mjs")).unwrap_or_else(|_| fail("queues unreadable"));
    let queues_sha = hex(&Sha256::new().finish_with(&queues));
    let qmod = queues
        .lines()
        .map(|l| if let Some(rest) = l.strip_prefix("export ") { rest } else { l })
        .collect::<Vec<_>>()
        .join("\n");

    // Pass 2: incremental write, hashing as written.
    let outdir = here.join("dist");
    std::fs::create_dir_all(&outdir).unwrap_or_else(|_| fail("dist mkdir"));
    let mut out = BufWriter::with_capacity(1 << 16, File::create(outdir.join("nova-fox-merged.js")).unwrap_or_else(|_| fail("merged create")));
    let mut mhash = Sha256::new();
    let mut mbytes: u64 = 0;
    let emit = |data: &[u8], out: &mut BufWriter<File>, mhash: &mut Sha256, mbytes: &mut u64| {
        out.write_all(data).unwrap_or_else(|_| fail("merged write"));
        mhash.update(data);
        *mbytes += data.len() as u64;
    };
    let header = format!(
        "// Nova Fox \u{2014} merged redesign monolith (stage 6 merge-for-shipment)\n// Copyright (c) Phext, Inc.\n// Source phext SHA-256: {}\n// Scrolls: {} in 9D coordinate order\n// === Kernel 1.8 Queues (four-lane routing, stage 4) ===\n",
        sha_hex,
        coords.len()
    );
    emit(header.as_bytes(), &mut out, &mut mhash, &mut mbytes);
    emit(qmod.as_bytes(), &mut out, &mut mhash, &mut mbytes);
    emit(b"\nconst __NF_DATA__ = {};\n", &mut out, &mut mhash, &mut mbytes);
    emit(b"\n// === Components (nova-fox.phext, coordinate order) ===\n", &mut out, &mut mhash, &mut mbytes);
    {
        let mut it = ScrollIter::new(&phext_path).unwrap_or_else(|_| fail("phext open pass2"));
        while let Some((coord, body)) = it.next_scroll().unwrap_or_else(|_| fail("phext read pass2")) {
            if !nonempty.contains(&coord) {
                continue;
            }
            let cstr = format!(
                "{}.{}.{}/{}.{}.{}/{}.{}.{}",
                coord[0], coord[1], coord[2], coord[3], coord[4], coord[5], coord[6], coord[7], coord[8]
            );
            if is_data(&coord) {
                let txt = String::from_utf8(body).unwrap_or_else(|_| fail("data scroll body is not UTF-8; F2 string-literal form cannot carry it"));
                emit(format!("\n// --- {} data ---\n__NF_DATA__[\"{}\"] = \"{}\";", cstr, cstr, esc(&txt)).as_bytes(), &mut out, &mut mhash, &mut mbytes);
            } else {
                emit(format!("\n// --- {} ---\n", cstr).as_bytes(), &mut out, &mut mhash, &mut mbytes);
                emit(&body, &mut out, &mut mhash, &mut mbytes);
            }
        }
    }
    out.flush().unwrap_or_else(|_| fail("merged flush"));
    let merged_sha = hex(&mhash.finish());
    let manifest = format!(
        "phext_sha256={}\nphext_bytes={}\nscrolls_nonempty={}\nbody_bytes={}\nqueues_sha256={}\nmerged_bytes={}\nmerged_sha256={}\n",
        sha_hex,
        total,
        coords.len(),
        body_bytes,
        queues_sha,
        mbytes,
        merged_sha
    );
    std::fs::write(outdir.join("merged-manifest.txt"), &manifest).unwrap_or_else(|_| fail("manifest write"));
    print!("{}", manifest);
    // M6 measurement leg: report this process's own peak RSS (VmHWM,
    // /proc/self/status) on stderr. A parent process cannot measure a
    // child's true peak with RUSAGE_CHILDREN after fork - it reads its
    // own fork-time RSS floor instead (EE 5587-5588 evidence: a 2.0 MB
    // hello binary and this 2.7 MB builder both read 11.62 MB through
    // that wrapper). The self-report is the child's own number.
    if let Ok(status) = std::fs::read_to_string("/proc/self/status") {
        for line in status.lines() {
            if let Some(rest) = line.strip_prefix("VmHWM:") {
                let kb = rest.trim().trim_end_matches(" kB").trim();
                eprintln!("peak_rss_kb={}", kb);
                break;
            }
        }
    }
}

trait FinishWith {
    fn finish_with(self, data: &str) -> [u8; 32];
}
impl FinishWith for Sha256 {
    fn finish_with(mut self, data: &str) -> [u8; 32] {
        self.update(data.as_bytes());
        self.finish()
    }
}
