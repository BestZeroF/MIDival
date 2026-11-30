#!/usr/bin/env python3
"""
Generador determinista del Lote 1 de efectos de sonido (SFX) retro-medievales para MIDival.
Sintetiza 77 archivos .wav (16-bit PCM mono, 22050 Hz, normalizados a pico 0.85, fade-in/out 5 ms)
dentro de res://assets/audio/sfx/ usando únicamente librería estándar de Python.
"""

import math
import os
import random
import struct
import wave

SAMPLE_RATE = 22050
TWO_PI = 2.0 * math.pi
TARGET_PEAK = 0.85
FADE_MS = 5.0


# ============================================================================
# UTILIDADES DSP DETERMINISTAS
# ============================================================================

def make_rng(name: str) -> random.Random:
    seed = 0x5F3759DF
    for ch in name:
        seed = ((seed * 131) + ord(ch)) & 0xFFFFFFFF
    return random.Random(seed)


def num_samples(duration_s: float) -> int:
    return max(1, int(round(duration_s * SAMPLE_RATE)))


def osc_sine(phase: float) -> float:
    return math.sin(phase)


def osc_tri(phase: float) -> float:
    p = (phase / TWO_PI) % 1.0
    return 4.0 * abs(p - 0.5) - 1.0


def osc_saw(phase: float) -> float:
    p = (phase / TWO_PI) % 1.0
    return 2.0 * p - 1.0


def osc_square(phase: float, duty: float = 0.5) -> float:
    p = (phase / TWO_PI) % 1.0
    return 1.0 if p < duty else -1.0


def exp_decay(t: float, tau: float) -> float:
    if tau <= 1e-6:
        return 0.0
    return math.exp(-t / tau)


def env_ar(t: float, attack: float, decay: float) -> float:
    if t < 0.0:
        return 0.0
    if attack > 1e-6 and t < attack:
        return t / attack
    return exp_decay(t - attack, decay)


def env_trapezoid(t: float, dur: float, attack: float, release: float) -> float:
    if t < 0.0 or t >= dur:
        return 0.0
    if attack > 1e-6 and t < attack:
        return t / attack
    rem = dur - t
    if release > 1e-6 and rem < release:
        return rem / release
    return 1.0


def lowpass_filter(samples: list[float], cutoff_hz: float) -> list[float]:
    if not samples:
        return samples
    rc = 1.0 / (TWO_PI * max(20.0, min(cutoff_hz, SAMPLE_RATE * 0.45)))
    dt = 1.0 / SAMPLE_RATE
    alpha = dt / (rc + dt)
    out = [0.0] * len(samples)
    y = samples[0]
    for i, x in enumerate(samples):
        y += alpha * (x - y)
        out[i] = y
    return out


def highpass_filter(samples: list[float], cutoff_hz: float) -> list[float]:
    if not samples:
        return samples
    rc = 1.0 / (TWO_PI * max(20.0, min(cutoff_hz, SAMPLE_RATE * 0.45)))
    dt = 1.0 / SAMPLE_RATE
    alpha = rc / (rc + dt)
    out = [0.0] * len(samples)
    y = 0.0
    prev_x = samples[0]
    for i, x in enumerate(samples):
        y = alpha * (y + x - prev_x)
        prev_x = x
        out[i] = y
    return out


def biquad_bandpass(samples: list[float], center_hz: float, q: float = 2.0) -> list[float]:
    if not samples:
        return samples
    fc = max(30.0, min(center_hz, SAMPLE_RATE * 0.44))
    w0 = TWO_PI * fc / SAMPLE_RATE
    alpha = math.sin(w0) / (2.0 * max(0.25, q))
    b0 = alpha
    b1 = 0.0
    b2 = -alpha
    a0 = 1.0 + alpha
    a1 = -2.0 * math.cos(w0)
    a2 = 1.0 - alpha

    b0 /= a0
    b1 /= a0
    b2 /= a0
    a1 /= a0
    a2 /= a0

    out = [0.0] * len(samples)
    x1 = x2 = y1 = y2 = 0.0
    for i, x0 in enumerate(samples):
        y0 = b0 * x0 + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
        out[i] = y0
        x2, x1 = x1, x0
        y2, y1 = y1, y0
    return out


def sweep_bandpass_noise(
    rng: random.Random,
    dur: float,
    f_start: float,
    f_end: float,
    q: float = 2.5,
    amp_fn=None,
) -> list[float]:
    n = num_samples(dur)
    out = [0.0] * n
    x1 = x2 = y1 = y2 = 0.0
    for i in range(n):
        u = i / max(1, n - 1)
        fc = f_start * ((f_end / max(1.0, f_start)) ** u)
        fc = max(40.0, min(fc, SAMPLE_RATE * 0.43))
        w0 = TWO_PI * fc / SAMPLE_RATE
        alpha = math.sin(w0) / (2.0 * max(0.3, q))
        a0 = 1.0 + alpha
        b0 = alpha / a0
        b2 = -alpha / a0
        a1 = (-2.0 * math.cos(w0)) / a0
        a2 = (1.0 - alpha) / a0

        x0 = rng.uniform(-1.0, 1.0)
        y0 = b0 * x0 + b2 * x2 - a1 * y1 - a2 * y2
        x2, x1 = x1, x0
        y2, y1 = y1, y0
        env = amp_fn(i / SAMPLE_RATE, u) if amp_fn is not None else 1.0
        out[i] = y0 * env
    return out


def add_echo(samples: list[float], delay_s: float, feedback: float = 0.35, wet: float = 0.35) -> list[float]:
    delay_n = max(1, int(round(delay_s * SAMPLE_RATE)))
    n = len(samples)
    out = list(samples)
    for i in range(delay_n, n):
        out[i] += out[i - delay_n] * feedback * wet
    return out


def soft_clip(samples: list[float], drive: float = 1.5) -> list[float]:
    norm = math.tanh(drive) if drive > 1e-4 else 1.0
    return [math.tanh(x * drive) / norm for x in samples]


def mix_into(dest: list[float], src: list[float], gain: float = 1.0, offset_s: float = 0.0) -> None:
    start = int(round(offset_s * SAMPLE_RATE))
    n_dest = len(dest)
    for i, val in enumerate(src):
        idx = start + i
        if 0 <= idx < n_dest:
            dest[idx] += val * gain


def synth_sweep(
    dur: float,
    f_start: float,
    f_end: float,
    wave_fn=osc_sine,
    amp_fn=None,
    exp_curve: bool = True,
    vibrato_hz: float = 0.0,
    vibrato_depth: float = 0.0,
) -> list[float]:
    n = num_samples(dur)
    out = [0.0] * n
    phase = 0.0
    dt = 1.0 / SAMPLE_RATE
    for i in range(n):
        t = i * dt
        u = i / max(1, n - 1)
        if exp_curve and f_start > 1.0 and f_end > 1.0:
            freq = f_start * ((f_end / f_start) ** u)
        else:
            freq = f_start + (f_end - f_start) * u
        if vibrato_hz > 0.0 and vibrato_depth > 0.0:
            freq *= 1.0 + vibrato_depth * math.sin(TWO_PI * vibrato_hz * t)
        phase += TWO_PI * max(1.0, freq) * dt
        env = amp_fn(t, u) if amp_fn is not None else 1.0
        out[i] = wave_fn(phase) * env
    return out


def synth_metallic_clang(
    rng: random.Random,
    dur: float,
    base_hz: float,
    ratios: list[tuple[float, float, float]],
    noise_gain: float = 0.25,
    noise_decay: float = 0.035,
) -> list[float]:
    """Síntesis modal inarmónica para acero, espadas, escudos y campanas medievales."""
    n = num_samples(dur)
    out = [0.0] * n
    dt = 1.0 / SAMPLE_RATE
    phases = [rng.uniform(0.0, TWO_PI) for _ in ratios]
    for i in range(n):
        t = i * dt
        s = 0.0
        for idx, (ratio, amp, tau) in enumerate(ratios):
            phases[idx] += TWO_PI * (base_hz * ratio) * dt
            s += math.sin(phases[idx]) * amp * exp_decay(t, tau)
        if noise_gain > 0.0:
            s += rng.uniform(-1.0, 1.0) * noise_gain * exp_decay(t, noise_decay)
        out[i] = s
    return out


def synth_note_sequence(
    notes_hz: list[tuple[float, float, float]],
    total_dur: float,
    wave_fn=osc_tri,
    harm_gain: float = 0.35,
) -> list[float]:
    """notes_hz: lista de (inicio_s, dur_s, freq_hz)."""
    n = num_samples(total_dur)
    out = [0.0] * n
    dt = 1.0 / SAMPLE_RATE
    for start_s, dur_s, freq in notes_hz:
        start_i = int(round(start_s * SAMPLE_RATE))
        len_i = num_samples(dur_s)
        ph1 = 0.0
        ph2 = 0.0
        for j in range(len_i):
            idx = start_i + j
            if idx >= n:
                break
            t = j * dt
            env = env_trapezoid(t, dur_s, 0.008, min(0.06, dur_s * 0.45))
            ph1 += TWO_PI * freq * dt
            ph2 += TWO_PI * (freq * 2.0) * dt
            val = (wave_fn(ph1) + harm_gain * osc_sine(ph2) + 0.15 * osc_square(ph1, 0.25)) * env
            out[idx] += val
    return out


def finalize_samples(samples: list[float]) -> bytes:
    """Remueve DC, aplica fade-in/fade-out de 5 ms, normaliza pico a 0.85 y empaca PCM 16-bit."""
    n = len(samples)
    if n == 0:
        return b""

    mean = sum(samples) / n
    centered = [x - mean for x in samples]

    fade_n = min(n // 2, max(1, int(round((FADE_MS / 1000.0) * SAMPLE_RATE))))
    for i in range(fade_n):
        w = 0.5 * (1.0 - math.cos(math.pi * i / fade_n))
        centered[i] *= w
        centered[n - 1 - i] *= w

    peak = max((abs(x) for x in centered), default=0.0)
    scale = (TARGET_PEAK / peak) if peak > 1e-9 else 0.0

    pcm = bytearray(n * 2)
    for i, x in enumerate(centered):
        v = max(-1.0, min(1.0, x * scale))
        iv = int(round(v * 32767.0))
        iv = max(-32767, min(32767, iv))
        struct.pack_into("<h", pcm, i * 2, iv)
    return bytes(pcm)


def write_wav(path: str, samples: list[float]) -> None:
    pcm = finalize_samples(samples)
    with wave.open(path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SAMPLE_RATE)
        wf.writeframes(pcm)


# ============================================================================
# A. JUGADOR BASE, MOVIMIENTO Y DEFENSA (18 SFX)
# ============================================================================

def gen_player_footstep(rng: random.Random) -> list[float]:
    dur = 0.09
    thud = synth_sweep(dur, 135.0, 48.0, osc_sine, lambda t, u: exp_decay(t, 0.025))
    grit = [rng.uniform(-1.0, 1.0) * exp_decay(i / SAMPLE_RATE, 0.018) for i in range(num_samples(dur))]
    grit = biquad_bandpass(grit, 920.0, 1.4)
    out = [0.0] * num_samples(dur)
    mix_into(out, thud, 0.85)
    mix_into(out, grit, 0.65)
    return lowpass_filter(out, 2400.0)


def gen_player_jump(rng: random.Random) -> list[float]:
    dur = 0.16
    tone = synth_sweep(dur, 170.0, 430.0, osc_tri, lambda t, u: env_ar(t, 0.015, 0.065))
    whoosh = sweep_bandpass_noise(rng, dur, 400.0, 1500.0, 1.8, lambda t, u: env_ar(t, 0.02, 0.055))
    out = [0.0] * num_samples(dur)
    mix_into(out, tone, 0.75)
    mix_into(out, whoosh, 0.45)
    return out


def gen_player_air_jump(rng: random.Random) -> list[float]:
    dur = 0.18
    shimmer = synth_sweep(dur, 360.0, 880.0, osc_sine, lambda t, u: env_ar(t, 0.012, 0.07))
    overtone = synth_sweep(dur, 720.0, 1420.0, osc_tri, lambda t, u: env_ar(t, 0.018, 0.055))
    breeze = sweep_bandpass_noise(rng, dur, 950.0, 3200.0, 2.4, lambda t, u: env_ar(t, 0.015, 0.06))
    out = [0.0] * num_samples(dur)
    mix_into(out, shimmer, 0.65)
    mix_into(out, overtone, 0.35)
    mix_into(out, breeze, 0.65)
    return out


def gen_player_dash(rng: random.Random) -> list[float]:
    dur = 0.18
    wind = sweep_bandpass_noise(rng, dur, 2200.0, 480.0, 1.6, lambda t, u: env_ar(t, 0.012, 0.065))
    sub = synth_sweep(dur, 210.0, 75.0, osc_sine, lambda t, u: exp_decay(t, 0.045))
    out = [0.0] * num_samples(dur)
    mix_into(out, wind, 1.0)
    mix_into(out, sub, 0.55)
    return soft_clip(out, 1.3)


def gen_player_slide(rng: random.Random) -> list[float]:
    dur = 0.35
    n = num_samples(dur)
    raw = [0.0] * n
    for i in range(n):
        t = i / SAMPLE_RATE
        grain = 0.65 + 0.35 * math.sin(TWO_PI * 34.0 * t + rng.uniform(-0.4, 0.4))
        env = env_trapezoid(t, dur, 0.03, 0.11)
        raw[i] = rng.uniform(-1.0, 1.0) * grain * env
    band1 = biquad_bandpass(raw, 1350.0, 1.1)
    band2 = lowpass_filter(raw, 520.0)
    out = [0.0] * n
    mix_into(out, band1, 0.85)
    mix_into(out, band2, 0.50)
    return out


def gen_player_slide_jump(rng: random.Random) -> list[float]:
    dur = 0.22
    boost = synth_sweep(dur, 180.0, 640.0, osc_saw, lambda t, u: env_ar(t, 0.012, 0.085))
    boost = lowpass_filter(boost, 1800.0)
    gust = sweep_bandpass_noise(rng, dur, 600.0, 2600.0, 1.8, lambda t, u: env_ar(t, 0.015, 0.075))
    kick = synth_sweep(dur, 150.0, 55.0, osc_sine, lambda t, u: exp_decay(t, 0.03))
    out = [0.0] * num_samples(dur)
    mix_into(out, boost, 0.70)
    mix_into(out, gust, 0.80)
    mix_into(out, kick, 0.50)
    return out


def gen_player_swap_weapon(rng: random.Random) -> list[float]:
    dur = 0.14
    scrape = sweep_bandpass_noise(rng, dur, 1400.0, 4200.0, 4.0, lambda t, u: env_ar(t, 0.01, 0.045))
    zing = synth_sweep(dur, 1250.0, 2400.0, osc_sine, lambda t, u: env_ar(t, 0.008, 0.04))
    click = synth_metallic_clang(rng, dur, 680.0, [(1.0, 0.6, 0.025), (2.41, 0.4, 0.02)], 0.15, 0.015)
    out = [0.0] * num_samples(dur)
    mix_into(out, scrape, 0.90)
    mix_into(out, zing, 0.45)
    mix_into(out, click, 0.55, 0.03)
    return out


def gen_player_melee_charge(rng: random.Random) -> list[float]:
    dur = 0.25
    hum = synth_sweep(dur, 120.0, 340.0, osc_saw, lambda t, u: env_trapezoid(t, dur, 0.04, 0.05))
    hum = lowpass_filter(hum, 950.0)
    ring = synth_sweep(dur, 440.0, 980.0, osc_tri, lambda t, u: env_trapezoid(t, dur, 0.05, 0.05))
    scrape = sweep_bandpass_noise(rng, dur, 700.0, 2100.0, 3.0, lambda t, u: env_trapezoid(t, dur, 0.04, 0.05))
    out = [0.0] * num_samples(dur)
    mix_into(out, hum, 0.65)
    mix_into(out, ring, 0.45)
    mix_into(out, scrape, 0.40)
    return out


def gen_player_melee_charged_slash(rng: random.Random) -> list[float]:
    dur = 0.34
    sub = synth_sweep(dur, 165.0, 42.0, osc_sine, lambda t, u: exp_decay(t, 0.11))
    whoosh = sweep_bandpass_noise(rng, dur, 2100.0, 320.0, 1.4, lambda t, u: env_ar(t, 0.012, 0.10))
    blade = synth_sweep(dur, 1150.0, 420.0, osc_saw, lambda t, u: env_ar(t, 0.01, 0.07))
    blade = highpass_filter(blade, 450.0)
    clang = synth_metallic_clang(rng, dur, 520.0, [(1.0, 0.5, 0.08), (1.73, 0.35, 0.06), (2.91, 0.25, 0.04)], 0.2, 0.03)
    out = [0.0] * num_samples(dur)
    mix_into(out, sub, 0.95)
    mix_into(out, whoosh, 1.0)
    mix_into(out, blade, 0.45)
    mix_into(out, clang, 0.45, 0.015)
    return soft_clip(out, 1.6)


def gen_player_parry_attempt(rng: random.Random) -> list[float]:
    dur = 0.12
    clang = synth_metallic_clang(rng, dur, 780.0, [(1.0, 0.7, 0.035), (1.84, 0.5, 0.025), (3.12, 0.3, 0.018)], 0.35, 0.02)
    swish = sweep_bandpass_noise(rng, dur, 900.0, 2400.0, 2.5, lambda t, u: env_ar(t, 0.008, 0.035))
    out = [0.0] * num_samples(dur)
    mix_into(out, clang, 0.85)
    mix_into(out, swish, 0.45)
    return out


def gen_player_parry_success(rng: random.Random) -> list[float]:
    dur = 0.42
    bell = synth_metallic_clang(
        rng,
        dur,
        880.0,
        [
            (1.0, 1.0, 0.17),
            (1.5, 0.75, 0.15),
            (2.0, 0.65, 0.13),
            (2.76, 0.45, 0.09),
            (4.02, 0.30, 0.06),
        ],
        noise_gain=0.45,
        noise_decay=0.015,
    )
    gold_shimmer = synth_sweep(dur, 1760.0, 2640.0, osc_sine, lambda t, u: env_ar(t, 0.008, 0.14))
    punch = synth_sweep(dur, 240.0, 85.0, osc_sine, lambda t, u: exp_decay(t, 0.04))
    out = [0.0] * num_samples(dur)
    mix_into(out, bell, 0.95)
    mix_into(out, gold_shimmer, 0.42)
    mix_into(out, punch, 0.55)
    return add_echo(out, 0.065, 0.35, 0.35)


def gen_player_parry_fail(rng: random.Random) -> list[float]:
    dur = 0.20
    dull = synth_sweep(dur, 260.0, 110.0, osc_tri, lambda t, u: env_ar(t, 0.01, 0.085))
    dull2 = synth_sweep(dur, 185.0, 82.0, osc_saw, lambda t, u: env_ar(t, 0.01, 0.07))
    out = [0.0] * num_samples(dur)
    mix_into(out, dull, 0.75)
    mix_into(out, dull2, 0.45)
    return lowpass_filter(out, 650.0)


def gen_player_block_hit(rng: random.Random) -> list[float]:
    dur = 0.18
    thud = synth_sweep(dur, 190.0, 62.0, osc_sine, lambda t, u: exp_decay(t, 0.045))
    steel = synth_metallic_clang(rng, dur, 430.0, [(1.0, 0.8, 0.065), (1.62, 0.55, 0.048), (2.74, 0.35, 0.032)], 0.5, 0.022)
    out = [0.0] * num_samples(dur)
    mix_into(out, thud, 0.85)
    mix_into(out, steel, 0.75)
    return soft_clip(lowpass_filter(out, 2800.0), 1.4)


def gen_player_shield_break(rng: random.Random) -> list[float]:
    dur = 0.45
    n = num_samples(dur)
    out = [0.0] * n
    crack = [rng.uniform(-1.0, 1.0) * exp_decay(i / SAMPLE_RATE, 0.045) for i in range(n)]
    crack = highpass_filter(crack, 700.0)
    shatter = synth_metallic_clang(
        rng,
        dur,
        540.0,
        [(1.0, 0.7, 0.14), (1.37, 0.6, 0.11), (2.19, 0.5, 0.08), (3.41, 0.4, 0.06)],
        0.55,
        0.04,
    )
    drop = synth_sweep(dur, 380.0, 68.0, osc_saw, lambda t, u: env_ar(t, 0.01, 0.18))
    drop = lowpass_filter(drop, 900.0)
    mix_into(out, crack, 0.85)
    mix_into(out, shatter, 0.75, 0.015)
    mix_into(out, drop, 0.80, 0.02)
    return soft_clip(add_echo(out, 0.075, 0.4, 0.38), 1.6)


def gen_player_hurt(rng: random.Random) -> list[float]:
    dur = 0.18
    impact = synth_sweep(dur, 180.0, 52.0, osc_sine, lambda t, u: exp_decay(t, 0.055))
    grunt = synth_sweep(dur, 240.0, 115.0, osc_saw, lambda t, u: env_ar(t, 0.008, 0.06))
    grunt = biquad_bandpass(grunt, 420.0, 1.6)
    slap = [rng.uniform(-1.0, 1.0) * exp_decay(i / SAMPLE_RATE, 0.022) for i in range(num_samples(dur))]
    slap = lowpass_filter(slap, 1400.0)
    out = [0.0] * num_samples(dur)
    mix_into(out, impact, 0.90)
    mix_into(out, grunt, 0.65)
    mix_into(out, slap, 0.50)
    return soft_clip(out, 1.5)


def gen_player_death(rng: random.Random) -> list[float]:
    dur = 0.65
    fall = synth_sweep(dur, 240.0, 44.0, osc_saw, lambda t, u: env_ar(t, 0.02, 0.28))
    fall = lowpass_filter(fall, 620.0)
    doom = synth_sweep(dur, 130.0, 36.0, osc_sine, lambda t, u: env_ar(t, 0.02, 0.32))
    thud = synth_sweep(0.20, 120.0, 35.0, osc_sine, lambda t, u: exp_decay(t, 0.06))
    clang = synth_metallic_clang(rng, 0.30, 310.0, [(1.0, 0.5, 0.10), (1.42, 0.35, 0.08)], 0.25, 0.03)
    out = [0.0] * num_samples(dur)
    mix_into(out, fall, 0.75)
    mix_into(out, doom, 0.85)
    mix_into(out, thud, 0.70, 0.22)
    mix_into(out, clang, 0.40, 0.24)
    return add_echo(out, 0.11, 0.35, 0.30)


def gen_player_revive(rng: random.Random) -> list[float]:
    dur = 0.60
    # Arpegio luminoso Do mayor + novena (C5-E5-G5-B5-C6)
    notes = [
        (0.00, 0.18, 523.25),
        (0.08, 0.20, 659.25),
        (0.16, 0.22, 783.99),
        (0.24, 0.24, 987.77),
        (0.32, 0.28, 1046.50),
    ]
    arp = synth_note_sequence(notes, dur, osc_sine, 0.45)
    shimmer = sweep_bandpass_noise(rng, dur, 1200.0, 4600.0, 4.5, lambda t, u: env_trapezoid(t, dur, 0.05, 0.18))
    out = [0.0] * num_samples(dur)
    mix_into(out, arp, 0.90)
    mix_into(out, shimmer, 0.28)
    return add_echo(out, 0.09, 0.42, 0.38)


def gen_player_level_up(rng: random.Random) -> list[float]:
    dur = 0.55
    # Fanfarria retro-medieval de 4 notas ascendentes (D4-F#4-A4-D5)
    notes = [
        (0.00, 0.11, 293.66),
        (0.10, 0.11, 369.99),
        (0.20, 0.11, 440.00),
        (0.30, 0.25, 587.33),
    ]
    brass = synth_note_sequence(notes, dur, osc_saw, 0.30)
    brass = lowpass_filter(brass, 2600.0)
    chime = synth_note_sequence([(0.30, 0.25, 1174.66)], dur, osc_sine, 0.20)
    out = [0.0] * num_samples(dur)
    mix_into(out, brass, 0.90)
    mix_into(out, chime, 0.35)
    return add_echo(out, 0.075, 0.32, 0.30)


# ============================================================================
# B. CABALLERO (10 SFX)
# ============================================================================

def gen_knight_sword_swing(rng: random.Random) -> list[float]:
    dur = 0.16
    whoosh = sweep_bandpass_noise(rng, dur, 2200.0, 620.0, 1.8, lambda t, u: env_ar(t, 0.012, 0.048))
    edge = synth_sweep(dur, 980.0, 380.0, osc_tri, lambda t, u: env_ar(t, 0.008, 0.038))
    out = [0.0] * num_samples(dur)
    mix_into(out, whoosh, 0.95)
    mix_into(out, edge, 0.45)
    return out


def gen_knight_rapier_thrust(rng: random.Random) -> list[float]:
    dur = 0.11
    zip_s = sweep_bandpass_noise(rng, dur, 3600.0, 1250.0, 3.2, lambda t, u: env_ar(t, 0.006, 0.03))
    tip = synth_sweep(dur, 2100.0, 920.0, osc_sine, lambda t, u: env_ar(t, 0.005, 0.025))
    out = [0.0] * num_samples(dur)
    mix_into(out, zip_s, 0.95)
    mix_into(out, tip, 0.60)
    return out


def gen_knight_claymore_swing(rng: random.Random) -> list[float]:
    dur = 0.32
    whoosh = sweep_bandpass_noise(rng, dur, 1300.0, 220.0, 1.3, lambda t, u: env_ar(t, 0.025, 0.10))
    bass = synth_sweep(dur, 180.0, 52.0, osc_tri, lambda t, u: env_ar(t, 0.02, 0.11))
    steel = synth_sweep(dur, 620.0, 210.0, osc_saw, lambda t, u: env_ar(t, 0.018, 0.075))
    steel = lowpass_filter(steel, 1300.0)
    out = [0.0] * num_samples(dur)
    mix_into(out, whoosh, 0.95)
    mix_into(out, bass, 0.85)
    mix_into(out, steel, 0.40)
    return soft_clip(out, 1.35)


def gen_knight_wood_shield_block(rng: random.Random) -> list[float]:
    dur = 0.16
    knock = synth_sweep(dur, 290.0, 115.0, osc_tri, lambda t, u: exp_decay(t, 0.032))
    body = synth_metallic_clang(rng, dur, 220.0, [(1.0, 0.85, 0.038), (1.48, 0.55, 0.028), (2.15, 0.30, 0.018)], 0.45, 0.016)
    out = [0.0] * num_samples(dur)
    mix_into(out, knock, 0.90)
    mix_into(out, body, 0.70)
    return lowpass_filter(out, 1550.0)


def gen_knight_magic_shield_buff(rng: random.Random) -> list[float]:
    dur = 0.40
    chime = synth_note_sequence([(0.0, 0.22, 659.25), (0.07, 0.24, 987.77), (0.14, 0.26, 1318.51)], dur, osc_sine, 0.4)
    crystal = synth_sweep(dur, 880.0, 2100.0, osc_tri, lambda t, u: env_ar(t, 0.02, 0.14))
    sparkle = sweep_bandpass_noise(rng, dur, 2200.0, 5200.0, 5.0, lambda t, u: env_ar(t, 0.03, 0.13))
    out = [0.0] * num_samples(dur)
    mix_into(out, chime, 0.85)
    mix_into(out, crystal, 0.50)
    mix_into(out, sparkle, 0.35)
    return add_echo(out, 0.08, 0.38, 0.35)


def gen_knight_bow_draw(rng: random.Random) -> list[float]:
    dur = 0.28
    n = num_samples(dur)
    creak = [0.0] * n
    dt = 1.0 / SAMPLE_RATE
    ph = 0.0
    for i in range(n):
        t = i * dt
        u = i / max(1, n - 1)
        freq = 160.0 + 180.0 * u + 28.0 * math.sin(TWO_PI * 24.0 * t)
        ph += TWO_PI * freq * dt
        pulse = 0.55 + 0.45 * math.sin(TWO_PI * (18.0 + 22.0 * u) * t)
        env = env_trapezoid(t, dur, 0.03, 0.05)
        creak[i] = (osc_saw(ph) * 0.55 + rng.uniform(-0.45, 0.45)) * pulse * env
    wood = biquad_bandpass(creak, 780.0, 2.2)
    string_t = synth_sweep(dur, 180.0, 310.0, osc_tri, lambda t, u: env_trapezoid(t, dur, 0.03, 0.05))
    out = [0.0] * n
    mix_into(out, wood, 0.90)
    mix_into(out, string_t, 0.35)
    return out


def gen_knight_bow_release(rng: random.Random) -> list[float]:
    dur = 0.20
    twang = synth_sweep(dur, 290.0, 145.0, osc_tri, lambda t, u: exp_decay(t, 0.055), vibrato_hz=42.0, vibrato_depth=0.04)
    twang_h = synth_sweep(dur, 580.0, 290.0, osc_sine, lambda t, u: exp_decay(t, 0.035))
    arrow = sweep_bandpass_noise(rng, dur, 3400.0, 1100.0, 3.0, lambda t, u: env_ar(t, 0.008, 0.055))
    out = [0.0] * num_samples(dur)
    mix_into(out, twang, 0.85)
    mix_into(out, twang_h, 0.40)
    mix_into(out, arrow, 0.75, 0.012)
    return out


def gen_knight_crossbow_shoot(rng: random.Random) -> list[float]:
    dur = 0.15
    snap = [rng.uniform(-1.0, 1.0) * exp_decay(i / SAMPLE_RATE, 0.012) for i in range(num_samples(dur))]
    snap = biquad_bandpass(snap, 1800.0, 1.5)
    latch = synth_metallic_clang(rng, dur, 640.0, [(1.0, 0.8, 0.025), (2.3, 0.5, 0.018)], 0.3, 0.012)
    bolt = sweep_bandpass_noise(rng, dur, 3800.0, 1400.0, 3.5, lambda t, u: env_ar(t, 0.006, 0.038))
    out = [0.0] * num_samples(dur)
    mix_into(out, snap, 0.85)
    mix_into(out, latch, 0.75)
    mix_into(out, bolt, 0.70, 0.01)
    return soft_clip(out, 1.35)


def gen_knight_bomb_throw(rng: random.Random) -> list[float]:
    dur = 0.22
    toss = sweep_bandpass_noise(rng, dur, 1100.0, 380.0, 1.6, lambda t, u: env_ar(t, 0.015, 0.07))
    fuse = [rng.uniform(-1.0, 1.0) * env_trapezoid(i / SAMPLE_RATE, dur, 0.01, 0.04) for i in range(num_samples(dur))]
    fuse = highpass_filter(fuse, 3600.0)
    out = [0.0] * num_samples(dur)
    mix_into(out, toss, 0.85)
    mix_into(out, fuse, 0.55)
    return out


def gen_weapon_bomb_explode(rng: random.Random) -> list[float]:
    dur = 0.50
    n = num_samples(dur)
    sub = synth_sweep(dur, 125.0, 28.0, osc_sine, lambda t, u: exp_decay(t, 0.17))
    blast = [rng.uniform(-1.0, 1.0) * exp_decay(i / SAMPLE_RATE, 0.15) for i in range(n)]
    low_blast = lowpass_filter(blast, 520.0)
    mid_blast = biquad_bandpass(blast, 1150.0, 0.9)
    crack = [rng.uniform(-1.0, 1.0) * exp_decay(i / SAMPLE_RATE, 0.025) for i in range(n)]
    out = [0.0] * n
    mix_into(out, sub, 1.0)
    mix_into(out, low_blast, 0.95)
    mix_into(out, mid_blast, 0.55)
    mix_into(out, crack, 0.65)
    return soft_clip(out, 2.2)


# ============================================================================
# C. BÁRBARO (10 SFX)
# ============================================================================

def gen_barbarian_axe_swing(rng: random.Random) -> list[float]:
    dur = 0.22
    whoosh = sweep_bandpass_noise(rng, dur, 1550.0, 310.0, 1.4, lambda t, u: env_ar(t, 0.018, 0.075))
    weight = synth_sweep(dur, 210.0, 68.0, osc_saw, lambda t, u: env_ar(t, 0.015, 0.07))
    weight = lowpass_filter(weight, 680.0)
    out = [0.0] * num_samples(dur)
    mix_into(out, whoosh, 0.95)
    mix_into(out, weight, 0.70)
    return soft_clip(out, 1.4)


def gen_barbarian_hammer_slam(rng: random.Random) -> list[float]:
    dur = 0.38
    n = num_samples(dur)
    sub = synth_sweep(dur, 140.0, 30.0, osc_sine, lambda t, u: exp_decay(t, 0.13))
    crunch = [rng.uniform(-1.0, 1.0) * exp_decay(i / SAMPLE_RATE, 0.065) for i in range(n)]
    crunch = lowpass_filter(crunch, 980.0)
    anvil = synth_metallic_clang(rng, dur, 260.0, [(1.0, 0.6, 0.09), (1.88, 0.35, 0.06)], 0.3, 0.025)
    out = [0.0] * n
    mix_into(out, sub, 1.0)
    mix_into(out, crunch, 0.85)
    mix_into(out, anvil, 0.45)
    return soft_clip(add_echo(out, 0.09, 0.38, 0.35), 1.9)


def gen_barbarian_dual_axe_swing(rng: random.Random) -> list[float]:
    dur = 0.13
    whoosh = sweep_bandpass_noise(rng, dur, 2400.0, 680.0, 1.7, lambda t, u: env_ar(t, 0.008, 0.04))
    bite = synth_sweep(dur, 420.0, 150.0, osc_saw, lambda t, u: exp_decay(t, 0.035))
    bite = lowpass_filter(bite, 1200.0)
    out = [0.0] * num_samples(dur)
    mix_into(out, whoosh, 0.95)
    mix_into(out, bite, 0.55)
    return soft_clip(out, 1.35)


def gen_barbarian_tomahawk_throw(rng: random.Random) -> list[float]:
    dur = 0.22
    n = num_samples(dur)
    dt = 1.0 / SAMPLE_RATE
    raw = [0.0] * n
    for i in range(n):
        t = i * dt
        spin = 0.55 + 0.45 * math.sin(TWO_PI * 26.0 * t)
        raw[i] = rng.uniform(-1.0, 1.0) * spin * env_trapezoid(t, dur, 0.015, 0.07)
    whir = biquad_bandpass(raw, 980.0, 1.8)
    hum = synth_sweep(dur, 320.0, 180.0, osc_tri, lambda t, u: env_ar(t, 0.015, 0.08), vibrato_hz=26.0, vibrato_depth=0.14)
    out = [0.0] * n
    mix_into(out, whir, 0.90)
    mix_into(out, hum, 0.55)
    return out


def gen_barbarian_chain_throw(rng: random.Random) -> list[float]:
    dur = 0.26
    out = [0.0] * num_samples(dur)
    toss = sweep_bandpass_noise(rng, dur, 1400.0, 420.0, 1.6, lambda t, u: env_ar(t, 0.015, 0.09))
    mix_into(out, toss, 0.75)
    for k in range(5):
        offset = 0.02 + k * 0.042
        clink = synth_metallic_clang(
            rng,
            0.07,
            1350.0 + k * 140.0,
            [(1.0, 0.7, 0.022), (1.71, 0.5, 0.018), (2.83, 0.35, 0.014)],
            0.25,
            0.01,
        )
        mix_into(out, clink, 0.52, offset)
    return out


def gen_barbarian_chain_pull(rng: random.Random) -> list[float]:
    dur = 0.28
    out = [0.0] * num_samples(dur)
    hook = synth_metallic_clang(rng, 0.14, 720.0, [(1.0, 0.9, 0.055), (1.89, 0.65, 0.04), (3.04, 0.4, 0.028)], 0.4, 0.02)
    mix_into(out, hook, 0.95, 0.0)
    for k in range(5):
        offset = 0.05 + k * 0.04
        rattle = synth_metallic_clang(
            rng,
            0.06,
            1100.0 + (k % 2) * 320.0,
            [(1.0, 0.65, 0.02), (2.14, 0.45, 0.015)],
            0.3,
            0.01,
        )
        mix_into(out, rattle, 0.55, offset)
    drag = synth_sweep(dur, 180.0, 320.0, osc_saw, lambda t, u: env_trapezoid(t, dur, 0.03, 0.07))
    drag = lowpass_filter(drag, 720.0)
    mix_into(out, drag, 0.45)
    return soft_clip(out, 1.4)


def gen_barbarian_grab(rng: random.Random) -> list[float]:
    dur = 0.18
    thump = synth_sweep(dur, 155.0, 48.0, osc_sine, lambda t, u: exp_decay(t, 0.05))
    slap = [rng.uniform(-1.0, 1.0) * exp_decay(i / SAMPLE_RATE, 0.028) for i in range(num_samples(dur))]
    slap = lowpass_filter(slap, 1100.0)
    grip = synth_sweep(dur, 230.0, 110.0, osc_tri, lambda t, u: exp_decay(t, 0.04))
    out = [0.0] * num_samples(dur)
    mix_into(out, thump, 0.95)
    mix_into(out, slap, 0.70)
    mix_into(out, grip, 0.50)
    return soft_clip(out, 1.5)


def gen_barbarian_throw_enemy(rng: random.Random) -> list[float]:
    dur = 0.26
    heave = sweep_bandpass_noise(rng, dur, 420.0, 1650.0, 1.4, lambda t, u: env_ar(t, 0.02, 0.09))
    push = synth_sweep(dur, 110.0, 290.0, osc_saw, lambda t, u: env_ar(t, 0.018, 0.09))
    push = lowpass_filter(push, 850.0)
    sub = synth_sweep(dur, 140.0, 58.0, osc_sine, lambda t, u: exp_decay(t, 0.07))
    out = [0.0] * num_samples(dur)
    mix_into(out, heave, 0.90)
    mix_into(out, push, 0.70)
    mix_into(out, sub, 0.65)
    return soft_clip(out, 1.45)


def gen_barbarian_thrown_enemy_impact(rng: random.Random) -> list[float]:
    dur = 0.34
    n = num_samples(dur)
    thud = synth_sweep(dur, 130.0, 32.0, osc_sine, lambda t, u: exp_decay(t, 0.11))
    crash = [rng.uniform(-1.0, 1.0) * exp_decay(i / SAMPLE_RATE, 0.085) for i in range(n)]
    crash = lowpass_filter(crash, 1200.0)
    crunch = synth_metallic_clang(rng, dur, 195.0, [(1.0, 0.7, 0.06), (1.52, 0.45, 0.045)], 0.4, 0.03)
    out = [0.0] * n
    mix_into(out, thud, 1.0)
    mix_into(out, crash, 0.85)
    mix_into(out, crunch, 0.55)
    return soft_clip(out, 1.9)


def gen_barbarian_berserker_roar(rng: random.Random) -> list[float]:
    dur = 0.65
    n = num_samples(dur)
    dt = 1.0 / SAMPLE_RATE
    raw = [0.0] * n
    ph1 = ph2 = 0.0
    for i in range(n):
        t = i * dt
        u = i / max(1, n - 1)
        f0 = 88.0 + 76.0 * math.sin(min(1.0, u * 1.4) * math.pi * 0.5) - 22.0 * max(0.0, u - 0.6)
        growl = 1.0 + 0.14 * math.sin(TWO_PI * 31.0 * t)
        ph1 += TWO_PI * f0 * growl * dt
        ph2 += TWO_PI * (f0 * 1.5) * dt
        env = env_trapezoid(t, dur, 0.06, 0.22)
        raw[i] = (osc_saw(ph1) * 0.7 + osc_square(ph2, 0.35) * 0.35 + rng.uniform(-0.45, 0.45)) * env
    f1 = biquad_bandpass(raw, 420.0, 1.8)
    f2 = biquad_bandpass(raw, 1080.0, 2.2)
    sub = synth_sweep(dur, 72.0, 96.0, osc_sine, lambda t, u: env_trapezoid(t, dur, 0.05, 0.22))
    out = [0.0] * n
    mix_into(out, f1, 0.90)
    mix_into(out, f2, 0.65)
    mix_into(out, sub, 0.65)
    return soft_clip(out, 2.4)


# ============================================================================
# D. HECHICERO Y HECHIZOS (11 SFX)
# ============================================================================

def gen_sorcerer_staff_light(rng: random.Random) -> list[float]:
    dur = 0.18
    zap = synth_sweep(dur, 1180.0, 420.0, osc_sine, lambda t, u: env_ar(t, 0.008, 0.065), vibrato_hz=36.0, vibrato_depth=0.06)
    spark = sweep_bandpass_noise(rng, dur, 3200.0, 1400.0, 4.0, lambda t, u: env_ar(t, 0.006, 0.05))
    out = [0.0] * num_samples(dur)
    mix_into(out, zap, 0.85)
    mix_into(out, spark, 0.55)
    return out


def gen_sorcerer_staff_heavy(rng: random.Random) -> list[float]:
    dur = 0.34
    orb = synth_sweep(dur, 620.0, 140.0, osc_saw, lambda t, u: env_ar(t, 0.015, 0.12), vibrato_hz=24.0, vibrato_depth=0.08)
    orb = lowpass_filter(orb, 1600.0)
    sub = synth_sweep(dur, 180.0, 58.0, osc_sine, lambda t, u: exp_decay(t, 0.12))
    shimmer = sweep_bandpass_noise(rng, dur, 2600.0, 720.0, 2.5, lambda t, u: env_ar(t, 0.012, 0.10))
    out = [0.0] * num_samples(dur)
    mix_into(out, orb, 0.75)
    mix_into(out, sub, 0.80)
    mix_into(out, shimmer, 0.60)
    return add_echo(soft_clip(out, 1.5), 0.08, 0.35, 0.35)


def gen_sorcerer_wand_shoot(rng: random.Random) -> list[float]:
    dur = 0.11
    chirp = synth_sweep(dur, 1950.0, 760.0, osc_tri, lambda t, u: env_ar(t, 0.004, 0.032))
    ting = synth_sweep(dur, 2900.0, 1600.0, osc_sine, lambda t, u: exp_decay(t, 0.025))
    out = [0.0] * num_samples(dur)
    mix_into(out, chirp, 0.80)
    mix_into(out, ting, 0.55)
    return out


def gen_sorcerer_wand_empowered(rng: random.Random) -> list[float]:
    dur = 0.28
    beam = synth_sweep(dur, 920.0, 2240.0, osc_sine, lambda t, u: env_ar(t, 0.01, 0.11), vibrato_hz=45.0, vibrato_depth=0.05)
    chord = synth_note_sequence([(0.0, 0.20, 783.99), (0.04, 0.22, 1174.66), (0.08, 0.20, 1567.98)], dur, osc_tri, 0.35)
    spark = sweep_bandpass_noise(rng, dur, 2400.0, 5000.0, 4.0, lambda t, u: env_ar(t, 0.01, 0.09))
    out = [0.0] * num_samples(dur)
    mix_into(out, beam, 0.70)
    mix_into(out, chord, 0.70)
    mix_into(out, spark, 0.45)
    return add_echo(out, 0.06, 0.35, 0.35)


def gen_sorcerer_book_heavy(rng: random.Random) -> list[float]:
    dur = 0.42
    n = num_samples(dur)
    boom = synth_sweep(dur, 210.0, 44.0, osc_sine, lambda t, u: exp_decay(t, 0.16))
    tome = synth_sweep(dur, 480.0, 115.0, osc_saw, lambda t, u: env_ar(t, 0.02, 0.15), vibrato_hz=18.0, vibrato_depth=0.10)
    tome = lowpass_filter(tome, 1300.0)
    mystic = synth_metallic_clang(rng, dur, 440.0, [(1.0, 0.6, 0.15), (1.5, 0.5, 0.13), (2.25, 0.4, 0.10)], 0.3, 0.04)
    out = [0.0] * n
    mix_into(out, boom, 0.95)
    mix_into(out, tome, 0.70)
    mix_into(out, mystic, 0.55)
    return add_echo(soft_clip(out, 1.6), 0.09, 0.40, 0.35)


def gen_sorcerer_pyro_flame(rng: random.Random) -> list[float]:
    dur = 0.26
    n = num_samples(dur)
    raw = [0.0] * n
    dt = 1.0 / SAMPLE_RATE
    for i in range(n):
        t = i * dt
        crackle = 1.0 if rng.random() > 0.04 else 2.2
        flicker = 0.7 + 0.3 * math.sin(TWO_PI * 22.0 * t)
        raw[i] = rng.uniform(-1.0, 1.0) * crackle * flicker * env_trapezoid(t, dur, 0.025, 0.075)
    roar = biquad_bandpass(raw, 640.0, 0.95)
    sizzle = highpass_filter(raw, 2200.0)
    out = [0.0] * n
    mix_into(out, roar, 0.95)
    mix_into(out, sizzle, 0.38)
    return soft_clip(out, 1.4)


def gen_weapon_magic_explode(rng: random.Random) -> list[float]:
    dur = 0.38
    n = num_samples(dur)
    sub = synth_sweep(dur, 175.0, 42.0, osc_sine, lambda t, u: exp_decay(t, 0.14))
    burst = sweep_bandpass_noise(rng, dur, 2600.0, 380.0, 1.2, lambda t, u: exp_decay(t, 0.12))
    ring = synth_metallic_clang(rng, dur, 660.0, [(1.0, 0.65, 0.12), (1.5, 0.5, 0.10), (2.4, 0.4, 0.08)], 0.25, 0.03)
    out = [0.0] * n
    mix_into(out, sub, 0.90)
    mix_into(out, burst, 0.85)
    mix_into(out, ring, 0.60)
    return soft_clip(add_echo(out, 0.075, 0.35, 0.30), 1.6)


def gen_spell_cast_buff(rng: random.Random) -> list[float]:
    dur = 0.35
    notes = [
        (0.00, 0.20, 440.0),
        (0.06, 0.22, 554.37),
        (0.12, 0.23, 659.25),
        (0.18, 0.17, 880.0),
    ]
    aura = synth_note_sequence(notes, dur, osc_sine, 0.35)
    pad = synth_sweep(dur, 330.0, 660.0, osc_tri, lambda t, u: env_trapezoid(t, dur, 0.04, 0.12))
    out = [0.0] * num_samples(dur)
    mix_into(out, aura, 0.85)
    mix_into(out, pad, 0.45)
    return add_echo(out, 0.075, 0.35, 0.35)


def gen_spell_freeze(rng: random.Random) -> list[float]:
    dur = 0.42
    out = [0.0] * num_samples(dur)
    glass = sweep_bandpass_noise(rng, dur, 4800.0, 1800.0, 4.5, lambda t, u: env_ar(t, 0.015, 0.16))
    mix_into(out, glass, 0.70)
    for k, freq in enumerate([1568.0, 2093.0, 2637.0, 3136.0]):
        ice = synth_metallic_clang(
            rng,
            0.22,
            freq,
            [(1.0, 0.75, 0.10), (1.62, 0.45, 0.07), (2.41, 0.30, 0.05)],
            0.15,
            0.012,
        )
        mix_into(out, ice, 0.55, k * 0.045)
    return add_echo(out, 0.08, 0.35, 0.30)


def gen_spell_meteor_fall(rng: random.Random) -> list[float]:
    dur = 0.48
    n = num_samples(dur)
    fall = sweep_bandpass_noise(rng, 0.24, 1800.0, 260.0, 1.5, lambda t, u: env_trapezoid(t, 0.24, 0.02, 0.06))
    roar = synth_sweep(dur, 340.0, 38.0, osc_saw, lambda t, u: env_ar(t, 0.03, 0.22))
    roar = lowpass_filter(roar, 650.0)
    impact = [rng.uniform(-1.0, 1.0) * exp_decay(i / SAMPLE_RATE, 0.16) for i in range(num_samples(0.32))]
    impact = lowpass_filter(impact, 700.0)
    sub = synth_sweep(0.32, 115.0, 28.0, osc_sine, lambda t, u: exp_decay(t, 0.15))
    out = [0.0] * n
    mix_into(out, fall, 0.75, 0.0)
    mix_into(out, roar, 0.65, 0.0)
    mix_into(out, impact, 0.95, 0.14)
    mix_into(out, sub, 0.95, 0.14)
    return soft_clip(out, 2.0)


def gen_spell_lightning(rng: random.Random) -> list[float]:
    dur = 0.40
    n = num_samples(dur)
    crack = [rng.uniform(-1.0, 1.0) * exp_decay(i / SAMPLE_RATE, 0.035) for i in range(n)]
    crack = highpass_filter(crack, 1400.0)
    zap = synth_sweep(0.18, 2800.0, 190.0, osc_square, lambda t, u: exp_decay(t, 0.055), vibrato_hz=65.0, vibrato_depth=0.18)
    zap = biquad_bandpass(zap, 1200.0, 1.1)
    thunder = [rng.uniform(-1.0, 1.0) * exp_decay(i / SAMPLE_RATE, 0.16) for i in range(n)]
    thunder = lowpass_filter(thunder, 320.0)
    out = [0.0] * n
    mix_into(out, crack, 0.95)
    mix_into(out, zap, 0.70)
    mix_into(out, thunder, 0.95, 0.025)
    return soft_clip(out, 2.1)


# ============================================================================
# E. ENEMIGOS GENÉRICOS Y NIVEL 1: BOSQUE (28 SFX)
# ============================================================================

def gen_enemy_parry_telegraph(rng: random.Random) -> list[float]:
    dur = 0.16
    ping = synth_sweep(dur, 1250.0, 2500.0, osc_sine, lambda t, u: env_ar(t, 0.008, 0.055))
    harm = synth_metallic_clang(rng, dur, 1480.0, [(1.0, 0.8, 0.055), (1.5, 0.55, 0.045), (2.0, 0.4, 0.035)], 0.15, 0.012)
    out = [0.0] * num_samples(dur)
    mix_into(out, ping, 0.75)
    mix_into(out, harm, 0.75)
    return out


def gen_enemy_hit(rng: random.Random) -> list[float]:
    dur = 0.12
    thump = synth_sweep(dur, 210.0, 68.0, osc_sine, lambda t, u: exp_decay(t, 0.03))
    smack = [rng.uniform(-1.0, 1.0) * exp_decay(i / SAMPLE_RATE, 0.022) for i in range(num_samples(dur))]
    smack = biquad_bandpass(smack, 980.0, 1.2)
    out = [0.0] * num_samples(dur)
    mix_into(out, thump, 0.90)
    mix_into(out, smack, 0.70)
    return soft_clip(out, 1.5)


def gen_enemy_stun(rng: random.Random) -> list[float]:
    dur = 0.30
    wobble = synth_sweep(dur, 480.0, 320.0, osc_tri, lambda t, u: env_trapezoid(t, dur, 0.015, 0.10), vibrato_hz=15.0, vibrato_depth=0.22)
    stars = synth_sweep(dur, 960.0, 640.0, osc_sine, lambda t, u: env_trapezoid(t, dur, 0.02, 0.12), vibrato_hz=15.0, vibrato_depth=0.22)
    out = [0.0] * num_samples(dur)
    mix_into(out, wobble, 0.75)
    mix_into(out, stars, 0.45)
    return out


def gen_enemy_champion_command(rng: random.Random) -> list[float]:
    dur = 0.45
    # Cuerno de guerra grave de Campeón (quinta medieval ascendente)
    horn = synth_sweep(dur, 138.0, 196.0, osc_saw, lambda t, u: env_trapezoid(t, dur, 0.045, 0.12), exp_curve=False, vibrato_hz=7.0, vibrato_depth=0.025)
    horn2 = synth_sweep(dur, 207.0, 294.0, osc_saw, lambda t, u: env_trapezoid(t, dur, 0.055, 0.12), exp_curve=False)
    out = [0.0] * num_samples(dur)
    mix_into(out, lowpass_filter(horn, 820.0), 0.90)
    mix_into(out, lowpass_filter(horn2, 1200.0), 0.50)
    return soft_clip(add_echo(out, 0.095, 0.35, 0.32), 1.5)


def gen_enemy_fear_panic(rng: random.Random) -> list[float]:
    dur = 0.32
    whine = synth_sweep(dur, 720.0, 260.0, osc_saw, lambda t, u: env_trapezoid(t, dur, 0.02, 0.10), vibrato_hz=24.0, vibrato_depth=0.11)
    whine = biquad_bandpass(whine, 820.0, 2.0)
    breath = sweep_bandpass_noise(rng, dur, 1400.0, 520.0, 2.2, lambda t, u: env_ar(t, 0.02, 0.12))
    out = [0.0] * num_samples(dur)
    mix_into(out, whine, 0.85)
    mix_into(out, breath, 0.40)
    return out


def gen_forest_gnome_leap(rng: random.Random) -> list[float]:
    dur = 0.18
    squeak = synth_sweep(dur, 580.0, 1480.0, osc_tri, lambda t, u: env_ar(t, 0.012, 0.065), vibrato_hz=32.0, vibrato_depth=0.08)
    hop = synth_sweep(dur, 320.0, 740.0, osc_sine, lambda t, u: env_ar(t, 0.01, 0.055))
    out = [0.0] * num_samples(dur)
    mix_into(out, squeak, 0.75)
    mix_into(out, hop, 0.55)
    return out


def gen_forest_gnome_attack(rng: random.Random) -> list[float]:
    dur = 0.12
    swipe = sweep_bandpass_noise(rng, dur, 2800.0, 1100.0, 2.2, lambda t, u: env_ar(t, 0.006, 0.032))
    yip = synth_sweep(dur, 920.0, 1320.0, osc_saw, lambda t, u: env_ar(t, 0.006, 0.035))
    yip = biquad_bandpass(yip, 1450.0, 2.0)
    out = [0.0] * num_samples(dur)
    mix_into(out, swipe, 0.75)
    mix_into(out, yip, 0.70)
    return out


def gen_forest_gnome_death(rng: random.Random) -> list[float]:
    dur = 0.26
    squeal = synth_sweep(dur, 1420.0, 340.0, osc_saw, lambda t, u: env_ar(t, 0.012, 0.10), vibrato_hz=28.0, vibrato_depth=0.10)
    squeal = biquad_bandpass(squeal, 1200.0, 1.8)
    pop = synth_sweep(0.08, 420.0, 160.0, osc_sine, lambda t, u: exp_decay(t, 0.025))
    out = [0.0] * num_samples(dur)
    mix_into(out, squeal, 0.90)
    mix_into(out, pop, 0.45, 0.14)
    return out


def gen_forest_goblin_group_cry(rng: random.Random) -> list[float]:
    dur = 0.28
    n = num_samples(dur)
    dt = 1.0 / SAMPLE_RATE
    raw = [0.0] * n
    ph = 0.0
    for i in range(n):
        t = i * dt
        u = i / max(1, n - 1)
        freq = 360.0 + 280.0 * math.sin(u * math.pi) + 45.0 * math.sin(TWO_PI * 38.0 * t)
        ph += TWO_PI * freq * dt
        raw[i] = (osc_saw(ph) * 0.7 + rng.uniform(-0.4, 0.4)) * env_trapezoid(t, dur, 0.02, 0.08)
    rasp = biquad_bandpass(raw, 1180.0, 2.2)
    rasp2 = biquad_bandpass(raw, 560.0, 1.8)
    out = [0.0] * n
    mix_into(out, rasp, 0.85)
    mix_into(out, rasp2, 0.65)
    return soft_clip(out, 1.6)


def gen_forest_goblin_attack(rng: random.Random) -> list[float]:
    dur = 0.15
    slash = sweep_bandpass_noise(rng, dur, 2600.0, 780.0, 2.1, lambda t, u: env_ar(t, 0.008, 0.042))
    snarl = synth_sweep(dur, 480.0, 270.0, osc_saw, lambda t, u: env_ar(t, 0.008, 0.045))
    snarl = biquad_bandpass(snarl, 950.0, 2.0)
    out = [0.0] * num_samples(dur)
    mix_into(out, slash, 0.85)
    mix_into(out, snarl, 0.55)
    return out


def gen_forest_goblin_javelin_throw(rng: random.Random) -> list[float]:
    dur = 0.18
    whistle = sweep_bandpass_noise(rng, dur, 2900.0, 920.0, 3.6, lambda t, u: env_ar(t, 0.01, 0.055))
    shaft = synth_sweep(dur, 760.0, 290.0, osc_tri, lambda t, u: env_ar(t, 0.008, 0.05))
    out = [0.0] * num_samples(dur)
    mix_into(out, whistle, 0.95)
    mix_into(out, shaft, 0.45)
    return out


def gen_forest_goblin_build_hut(rng: random.Random) -> list[float]:
    dur = 0.42
    out = [0.0] * num_samples(dur)
    for k, off in enumerate([0.00, 0.13, 0.26]):
        hit = synth_sweep(0.11, 280.0 + k * 25.0, 110.0, osc_tri, lambda t, u: exp_decay(t, 0.026))
        wood = synth_metallic_clang(rng, 0.11, 240.0 + k * 20.0, [(1.0, 0.8, 0.028), (1.62, 0.45, 0.02)], 0.5, 0.014)
        mix_into(out, lowpass_filter(hit, 1400.0), 0.85, off)
        mix_into(out, lowpass_filter(wood, 1700.0), 0.70, off)
    return out


def gen_forest_goblin_death(rng: random.Random) -> list[float]:
    dur = 0.30
    groan = synth_sweep(dur, 420.0, 125.0, osc_saw, lambda t, u: env_ar(t, 0.015, 0.12), vibrato_hz=26.0, vibrato_depth=0.11)
    groan = biquad_bandpass(groan, 620.0, 1.7)
    rasp = [rng.uniform(-1.0, 1.0) * env_ar(i / SAMPLE_RATE, 0.01, 0.10) for i in range(num_samples(dur))]
    rasp = biquad_bandpass(rasp, 1100.0, 2.0)
    out = [0.0] * num_samples(dur)
    mix_into(out, groan, 0.90)
    mix_into(out, rasp, 0.40)
    return soft_clip(out, 1.5)


def gen_forest_goblin_hut_spawn(rng: random.Random) -> list[float]:
    dur = 0.28
    door = synth_sweep(0.11, 190.0, 88.0, osc_tri, lambda t, u: exp_decay(t, 0.032))
    horn = synth_note_sequence([(0.06, 0.09, 440.0), (0.14, 0.14, 587.33)], dur, osc_saw, 0.25)
    horn = biquad_bandpass(horn, 920.0, 1.6)
    out = [0.0] * num_samples(dur)
    mix_into(out, door, 0.80, 0.0)
    mix_into(out, horn, 0.85, 0.0)
    return out


def gen_forest_goblin_hut_hit(rng: random.Random) -> list[float]:
    dur = 0.14
    hollow = synth_sweep(dur, 240.0, 105.0, osc_tri, lambda t, u: exp_decay(t, 0.034))
    plank = synth_metallic_clang(rng, dur, 195.0, [(1.0, 0.9, 0.035), (1.58, 0.55, 0.025), (2.3, 0.3, 0.016)], 0.5, 0.015)
    out = [0.0] * num_samples(dur)
    mix_into(out, hollow, 0.85)
    mix_into(out, plank, 0.75)
    return lowpass_filter(out, 1450.0)


def gen_forest_goblin_hut_destroy(rng: random.Random) -> list[float]:
    dur = 0.50
    n = num_samples(dur)
    out = [0.0] * n
    thump = synth_sweep(0.28, 120.0, 35.0, osc_sine, lambda t, u: exp_decay(t, 0.11))
    mix_into(out, thump, 0.85)
    for k in range(7):
        off = k * 0.052
        snap = [rng.uniform(-1.0, 1.0) * exp_decay(i / SAMPLE_RATE, 0.028) for i in range(num_samples(0.10))]
        snap = biquad_bandpass(snap, 780.0 + (k % 3) * 360.0, 1.4)
        mix_into(out, snap, 0.72 * (1.0 - 0.08 * k), off)
    debris = [rng.uniform(-1.0, 1.0) * env_ar(i / SAMPLE_RATE, 0.03, 0.20) for i in range(n)]
    mix_into(out, lowpass_filter(debris, 900.0), 0.65)
    return soft_clip(out, 1.65)


def gen_forest_treant_windup(rng: random.Random) -> list[float]:
    dur = 0.36
    n = num_samples(dur)
    dt = 1.0 / SAMPLE_RATE
    raw = [0.0] * n
    ph = 0.0
    for i in range(n):
        t = i * dt
        u = i / max(1, n - 1)
        freq = 72.0 + 48.0 * u + 16.0 * math.sin(TWO_PI * 19.0 * t)
        ph += TWO_PI * freq * dt
        pulse = 0.5 + 0.5 * math.sin(TWO_PI * (14.0 + 18.0 * u) * t)
        raw[i] = (osc_saw(ph) * 0.65 + rng.uniform(-0.35, 0.35)) * pulse * env_trapezoid(t, dur, 0.05, 0.08)
    creak = biquad_bandpass(raw, 340.0, 1.8)
    groan = synth_sweep(dur, 82.0, 118.0, osc_tri, lambda t, u: env_trapezoid(t, dur, 0.05, 0.08))
    out = [0.0] * n
    mix_into(out, creak, 0.90)
    mix_into(out, groan, 0.60)
    return lowpass_filter(out, 1150.0)


def gen_forest_treant_slam(rng: random.Random) -> list[float]:
    dur = 0.42
    n = num_samples(dur)
    sub = synth_sweep(dur, 115.0, 28.0, osc_sine, lambda t, u: exp_decay(t, 0.14))
    trunk = synth_sweep(dur, 195.0, 62.0, osc_tri, lambda t, u: exp_decay(t, 0.08))
    dirt = [rng.uniform(-1.0, 1.0) * exp_decay(i / SAMPLE_RATE, 0.11) for i in range(n)]
    dirt = lowpass_filter(dirt, 750.0)
    out = [0.0] * n
    mix_into(out, sub, 1.0)
    mix_into(out, trunk, 0.70)
    mix_into(out, dirt, 0.85)
    return soft_clip(out, 1.9)


def gen_forest_treant_death(rng: random.Random) -> list[float]:
    dur = 0.65
    n = num_samples(dur)
    out = [0.0] * n
    split = synth_sweep(0.28, 160.0, 68.0, osc_saw, lambda t, u: env_trapezoid(t, 0.28, 0.02, 0.08), vibrato_hz=22.0, vibrato_depth=0.14)
    mix_into(out, biquad_bandpass(split, 380.0, 1.5), 0.75, 0.0)
    for k in range(4):
        snap = [rng.uniform(-1.0, 1.0) * exp_decay(i / SAMPLE_RATE, 0.025) for i in range(num_samples(0.09))]
        mix_into(out, biquad_bandpass(snap, 900.0 + k * 240.0, 1.8), 0.65, 0.05 + k * 0.06)
    fall_thud = synth_sweep(0.32, 105.0, 26.0, osc_sine, lambda t, u: exp_decay(t, 0.14))
    crash = [rng.uniform(-1.0, 1.0) * exp_decay(i / SAMPLE_RATE, 0.14) for i in range(num_samples(0.35))]
    mix_into(out, fall_thud, 1.0, 0.28)
    mix_into(out, lowpass_filter(crash, 680.0), 0.85, 0.28)
    return soft_clip(out, 1.8)


def gen_forest_warlock_cast(rng: random.Random) -> list[float]:
    dur = 0.28
    dark = synth_sweep(dur, 460.0, 165.0, osc_saw, lambda t, u: env_ar(t, 0.015, 0.10), vibrato_hz=20.0, vibrato_depth=0.09)
    dark = biquad_bandpass(dark, 540.0, 1.5)
    eerie = synth_sweep(dur, 690.0, 310.0, osc_sine, lambda t, u: env_ar(t, 0.02, 0.09), vibrato_hz=30.0, vibrato_depth=0.08)
    wisp = sweep_bandpass_noise(rng, dur, 1600.0, 460.0, 2.8, lambda t, u: env_ar(t, 0.015, 0.09))
    out = [0.0] * num_samples(dur)
    mix_into(out, dark, 0.85)
    mix_into(out, eerie, 0.55)
    mix_into(out, wisp, 0.55)
    return out


def gen_forest_warlock_buff_pulse(rng: random.Random) -> list[float]:
    dur = 0.45
    # Tritono oscuro resonante (C3 - F#3 - C4)
    chant = synth_note_sequence([(0.0, 0.42, 196.0), (0.04, 0.38, 277.18), (0.08, 0.35, 392.0)], dur, osc_saw, 0.20)
    chant = lowpass_filter(chant, 950.0)
    pulse = synth_sweep(dur, 220.0, 440.0, osc_sine, lambda t, u: env_trapezoid(t, dur, 0.06, 0.14), vibrato_hz=12.0, vibrato_depth=0.06)
    out = [0.0] * num_samples(dur)
    mix_into(out, chant, 0.80)
    mix_into(out, pulse, 0.55)
    return add_echo(out, 0.09, 0.40, 0.35)


def gen_forest_warlock_death(rng: random.Random) -> list[float]:
    dur = 0.48
    wail = synth_sweep(dur, 620.0, 110.0, osc_saw, lambda t, u: env_ar(t, 0.02, 0.22), vibrato_hz=18.0, vibrato_depth=0.12)
    wail = biquad_bandpass(wail, 680.0, 2.0)
    dissolve = sweep_bandpass_noise(rng, dur, 2400.0, 320.0, 2.5, lambda t, u: env_ar(t, 0.03, 0.20))
    out = [0.0] * num_samples(dur)
    mix_into(out, wail, 0.80)
    mix_into(out, dissolve, 0.75)
    return add_echo(out, 0.085, 0.38, 0.38)


def gen_boss_dragon_roar(rng: random.Random) -> list[float]:
    dur = 0.95
    n = num_samples(dur)
    dt = 1.0 / SAMPLE_RATE
    raw = [0.0] * n
    ph1 = ph2 = ph3 = 0.0
    for i in range(n):
        t = i * dt
        u = i / max(1, n - 1)
        f0 = 64.0 + 42.0 * math.sin(min(1.0, u * 1.25) * math.pi) - 18.0 * u
        fm = 1.0 + 0.16 * math.sin(TWO_PI * 27.0 * t)
        ph1 += TWO_PI * max(25.0, f0 * fm) * dt
        ph2 += TWO_PI * max(40.0, f0 * 1.498) * dt
        ph3 += TWO_PI * max(60.0, f0 * 2.01) * dt
        env = env_trapezoid(t, dur, 0.09, 0.30)
        raw[i] = (osc_saw(ph1) * 0.6 + osc_saw(ph2) * 0.4 + osc_square(ph3, 0.3) * 0.25 + rng.uniform(-0.55, 0.55)) * env
    f_low = biquad_bandpass(raw, 240.0, 1.6)
    f_mid = biquad_bandpass(raw, 680.0, 2.0)
    f_hi = biquad_bandpass(raw, 1420.0, 2.4)
    sub = synth_sweep(dur, 58.0, 34.0, osc_sine, lambda t, u: env_trapezoid(t, dur, 0.06, 0.32))
    out = [0.0] * n
    mix_into(out, sub, 0.90)
    mix_into(out, f_low, 0.95)
    mix_into(out, f_mid, 0.70)
    mix_into(out, f_hi, 0.40)
    return soft_clip(add_echo(out, 0.11, 0.42, 0.35), 2.5)


def gen_boss_dragon_wing_flap(rng: random.Random) -> list[float]:
    dur = 0.38
    whoosh = sweep_bandpass_noise(rng, dur, 420.0, 120.0, 1.1, lambda t, u: env_trapezoid(t, dur, 0.05, 0.16))
    sub = synth_sweep(dur, 88.0, 34.0, osc_sine, lambda t, u: env_ar(t, 0.04, 0.14))
    leather = sweep_bandpass_noise(rng, dur, 860.0, 280.0, 1.8, lambda t, u: env_ar(t, 0.03, 0.10))
    out = [0.0] * num_samples(dur)
    mix_into(out, whoosh, 1.0)
    mix_into(out, sub, 0.85)
    mix_into(out, leather, 0.45)
    return lowpass_filter(out, 950.0)


def gen_boss_dragon_fire_breath(rng: random.Random) -> list[float]:
    dur = 0.45
    n = num_samples(dur)
    dt = 1.0 / SAMPLE_RATE
    raw = [0.0] * n
    for i in range(n):
        t = i * dt
        turb = 0.68 + 0.32 * math.sin(TWO_PI * 17.0 * t)
        crackle = 1.0 if rng.random() > 0.03 else 1.9
        raw[i] = rng.uniform(-1.0, 1.0) * turb * crackle * env_trapezoid(t, dur, 0.045, 0.14)
    flame_low = biquad_bandpass(raw, 340.0, 0.85)
    flame_mid = biquad_bandpass(raw, 1020.0, 1.1)
    flame_hi = highpass_filter(raw, 2500.0)
    out = [0.0] * n
    mix_into(out, flame_low, 0.95)
    mix_into(out, flame_mid, 0.70)
    mix_into(out, flame_hi, 0.30)
    return soft_clip(out, 1.7)


def gen_boss_dragon_land(rng: random.Random) -> list[float]:
    dur = 0.55
    n = num_samples(dur)
    quake = synth_sweep(dur, 105.0, 24.0, osc_sine, lambda t, u: exp_decay(t, 0.21))
    rumble = [rng.uniform(-1.0, 1.0) * exp_decay(i / SAMPLE_RATE, 0.19) for i in range(n)]
    rumble_low = lowpass_filter(rumble, 280.0)
    rock = biquad_bandpass(rumble, 760.0, 1.2)
    out = [0.0] * n
    mix_into(out, quake, 1.0)
    mix_into(out, rumble_low, 0.95)
    mix_into(out, rock, 0.55)
    return soft_clip(out, 2.2)


def gen_boss_dragon_tail_sweep(rng: random.Random) -> list[float]:
    dur = 0.38
    sweep = sweep_bandpass_noise(rng, dur, 1100.0, 160.0, 1.2, lambda t, u: env_ar(t, 0.025, 0.13))
    weight = synth_sweep(dur, 150.0, 38.0, osc_saw, lambda t, u: env_ar(t, 0.02, 0.12))
    weight = lowpass_filter(weight, 460.0)
    claw = sweep_bandpass_noise(rng, dur, 2200.0, 620.0, 2.6, lambda t, u: env_ar(t, 0.02, 0.08))
    out = [0.0] * num_samples(dur)
    mix_into(out, sweep, 0.95)
    mix_into(out, weight, 0.85)
    mix_into(out, claw, 0.45)
    return soft_clip(out, 1.7)


def gen_boss_dragon_death(rng: random.Random) -> list[float]:
    dur = 1.10
    n = num_samples(dur)
    dt = 1.0 / SAMPLE_RATE
    raw = [0.0] * n
    ph1 = ph2 = 0.0
    for i in range(n):
        t = i * dt
        u = i / max(1, n - 1)
        f0 = 96.0 * (0.34 ** u)
        trem = 1.0 + 0.15 * math.sin(TWO_PI * (22.0 - 10.0 * u) * t)
        ph1 += TWO_PI * max(22.0, f0 * trem) * dt
        ph2 += TWO_PI * max(33.0, f0 * 1.48) * dt
        env = env_trapezoid(t, dur, 0.05, 0.38)
        raw[i] = (osc_saw(ph1) * 0.65 + osc_saw(ph2) * 0.35 + rng.uniform(-0.5, 0.5)) * env
    agony_low = biquad_bandpass(raw, 220.0, 1.4)
    agony_mid = biquad_bandpass(raw, 620.0, 1.8)
    collapse = synth_sweep(0.45, 92.0, 22.0, osc_sine, lambda t, u: exp_decay(t, 0.20))
    crash = [rng.uniform(-1.0, 1.0) * exp_decay(i / SAMPLE_RATE, 0.18) for i in range(num_samples(0.45))]
    out = [0.0] * n
    mix_into(out, agony_low, 0.90)
    mix_into(out, agony_mid, 0.65)
    mix_into(out, collapse, 1.0, 0.58)
    mix_into(out, lowpass_filter(crash, 450.0), 0.85, 0.58)
    return soft_clip(add_echo(out, 0.13, 0.42, 0.36), 2.3)


CATALOGO_LOTE_1 = [
    # A. Jugador base, movimiento y defensa (18)
    ("player_footstep.wav", gen_player_footstep),
    ("player_jump.wav", gen_player_jump),
    ("player_air_jump.wav", gen_player_air_jump),
    ("player_dash.wav", gen_player_dash),
    ("player_slide.wav", gen_player_slide),
    ("player_slide_jump.wav", gen_player_slide_jump),
    ("player_swap_weapon.wav", gen_player_swap_weapon),
    ("player_melee_charge.wav", gen_player_melee_charge),
    ("player_melee_charged_slash.wav", gen_player_melee_charged_slash),
    ("player_parry_attempt.wav", gen_player_parry_attempt),
    ("player_parry_success.wav", gen_player_parry_success),
    ("player_parry_fail.wav", gen_player_parry_fail),
    ("player_block_hit.wav", gen_player_block_hit),
    ("player_shield_break.wav", gen_player_shield_break),
    ("player_hurt.wav", gen_player_hurt),
    ("player_death.wav", gen_player_death),
    ("player_revive.wav", gen_player_revive),
    ("player_level_up.wav", gen_player_level_up),
    # B. Caballero (10)
    ("knight_sword_swing.wav", gen_knight_sword_swing),
    ("knight_rapier_thrust.wav", gen_knight_rapier_thrust),
    ("knight_claymore_swing.wav", gen_knight_claymore_swing),
    ("knight_wood_shield_block.wav", gen_knight_wood_shield_block),
    ("knight_magic_shield_buff.wav", gen_knight_magic_shield_buff),
    ("knight_bow_draw.wav", gen_knight_bow_draw),
    ("knight_bow_release.wav", gen_knight_bow_release),
    ("knight_crossbow_shoot.wav", gen_knight_crossbow_shoot),
    ("knight_bomb_throw.wav", gen_knight_bomb_throw),
    ("weapon_bomb_explode.wav", gen_weapon_bomb_explode),
    # C. Bárbaro (10)
    ("barbarian_axe_swing.wav", gen_barbarian_axe_swing),
    ("barbarian_hammer_slam.wav", gen_barbarian_hammer_slam),
    ("barbarian_dual_axe_swing.wav", gen_barbarian_dual_axe_swing),
    ("barbarian_tomahawk_throw.wav", gen_barbarian_tomahawk_throw),
    ("barbarian_chain_throw.wav", gen_barbarian_chain_throw),
    ("barbarian_chain_pull.wav", gen_barbarian_chain_pull),
    ("barbarian_grab.wav", gen_barbarian_grab),
    ("barbarian_throw_enemy.wav", gen_barbarian_throw_enemy),
    ("barbarian_thrown_enemy_impact.wav", gen_barbarian_thrown_enemy_impact),
    ("barbarian_berserker_roar.wav", gen_barbarian_berserker_roar),
    # D. Hechicero y hechizos (11)
    ("sorcerer_staff_light.wav", gen_sorcerer_staff_light),
    ("sorcerer_staff_heavy.wav", gen_sorcerer_staff_heavy),
    ("sorcerer_wand_shoot.wav", gen_sorcerer_wand_shoot),
    ("sorcerer_wand_empowered.wav", gen_sorcerer_wand_empowered),
    ("sorcerer_book_heavy.wav", gen_sorcerer_book_heavy),
    ("sorcerer_pyro_flame.wav", gen_sorcerer_pyro_flame),
    ("weapon_magic_explode.wav", gen_weapon_magic_explode),
    ("spell_cast_buff.wav", gen_spell_cast_buff),
    ("spell_freeze.wav", gen_spell_freeze),
    ("spell_meteor_fall.wav", gen_spell_meteor_fall),
    ("spell_lightning.wav", gen_spell_lightning),
    # E. Enemigos genéricos y Nivel 1: Bosque (28)
    ("enemy_parry_telegraph.wav", gen_enemy_parry_telegraph),
    ("enemy_hit.wav", gen_enemy_hit),
    ("enemy_stun.wav", gen_enemy_stun),
    ("enemy_champion_command.wav", gen_enemy_champion_command),
    ("enemy_fear_panic.wav", gen_enemy_fear_panic),
    ("forest_gnome_leap.wav", gen_forest_gnome_leap),
    ("forest_gnome_attack.wav", gen_forest_gnome_attack),
    ("forest_gnome_death.wav", gen_forest_gnome_death),
    ("forest_goblin_group_cry.wav", gen_forest_goblin_group_cry),
    ("forest_goblin_attack.wav", gen_forest_goblin_attack),
    ("forest_goblin_javelin_throw.wav", gen_forest_goblin_javelin_throw),
    ("forest_goblin_build_hut.wav", gen_forest_goblin_build_hut),
    ("forest_goblin_death.wav", gen_forest_goblin_death),
    ("forest_goblin_hut_spawn.wav", gen_forest_goblin_hut_spawn),
    ("forest_goblin_hut_hit.wav", gen_forest_goblin_hut_hit),
    ("forest_goblin_hut_destroy.wav", gen_forest_goblin_hut_destroy),
    ("forest_treant_windup.wav", gen_forest_treant_windup),
    ("forest_treant_slam.wav", gen_forest_treant_slam),
    ("forest_treant_death.wav", gen_forest_treant_death),
    ("forest_warlock_cast.wav", gen_forest_warlock_cast),
    ("forest_warlock_buff_pulse.wav", gen_forest_warlock_buff_pulse),
    ("forest_warlock_death.wav", gen_forest_warlock_death),
    ("boss_dragon_roar.wav", gen_boss_dragon_roar),
    ("boss_dragon_wing_flap.wav", gen_boss_dragon_wing_flap),
    ("boss_dragon_fire_breath.wav", gen_boss_dragon_fire_breath),
    ("boss_dragon_land.wav", gen_boss_dragon_land),
    ("boss_dragon_tail_sweep.wav", gen_boss_dragon_tail_sweep),
    ("boss_dragon_death.wav", gen_boss_dragon_death),
]


def main() -> None:
    root_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    out_dir = os.path.join(root_dir, "assets", "audio", "sfx")
    os.makedirs(out_dir, exist_ok=True)

    for filename, generator in CATALOGO_LOTE_1:
        rng = make_rng(filename)
        samples = generator(rng)
        out_path = os.path.join(out_dir, filename)
        write_wav(out_path, samples)

    print(f"[MIDival SFX Lote 1] Generados {len(CATALOGO_LOTE_1)} archivos WAV en: {out_dir}")


if __name__ == "__main__":
    main()
