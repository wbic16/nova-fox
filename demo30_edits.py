#!/usr/bin/env python3
"""demo30 source edits, applied to a tree dir given as argv[1]."""
import sys
from pathlib import Path

T = Path(sys.argv[1])

def sub(path, old, new, count=1):
    p = T / path
    s = p.read_text(encoding="utf-8")
    assert s.count(old) == count, f"{path}: anchor count {s.count(old)} != {count} for {old[:60]!r}"
    p.write_text(s.replace(old, new), encoding="utf-8")
    print(f"edited {path}")

# ---------- page3.html: GTM at the source (verbatim as e0054be) ----------
sub("page3.html",
    '<meta charset="utf-8">\n',
    '<meta charset="utf-8">\n'
    '<script async src="https://www.googletagmanager.com/gtm.js?id=GTM-WKWHLW6B"></script>\n'
    '<script>\n'
    '  window.dataLayer = window.dataLayer || [];\n'
    '  function gtag(){dataLayer.push(arguments);}\n'
    "  gtag('js', new Date());\n"
    '</script>\n')

# ---------- page3.html: progress element beside the trail ----------
sub("page3.html",
    '''  #trail-line {
    color: #41618c; font-size: 11px; font-style: italic; letter-spacing: 0.1em;
    font-family: Georgia, "Times New Roman", serif; margin-top: 10px;
    min-height: 14px; white-space: nowrap; overflow: hidden;
    transition: opacity 0.6s ease;
  }
''',
    '''  #trail-line {
    color: #41618c; font-size: 11px; font-style: italic; letter-spacing: 0.1em;
    font-family: Georgia, "Times New Roman", serif; margin-top: 10px;
    min-height: 14px; white-space: nowrap; overflow: hidden;
    transition: opacity 0.6s ease;
  }
  /* Lite (demo30): the honest progress element that rides with the
     trail — its width is real fetched bytes of the guide-voice
     prefetch set, counted by the narration seam in game3.js. */
  #nf-progress { width: min(420px, 80vw); margin: 10px auto 0; }
  #nf-progress-track { height: 4px; background: rgba(87,215,255,0.18); border-radius: 2px; overflow: hidden; }
  #nf-progress-bar { height: 100%; width: 0%; background: #57d7ff; border-radius: 2px; transition: width 0.2s ease; }
  #nf-progress-note {
    color: #7fa8d8; font-size: 11px; font-style: italic; letter-spacing: 0.08em;
    font-family: Georgia, "Times New Roman", serif; margin-top: 5px; min-height: 14px;
  }
''')
sub("page3.html",
    '    <div id="trail-line"></div>\n',
    '    <div id="trail-line"></div>\n'
    '    <div id="nf-progress" hidden><div id="nf-progress-track"><div id="nf-progress-bar"></div></div><div id="nf-progress-note"></div></div>\n')

# ---------- game3.js: the Lite layer inside the narration seam ----------
sub("game3.js",
    """const narration = {
  cache: new Map(),
""",
    """const narration = {
  cache: new Map(),
  assets: new Map(),    // Lite (demo30): beat ID -> {status, url, promise}
  voiceDown: new Set(), // Lite: beats whose voice file failed — text carries them
  assetWait: false,     // Lite: the queue head is waiting on a fetch
  prefetching: false,
""")

sub("game3.js",
    """  ready(id) {
    return typeof NARRATION_AUDIO !== "undefined" && !!NARRATION_AUDIO[id];
  },
""",
    """  lite() {
    return typeof NF_LITE !== "undefined" ? NF_LITE : null;
  },
  ready(id) {
    if (typeof NARRATION_AUDIO !== "undefined" && NARRATION_AUDIO[id]) return true;
    // Lite: a beat is ready to queue when the manifest carries it and
    // its voice has not already failed — the file itself is fetched
    // by ensureAsset and speak() waits for it (see below). A failed
    // beat is never queued again; its baked text carries the moment.
    const L = this.lite();
    return !!L && !!L.files[id] && !this.voiceDown.has(id);
  },
  // Lite: fetch one voice file from this ship's own asset directory,
  // verify it (byte count, then sha256 when WebCrypto is at hand),
  // and hold it as an object URL. One retry; a second failure marks
  // the beat voice-down and resolves null — never throws, never
  // blocks: the game treats voice as an enhancement layer (§6).
  ensureAsset(id) {
    const L = this.lite();
    if (!L) return Promise.resolve(null);
    const prev = this.assets.get(id);
    if (prev) return prev.promise;
    const info = L.files[id];
    const st = { status: "fetching", url: null, promise: null };
    const attempt = (n) => fetch(L.base + info.file).then((r) => {
      if (!r.ok) throw new Error("http " + r.status);
      return r.arrayBuffer();
    }).then((buf) => {
      if (buf.byteLength !== info.bytes) throw new Error("size mismatch");
      if (!(window.crypto && crypto.subtle)) return buf;
      return crypto.subtle.digest("SHA-256", buf).then((h) => {
        const hex = [...new Uint8Array(h)].map((b) => b.toString(16).padStart(2, "0")).join("");
        if (hex !== info.sha256) throw new Error("hash mismatch");
        return buf;
      });
    }).catch((e) => { if (n < 1) return attempt(n + 1); throw e; });
    st.promise = attempt(0).then((buf) => {
      st.status = "ready";
      st.url = URL.createObjectURL(new Blob([buf], { type: "audio/mpeg" }));
      return st.url;
    }).catch(() => {
      st.status = "failed";
      this.voiceDown.add(id);
      return null;
    });
    this.assets.set(id, st);
    return st.promise;
  },
  // Lite: prefetch the guide spine behind the progress element. The
  // bar counts real fetched bytes of this set (the manifest's own
  // sizes); the film warms the HTTP cache at idle. Only the resolved
  // scheme's N-03 variant is prefetched — the other is on-trigger.
  prefetchGuide() {
    const L = this.lite();
    if (!L || this.prefetching) return;
    this.prefetching = true;
    const variant = (typeof state !== "undefined" && state.scheme === "AWEF")
      ? "N-03-AWEF" : "N-03-WASD";
    const ids = ["N-01", "N-02", variant, "N-04", "N-05", "N-06", "N-07", "N-08", "N-09"]
      .filter((id) => L.files[id]);
    const total = ids.reduce((s, id) => s + L.files[id].bytes, 0);
    let done = 0;
    this.progress(0, total);
    ids.forEach((id) => {
      this.ensureAsset(id).then(() => {
        done += L.files[id].bytes;
        this.progress(done, total);
      });
    });
    const idle = window.requestIdleCallback || ((f) => setTimeout(f, 4000));
    idle(() => {
      fetch(L.base + "phext-intro-poster.png").catch(() => {});
      fetch(L.base + "phext-intro.mp4").catch(() => {});
    });
  },
  progress(done, total) {
    const wrap = document.getElementById("nf-progress");
    if (!wrap) return;
    if (total <= 0 || done >= total) { wrap.hidden = true; return; }
    wrap.hidden = false;
    const bar = document.getElementById("nf-progress-bar");
    if (bar) bar.style.width = Math.round((done / total) * 100) + "%";
    const note = document.getElementById("nf-progress-note");
    if (note) note.textContent = "Joy's voice is arriving… " + Math.round((done / total) * 100) + "%";
  },
""")

sub("game3.js",
    """  element(id) {
    let a = this.cache.get(id);
    if (!a) {
      a = new window.Audio(NARRATION_AUDIO[id]); // NOT bare Audio — see above
""",
    """  element(id) {
    let a = this.cache.get(id);
    if (!a) {
      let src = (typeof NARRATION_AUDIO !== "undefined") ? NARRATION_AUDIO[id] : null;
      if (!src) {
        const st = this.assets.get(id);
        if (st && st.status === "ready") src = st.url;
      }
      if (!src) return null; // Lite: voice still arriving — speak() waits on ensureAsset
      a = new window.Audio(src); // NOT bare Audio — see above
""")

sub("game3.js",
    """  pump() {
    if (!this.unlocked || this.held || this.speaking || this.gapTimer) return;
""",
    """  pump() {
    if (!this.unlocked || this.held || this.speaking || this.gapTimer || this.assetWait) return;
""")

sub("game3.js",
    """  speak(entry) {
    try {
      const a = this.element(entry.id);
      this.speaking = a;
""",
    """  speak(entry) {
    try {
      const a = this.element(entry.id);
      if (!a) {
        // Lite: the beat's voice file has not landed yet. Fetch it and
        // let this entry speak when it arrives; if the fetch failed,
        // the beat is dropped — its text already carried the moment,
        // and a lost voice never wedges the queue.
        this.assetWait = true;
        this.ensureAsset(entry.id).then(() => {
          this.assetWait = false;
          if (this.voiceDown.has(entry.id)) { this.breath(); return; }
          this.queue.unshift(entry);
          this.pump();
        });
        return true;
      }
      this.speaking = a;
""")

sub("game3.js",
    """    if (typeof NARRATION_AUDIO !== "undefined") {
      for (const id of Object.keys(NARRATION_AUDIO)) {
        try { this.element(id); } catch (e) { /* a cold beat still plays late */ }
      }
    }
    this.pump();
""",
    """    if (typeof NARRATION_AUDIO !== "undefined") {
      for (const id of Object.keys(NARRATION_AUDIO)) {
        try { this.element(id); } catch (e) { /* a cold beat still plays late */ }
      }
    }
    if (this.lite()) this.prefetchGuide(); // Lite: the voice starts arriving with the first gesture
    this.pump();
""")

print("all edits applied")
