#!/usr/bin/env python3
"""Render the Exocortical Aria CANDIDATE sequence for Will's ear-ratification.
Melody (exact, from EXOCORTICAL-ARIA-EXTRACTION.md primary candidate):
  intervals [-2, -2, +2, +2, -2] -> E4 D4 C4 D4 E4 D4 (MIDI 64 62 60 62 64 62)
Pass 1: grand piano alone. Pass 2: piano + strings (root/fifth pads from the
melody's own notes) + electric guitar echoing the melody a half-beat later.
No note is added to the melody itself in either pass.
"""
import numpy as np, wave, struct, os

SR = 44100
MELODY = [64, 62, 60, 62, 64, 62]          # E4 D4 C4 D4 E4 D4
NOTE = 0.95                                 # seconds per melody note
def f(m): return 440.0 * 2 ** ((m - 69) / 12)

def piano(freq, dur):
    t = np.arange(int(SR * dur)) / SR
    env = np.exp(-t * 2.6) * (1 - np.exp(-t * 220))
    sig = np.zeros_like(t)
    for k, a in [(1, 1.0), (2, 0.55), (3, 0.28), (4, 0.15), (5, 0.08), (6, 0.045)]:
        sig += a * np.sin(2 * np.pi * freq * k * t + 0.0)
    return sig * env * 0.5

def strings(freq, dur, detune_cents=0.0):
    t = np.arange(int(SR * dur)) / SR
    fr = freq * 2 ** (detune_cents / 1200.0)
    vib = 1 + 0.0035 * np.sin(2 * np.pi * 5.0 * t - np.pi / 2)
    phase = 2 * np.pi * fr * np.cumsum(vib) / SR
    sig = np.zeros_like(t)
    for k in range(1, 9):
        sig += (1.0 / k) * np.sin(phase * k)
    # one-pole lowpass, fc ~ 1800 Hz
    a = 1 - np.exp(-2 * np.pi * 1800 / SR)
    out = np.zeros_like(sig); acc = 0.0
    for i, x in enumerate(sig):
        acc += a * (x - acc); out[i] = acc
    env = np.minimum(1, t / 0.28) * np.minimum(1, (dur - t) / 0.22)
    return out * env * 0.16

def guitar(freq, dur):
    # Karplus-Strong pluck through soft clip
    N = int(SR / freq)
    buf = np.random.uniform(-1, 1, N)
    n = int(SR * dur); out = np.zeros(n); idx = 0
    cur = buf.copy()
    for i in range(n):
        nxt = cur[idx]
        cur[idx] = 0.996 * 0.5 * (cur[idx] + cur[(idx + 1) % N])
        out[i] = nxt; idx = (idx + 1) % N
    out = np.tanh(out * 2.2) * np.exp(-np.arange(n) / SR * 1.4)
    return out * 0.34

total_notes = len(MELODY)
pass_len = total_notes * NOTE + 1.2
gap = 0.7
total = pass_len * 2 + gap
L = np.zeros(int(SR * total)); R = np.zeros(int(SR * total))

def place(sig, start, gainL, gainR):
    s = int(SR * start); e = min(len(L), s + len(sig))
    L[s:e] += sig[:e - s] * gainL; R[s:e] += sig[:e - s] * gainR

# Pass 1 — piano alone
for i, m in enumerate(MELODY):
    place(piano(f(m), NOTE + 0.9), i * NOTE, 0.9, 0.9)

# Pass 2 — full arrangement
base = pass_len + gap
for i, m in enumerate(MELODY):
    t0 = base + i * NOTE
    place(piano(f(m), NOTE + 0.9), t0, 0.85, 0.85)
    # strings: root + fifth below the melody's register (root-12, fifth-12+7 -> root-5)
    for mm, g in [(m - 12, 1.0), (m - 5, 0.7)]:
        place(strings(f(mm), NOTE + 0.25, -4), t0, g, g * 0.85)
        place(strings(f(mm), NOTE + 25e-4, +4), t0, g * 0.85, g)
    # electric guitar echoes the same melody a half-beat later
    place(guitar(f(m), NOTE + 0.6), t0 + NOTE * 0.5, 0.5, 0.95)

peak = max(np.max(np.abs(L)), np.max(np.abs(R)))
L = L / peak * 0.89; R = R / peak * 0.89
os.makedirs(os.path.dirname(os.path.abspath(__file__)), exist_ok=True)
out_wav = os.path.join(os.path.dirname(os.path.abspath(__file__)), "aria-candidate.wav")
with wave.open(out_wav, "wb") as w:
    w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
    inter = np.empty(len(L) * 2); inter[0::2] = L; inter[1::2] = R
    w.writeframes(struct.pack("<%dh" % len(inter), *(np.clip(inter, -1, 1) * 32767).astype(int)))
print(out_wav, f"{total:.1f}s")
