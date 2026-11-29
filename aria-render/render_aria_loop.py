#!/usr/bin/env python3
"""Exocortical Aria — 3-minute loop arrangement (v2, Will EE ~1438 direction).
The extracted candidate figure (E D C D E D, whole-step) used as INSPIRATION:
it is the recurring motif, harmonized with a major chord lift, developed across
sections. Instruments: grand piano, strings, electric guitars. Natural synth:
inharmonic piano partials, velocity brightness, ensemble-detuned strings with
delayed vibrato, Karplus-Strong guitars, humanized timing/velocity, bus reverb,
reverb tail folded into the head for a seamless loop.
72 BPM, 4/4, 54 bars = exactly 180.0 s.
"""
import numpy as np
from scipy.signal import lfilter, fftconvolve
import wave, struct, os

SR = 44100
BPM = 72.0
BEAT = 60.0 / BPM
BAR = 4 * BEAT
BARS = 54
TOTAL = BARS * BAR                      # 180.0 s
TAIL = 3.0
N = int(SR * (TOTAL + TAIL))
rng = np.random.default_rng(168)

def F(m): return 440.0 * 2 ** ((m - 69) / 12)
def jit(amt): return float(rng.uniform(-amt, amt))

# ---------- instruments ----------
def piano_note(freq, dur, vel):
    n = int(SR * dur); t = np.arange(n) / SR
    B = 0.00022
    sig = np.zeros(n)
    bright = 0.7 + 0.6 * vel
    for k in range(1, 9):
        fk = k * freq * np.sqrt(1 + B * k * k)
        ak = vel * bright / (k ** 1.35)
        tau = 3.2 / (1 + 0.30 * k)
        sig += ak * np.sin(2 * np.pi * fk * t) * np.exp(-t / tau)
    # hammer transient
    m = int(SR * 0.025)
    sig[:m] += vel * 0.12 * rng.uniform(-1, 1, m) * np.exp(-np.arange(m) / SR / 0.006)
    return sig * 0.5

def strings_note(freq, dur, vel):
    n = int(SR * dur); t = np.arange(n) / SR
    sig = np.zeros(n)
    for cents in (-6, -3, 0, 3, 6):
        fr = freq * 2 ** (cents / 1200.0)
        vr = 4.6 + rng.uniform(0, 0.9)
        depth = 0.004 * np.clip((t - 0.35) / 0.8, 0, 1)
        phase = 2 * np.pi * fr * np.cumsum(1 + depth * np.sin(2 * np.pi * vr * t)) / SR
        v = np.zeros(n)
        for k in range(1, 8):
            v += (1.0 / k) * np.sin(phase * k)
        sig += v / 5.0
    atk = np.clip(t / (0.22 + rng.uniform(0, 0.15)), 0, 1)
    rel = np.clip((dur - t) / 0.3, 0, 1)
    return sig * atk * rel * vel * 0.30

def guitar_note(freq, dur, vel):
    n = int(SR * dur)
    Np = max(2, int(round(SR / freq)))
    x = np.zeros(n); x[:Np] = rng.uniform(-1, 1, Np) * np.hanning(Np)
    a = np.zeros(Np + 2); a[0] = 1.0; a[Np] = -0.498; a[Np + 1] = -0.498
    y = lfilter([1.0], a, x)
    y = np.tanh(y * 2.0)
    # pick brightness fades: one-pole via cumulative trick -> use FFT lowpass later on bus
    return y * vel * 0.5

def fft_lowpass(sig, fc):
    S = np.fft.rfft(sig); freqs = np.fft.rfftfreq(len(sig), 1 / SR)
    S[freqs > fc] = 0
    return np.fft.irfft(S, len(sig))

# ---------- buffers ----------
piano_buf = np.zeros((N, 2), dtype=np.float64)
str_buf = np.zeros((N, 2), dtype=np.float64)
gtr_buf = np.zeros((N, 2), dtype=np.float64)

def place(buf, sig, t0, pan=0.5, gain=1.0):
    s = int(SR * max(0.0, t0)); e = min(N, s + len(sig))
    if e <= s: return
    gl = np.cos(pan * np.pi / 2) * gain; gr = np.sin(pan * np.pi / 2) * gain
    buf[s:e, 0] += sig[:e - s] * gl; buf[s:e, 1] += sig[:e - s] * gr

def piano(m, t, dur_b, vel, pan=0.47):
    place(piano_buf, piano_note(F(m), dur_b * BEAT + 2.2, vel), t + jit(0.008), pan)
def strings(m, t, dur_b, vel, pan=0.5):
    place(str_buf, strings_note(F(m), dur_b * BEAT + 0.4, vel), t + jit(0.025), pan)
def guitar(m, t, dur_b, vel, pan=0.62):
    place(gtr_buf, guitar_note(F(m), dur_b * BEAT + 1.4, vel), t + jit(0.010), pan)

# ---------- harmony ----------
# chord blocks of 2 bars: (bass, [pad tones])
PROG = [
    (40, [52, 55, 59, 62]),   # Em9
    (48, [52, 55, 59, 62]),   # Cmaj9
    (50, [54, 57, 59, 64]),   # Dadd9
    (40, [52, 55, 59, 62]),   # Em9
    (40, [52, 55, 59, 62]),   # Em9
    (48, [52, 55, 59, 62]),   # Cmaj9
    (45, [52, 55, 59, 60]),   # Am9
    (50, [54, 57, 60, 64]),   # D9
]
def chord_at(bar):            # bar: 0-based
    return PROG[(bar // 2) % len(PROG)]

MOTIF = [64, 62, 60, 62, 64, 62]            # E4 D4 C4 D4 E4 D4
MRHY = [1.5, 0.5, 1.0, 1.0, 2.0, 2.0]       # beats, sums to 8 = 2 bars
HARM = [67, 66, 64, 66, 67, 66]             # G4 F#4 E4 F#4 G4 F#4 (chord-tone line)

def motif(t, vel, play=piano, notes=MOTIF, octv=0):
    tt = t
    for m, r in zip(notes, MRHY):
        play(m + octv, tt, r, vel * float(rng.uniform(0.9, 1.05)))
        tt += r * BEAT
    return tt

def pads(bar0, n_bars, vel):
    for b in range(bar0, bar0 + n_bars, 2):
        bass, tones = chord_at(b)
        t = b * BAR
        strings(bass + 12, t, 8, vel * 0.8, pan=0.5)
        for i, m in enumerate(tones):
            strings(m, t, 8, vel, pan=0.32 + 0.12 * i)

def bassline(bar0, n_bars, vel):
    for b in range(bar0, bar0 + n_bars, 2):
        bass, _ = chord_at(b)
        piano(bass, b * BAR, 4, vel, pan=0.44)
        piano(bass + 7, b * BAR + 2 * BEAT, 2, vel * 0.7, pan=0.44)

def arps(bar0, n_bars, vel, play=piano, octv=0):
    for b in range(bar0, bar0 + n_bars):
        _, tones = chord_at(b)
        seq = tones + [tones[-1] + 7]
        for i in range(8):
            play(seq[i % len(seq)] + octv, b * BAR + i * 0.5 * BEAT, 0.5,
                 vel * (0.85 + 0.15 * np.sin(i * np.pi / 4)), pan=0.55)

# ---------- sections (bars 0-based) ----------
# S1 intro 0-3: piano solo motif x2
motif(0 * BAR, 0.75); motif(2 * BAR, 0.82)
piano(40, 0, 4, 0.6); piano(40, 2 * BAR, 4, 0.6)
# S2 4-11: + strings pads + bass
pads(4, 8, 0.55); bassline(4, 8, 0.65)
for i, b in enumerate(range(4, 12, 2)): motif(b * BAR, 0.8 + 0.04 * i)
# S3 12-19: guitar lead motif (8va), piano chords sparse, strings pads
pads(12, 8, 0.6); bassline(12, 8, 0.6)
for b in range(12, 20, 2):
    motif(b * BAR, 0.85, play=guitar, octv=12)
    bass, tones = chord_at(b)
    for m in tones: piano(m, b * BAR, 6, 0.35)
# S4 20-27 lift: strings motif unison, piano arps, guitar arps soft
for b in range(20, 28, 2):
    tt = b * BAR
    for m, r in zip(MOTIF, MRHY):
        strings(m, tt, r, 0.8, pan=0.42); strings(m + 12, tt, r, 0.55, pan=0.58)
        tt += r * BEAT
arps(20, 8, 0.4); arps(20, 8, 0.22, play=guitar, octv=12)
bassline(20, 8, 0.6)
# S5 28-35: full — piano motif + guitar harmony line, pads
pads(28, 8, 0.65); bassline(28, 8, 0.7)
for b in range(28, 36, 2):
    motif(b * BAR, 0.9)
    motif(b * BAR, 0.6, play=guitar, notes=HARM)
# S6 36-43 breakdown: fragments
pads(36, 8, 0.4)
motif(36 * BAR, 0.7)
piano(62, 40 * BAR, 2, 0.55); piano(64, 40 * BAR + 2 * BEAT, 2, 0.6); piano(62, 40 * BAR + 4 * BEAT, 4, 0.55)
motif(42 * BAR, 0.72)
# S7 44-51: final full
pads(44, 8, 0.7); bassline(44, 8, 0.75)
for b in range(44, 52, 2):
    motif(b * BAR, 0.95)
    motif(b * BAR, 0.65, play=guitar, octv=12)
# S8 52-53: resolve — piano alone, long tonic
piano(64, 52 * BAR, 3, 0.7); piano(62, 52 * BAR + 3 * BEAT, 3, 0.6)
piano(64, 53 * BAR, 4, 0.75); piano(52, 53 * BAR, 4, 0.5); piano(40, 53 * BAR, 4, 0.55)
strings(52, 52 * BAR, 8, 0.35); strings(59, 52 * BAR, 8, 0.3)

# ---------- bus processing ----------
str_mix = np.stack([fft_lowpass(str_buf[:, 0], 2300), fft_lowpass(str_buf[:, 1], 2300)], 1)
gtr_mix = np.stack([fft_lowpass(gtr_buf[:, 0], 4200), fft_lowpass(gtr_buf[:, 1], 4200)], 1)
# guitar slap echo on the mix
d = int(SR * 0.375)
gtr_mix[d:] += gtr_mix[:-d] * 0.22
dry = piano_buf * 0.95 + str_mix * 0.9 + gtr_mix * 0.9
# reverb: stereo exp-decay noise IR, lowpassed
ir_n = int(SR * 2.2)
ir = rng.uniform(-1, 1, (ir_n, 2)) * np.exp(-np.arange(ir_n) / SR / 0.55)[:, None]
ir[:, 0] = fft_lowpass(ir[:, 0], 3400); ir[:, 1] = fft_lowpass(ir[:, 1], 3400)
wet = np.stack([fftconvolve(dry[:, 0], ir[:, 0])[:N], fftconvolve(dry[:, 1], ir[:, 1])[:N]], 1)
mix = dry + wet * 0.33
mix = np.tanh(mix * 1.05)
# loop fold: wrap the tail past 180 s into the head
M = int(SR * TOTAL)
out = mix[:M].copy()
_tail = mix[M:M + int(SR * TAIL)]
out[:len(_tail)] += _tail
peak = np.max(np.abs(out)); out = out / peak * 0.89

here = os.path.dirname(os.path.abspath(__file__))
wav_path = os.path.join(here, "aria-loop.wav")
with wave.open(wav_path, "wb") as w:
    w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
    inter = np.empty(M * 2); inter[0::2] = out[:, 0]; inter[1::2] = out[:, 1]
    w.writeframes(struct.pack("<%dh" % len(inter), *(np.clip(inter, -1, 1) * 32767).astype(int)))
print(wav_path, f"{TOTAL:.1f}s peak-in {peak:.3f}")
