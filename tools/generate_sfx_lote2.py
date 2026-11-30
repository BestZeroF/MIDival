#!/usr/bin/env python3
"""
Generador determinista del Lote 2 de efectos de sonido (SFX) retro-medievales para MIDival.
Sintetiza 61 archivos .wav (16-bit PCM mono, 22050 Hz, pico normalizado a 0.85, fade-in/out 5 ms)
para Nivel 2 (Montañas) y Nivel 3 (Volcán) dentro de res://assets/audio/sfx/,
usando únicamente la librería estándar de Python. No modifica los 77 .wav del Lote 1.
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
# UTILIDADES DSP DETERMINISTAS (SOLO LIBRERÍA ESTÁNDAR)
# ============================================================================

def make_rng(name: str) -> random.Random:
    seed = 0x9E3779B9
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
    a0 = 1.0 + alpha
    b0 = alpha / a0
    b2 = -alpha / a0
    a1 = (-2.0 * math.cos(w0)) / a0
    a2 = (1.0 - alpha) / a0

    out = [0.0] * len(samples)
    x1 = x2 = y1 = y2 = 0.0
    for i, x0 in enumerate(samples):
        y0 = b0 * x0 + b2 * x2 - a1 * y1 - a2 * y2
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


def synth_modal(
    rng: random.Random,
    dur: float,
    base_hz: float,
    ratios: list[tuple[float, float, float]],
    noise_gain: float = 0.2,
    noise_decay: float = 0.03,
) -> list[float]:
    """Síntesis modal inarmónica para cristal de hielo, acero, roca y hueso."""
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


def synth_bubbles(rng: random.Random, dur: float, count: int, f_lo: float, f_hi: float) -> list[float]:
    """Genera estallidos de burbujas presurizadas para magma, géiseres y lava."""
    out = [0.0] * num_samples(dur)
    for _ in range(count):
        b_dur = rng.uniform(0.025, 0.065)
        offset = rng.uniform(0.0, max(0.01, dur - b_dur))
        f0 = rng.uniform(f_lo, f_hi)
        f1 = f0 * rng.uniform(1.5, 2.6)
        pop = synth_sweep(b_dur, f0, f1, osc_sine, lambda t, u, bd=b_dur: env_ar(t, 0.004, bd * 0.35))
        mix_into(out, pop, rng.uniform(0.35, 0.85), offset)
    return out


def synth_bone_clacks(rng: random.Random, dur: float, count: int, base_hz: float = 780.0) -> list[float]:
    """Genera impactos secos resonantes de huesos chocando entre sí."""
    out = [0.0] * num_samples(dur)
    for k in range(count):
        c_dur = rng.uniform(0.045, 0.09)
        offset = (dur * 0.72) * (k / max(1, count)) + rng.uniform(0.0, 0.02)
        f = base_hz * rng.uniform(0.75, 1.45)
        clack = synth_modal(
            rng,
            c_dur,
            f,
            [(1.0, 0.9, 0.014), (1.72, 0.7, 0.011), (2.85, 0.55, 0.008), (4.1, 0.35, 0.005)],
            noise_gain=0.45,
            noise_decay=0.008,
        )
        clack = biquad_bandpass(clack, f * 1.4, 2.2)
        mix_into(out, clack, rng.uniform(0.5, 1.0), offset)
    return out


def finalize_samples(samples: list[float]) -> bytes:
    """Remueve DC, aplica fade-in/out de 5 ms, normaliza pico a 0.85 y empaca PCM 16-bit."""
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
# A. NIVEL 2 — ENEMIGOS DE MONTAÑAS (17 SFX)
# ============================================================================

def gen_mountain_golemite_attack(rng: random.Random) -> list[float]:
    dur = 0.14
    out = [0.0] * num_samples(dur)
    ice = synth_modal(
        rng, dur, 1450.0,
        [(1.0, 0.8, 0.045), (1.68, 0.65, 0.032), (2.71, 0.5, 0.022), (3.94, 0.3, 0.015)],
        noise_gain=0.35, noise_decay=0.018,
    )
    thump = synth_sweep(0.08, 280.0, 95.0, osc_tri, lambda t, u: exp_decay(t, 0.025))
    mix_into(out, ice, 0.9)
    mix_into(out, thump, 0.65)
    return out


def gen_mountain_golemite_death(rng: random.Random) -> list[float]:
    dur = 0.30
    out = [0.0] * num_samples(dur)
    for k in range(7):
        off = k * 0.024 + rng.uniform(0.0, 0.012)
        f = rng.uniform(1350.0, 3400.0)
        shard = synth_modal(
            rng, 0.12, f,
            [(1.0, 0.9, 0.035), (1.53, 0.6, 0.025), (2.41, 0.45, 0.018)],
            noise_gain=0.25, noise_decay=0.012,
        )
        mix_into(out, shard, rng.uniform(0.45, 0.9), off)
    crunch = sweep_bandpass_noise(rng, dur, 3800.0, 900.0, 1.8, lambda t, u: env_ar(t, 0.005, 0.09))
    mix_into(out, crunch, 0.55)
    return out


def gen_mountain_dwarf_axe_attack(rng: random.Random) -> list[float]:
    dur = 0.18
    out = [0.0] * num_samples(dur)
    whoosh = sweep_bandpass_noise(rng, dur, 750.0, 180.0, 2.2, lambda t, u: env_ar(t, 0.018, 0.055))
    blade = synth_modal(
        rng, 0.14, 520.0,
        [(1.0, 0.6, 0.035), (2.18, 0.5, 0.025), (3.44, 0.35, 0.016)],
        noise_gain=0.3, noise_decay=0.02,
    )
    grunt = synth_sweep(0.11, 165.0, 105.0, osc_saw, lambda t, u: env_ar(t, 0.01, 0.04))
    mix_into(out, whoosh, 0.85)
    mix_into(out, blade, 0.55, 0.02)
    mix_into(out, lowpass_filter(grunt, 420.0), 0.55)
    return soft_clip(out, 1.4)


def gen_mountain_dwarf_crossbow_shoot(rng: random.Random) -> list[float]:
    dur = 0.16
    out = [0.0] * num_samples(dur)
    latch = synth_modal(
        rng, 0.07, 920.0,
        [(1.0, 0.9, 0.012), (2.08, 0.7, 0.009), (3.6, 0.5, 0.007)],
        noise_gain=0.6, noise_decay=0.009,
    )
    twang = synth_sweep(0.11, 210.0, 130.0, osc_tri, lambda t, u: exp_decay(t, 0.035))
    bolt = sweep_bandpass_noise(rng, 0.13, 3600.0, 1200.0, 3.8, lambda t, u: env_ar(t, 0.005, 0.04))
    mix_into(out, latch, 0.95)
    mix_into(out, twang, 0.7, 0.006)
    mix_into(out, bolt, 0.8, 0.015)
    return soft_clip(out, 1.5)


def gen_mountain_dwarf_build_mine(rng: random.Random) -> list[float]:
    dur = 0.42
    out = [0.0] * num_samples(dur)
    for k, off in enumerate([0.0, 0.13, 0.26]):
        f = 780.0 + k * 90.0
        clink = synth_modal(
            rng, 0.14, f,
            [(1.0, 0.85, 0.045), (2.34, 0.7, 0.03), (3.85, 0.45, 0.018)],
            noise_gain=0.35, noise_decay=0.012,
        )
        wood = synth_sweep(0.08, 220.0, 90.0, osc_tri, lambda t, u: exp_decay(t, 0.022))
        mix_into(out, clink, 0.85, off)
        mix_into(out, wood, 0.75, off + 0.004)
    return soft_clip(out, 1.3)


def gen_mountain_dwarf_death(rng: random.Random) -> list[float]:
    dur = 0.30
    out = [0.0] * num_samples(dur)
    groan = synth_sweep(dur, 175.0, 72.0, osc_saw, lambda t, u: env_ar(t, 0.015, 0.11), vibrato_hz=18.0, vibrato_depth=0.05)
    groan = biquad_bandpass(groan, 290.0, 1.5)
    thud = synth_sweep(0.14, 110.0, 42.0, osc_sine, lambda t, u: exp_decay(t, 0.05))
    armor = synth_modal(rng, 0.16, 460.0, [(1.0, 0.6, 0.03), (1.85, 0.5, 0.022)], noise_gain=0.35, noise_decay=0.02)
    mix_into(out, groan, 1.0)
    mix_into(out, thud, 0.75, 0.12)
    mix_into(out, armor, 0.45, 0.13)
    return soft_clip(out, 1.5)


def gen_mountain_mine_spawn(rng: random.Random) -> list[float]:
    dur = 0.30
    out = [0.0] * num_samples(dur)
    bell = synth_modal(
        rng, 0.28, 660.0,
        [(1.0, 0.9, 0.11), (2.01, 0.6, 0.08), (2.98, 0.45, 0.055), (4.12, 0.25, 0.03)],
        noise_gain=0.15, noise_decay=0.01,
    )
    stomp = synth_sweep(0.11, 130.0, 48.0, osc_sine, lambda t, u: exp_decay(t, 0.035))
    gravel = sweep_bandpass_noise(rng, 0.14, 1400.0, 420.0, 1.6, lambda t, u: env_ar(t, 0.01, 0.05))
    mix_into(out, bell, 0.85)
    mix_into(out, stomp, 0.85, 0.11)
    mix_into(out, gravel, 0.45, 0.10)
    return out


def gen_mountain_mine_hit(rng: random.Random) -> list[float]:
    dur = 0.15
    out = [0.0] * num_samples(dur)
    metal = synth_modal(
        rng, dur, 610.0,
        [(1.0, 0.75, 0.035), (2.11, 0.65, 0.024), (3.47, 0.4, 0.015)],
        noise_gain=0.45, noise_decay=0.018,
    )
    stone = synth_sweep(0.09, 190.0, 70.0, osc_tri, lambda t, u: exp_decay(t, 0.028))
    mix_into(out, metal, 0.85)
    mix_into(out, stone, 0.8)
    return soft_clip(out, 1.4)


def gen_mountain_mine_destroy(rng: random.Random) -> list[float]:
    dur = 0.52
    out = [0.0] * num_samples(dur)
    rumble = synth_sweep(0.45, 115.0, 32.0, osc_sine, lambda t, u: env_ar(t, 0.01, 0.18))
    rocks = sweep_bandpass_noise(rng, dur, 1600.0, 180.0, 1.3, lambda t, u: env_ar(t, 0.012, 0.18))
    mix_into(out, rumble, 0.95)
    mix_into(out, rocks, 0.85)
    for k in range(6):
        off = 0.04 + k * 0.065 + rng.uniform(0.0, 0.02)
        crys = synth_modal(
            rng, 0.12, rng.uniform(1100.0, 2600.0),
            [(1.0, 0.8, 0.03), (1.72, 0.55, 0.02)],
            noise_gain=0.3, noise_decay=0.015,
        )
        mix_into(out, crys, 0.5, off)
    return soft_clip(add_echo(out, 0.09, 0.32, 0.28), 1.6)


def gen_mountain_yeti_frenzy_roar(rng: random.Random) -> list[float]:
    dur = 0.60
    out = [0.0] * num_samples(dur)
    low = synth_sweep(dur, 92.0, 145.0, osc_saw, lambda t, u: env_trapezoid(t, dur, 0.05, 0.16), vibrato_hz=26.0, vibrato_depth=0.07)
    high = synth_sweep(dur, 240.0, 520.0, osc_saw, lambda t, u: env_trapezoid(t, dur, 0.08, 0.20), vibrato_hz=32.0, vibrato_depth=0.08)
    breath = sweep_bandpass_noise(rng, dur, 600.0, 1800.0, 1.7, lambda t, u: env_trapezoid(t, dur, 0.04, 0.18))
    mix_into(out, lowpass_filter(low, 480.0), 0.9)
    mix_into(out, biquad_bandpass(high, 760.0, 1.8), 0.75)
    mix_into(out, breath, 0.55)
    return soft_clip(add_echo(out, 0.085, 0.3, 0.25), 2.1)


def gen_mountain_yeti_exhausted(rng: random.Random) -> list[float]:
    dur = 0.45
    out = [0.0] * num_samples(dur)
    sigh = synth_sweep(dur, 170.0, 62.0, osc_tri, lambda t, u: env_trapezoid(t, dur, 0.04, 0.18), vibrato_hz=12.0, vibrato_depth=0.04)
    pant = sweep_bandpass_noise(rng, dur, 950.0, 260.0, 2.2, lambda t, u: env_trapezoid(t, dur, 0.05, 0.15))
    mix_into(out, lowpass_filter(sigh, 360.0), 0.85)
    mix_into(out, pant, 0.7)
    return out


def gen_mountain_yeti_slam(rng: random.Random) -> list[float]:
    dur = 0.36
    out = [0.0] * num_samples(dur)
    sub = synth_sweep(0.32, 130.0, 34.0, osc_sine, lambda t, u: env_ar(t, 0.004, 0.11))
    snow = sweep_bandpass_noise(rng, dur, 1200.0, 160.0, 1.2, lambda t, u: env_ar(t, 0.008, 0.12))
    punch = synth_sweep(0.10, 260.0, 65.0, osc_tri, lambda t, u: exp_decay(t, 0.025))
    mix_into(out, sub, 1.0)
    mix_into(out, snow, 0.8)
    mix_into(out, punch, 0.7)
    return soft_clip(add_echo(out, 0.075, 0.28, 0.25), 1.8)


def gen_mountain_yeti_death(rng: random.Random) -> list[float]:
    dur = 0.68
    out = [0.0] * num_samples(dur)
    wail = synth_sweep(0.55, 290.0, 58.0, osc_saw, lambda t, u: env_trapezoid(t, 0.55, 0.03, 0.22), vibrato_hz=19.0, vibrato_depth=0.07)
    wail = biquad_bandpass(wail, 380.0, 1.4)
    sub_fall = synth_sweep(0.32, 95.0, 28.0, osc_sine, lambda t, u: env_ar(t, 0.006, 0.12))
    snow_crash = sweep_bandpass_noise(rng, 0.32, 1100.0, 140.0, 1.2, lambda t, u: env_ar(t, 0.01, 0.11))
    mix_into(out, wail, 0.95)
    mix_into(out, sub_fall, 0.95, 0.30)
    mix_into(out, snow_crash, 0.75, 0.30)
    return soft_clip(add_echo(out, 0.10, 0.32, 0.30), 1.9)


def gen_mountain_wendigo_cast(rng: random.Random) -> list[float]:
    dur = 0.28
    out = [0.0] * num_samples(dur)
    whistle = synth_sweep(dur, 1850.0, 620.0, osc_sine, lambda t, u: env_ar(t, 0.015, 0.09), vibrato_hz=22.0, vibrato_depth=0.04)
    ice_chime = synth_modal(rng, dur, 1320.0, [(1.0, 0.7, 0.07), (1.49, 0.55, 0.055), (2.26, 0.4, 0.04)], noise_gain=0.15, noise_decay=0.03)
    wind = sweep_bandpass_noise(rng, dur, 3400.0, 1100.0, 3.5, lambda t, u: env_ar(t, 0.02, 0.09))
    mix_into(out, whistle, 0.75)
    mix_into(out, ice_chime, 0.65)
    mix_into(out, wind, 0.65)
    return add_echo(out, 0.06, 0.3, 0.25)


def gen_mountain_wendigo_buff(rng: random.Random) -> list[float]:
    dur = 0.46
    out = [0.0] * num_samples(dur)
    howl1 = synth_sweep(dur, 440.0, 660.0, osc_tri, lambda t, u: env_trapezoid(t, dur, 0.08, 0.16), vibrato_hz=7.5, vibrato_depth=0.03)
    howl2 = synth_sweep(dur, 660.0, 990.0, osc_sine, lambda t, u: env_trapezoid(t, dur, 0.10, 0.18), vibrato_hz=9.0, vibrato_depth=0.025)
    shimmer = sweep_bandpass_noise(rng, dur, 1800.0, 4200.0, 4.0, lambda t, u: env_trapezoid(t, dur, 0.07, 0.16))
    mix_into(out, howl1, 0.75)
    mix_into(out, howl2, 0.6)
    mix_into(out, shimmer, 0.55)
    return add_echo(out, 0.09, 0.38, 0.32)


def gen_mountain_wendigo_cloak(rng: random.Random) -> list[float]:
    dur = 0.26
    out = [0.0] * num_samples(dur)
    gust = sweep_bandpass_noise(rng, dur, 900.0, 3800.0, 3.2, lambda t, u: env_trapezoid(t, dur, 0.04, 0.10))
    frost = synth_sweep(dur, 1200.0, 2400.0, osc_sine, lambda t, u: env_trapezoid(t, dur, 0.03, 0.12))
    mix_into(out, gust, 0.95)
    mix_into(out, frost, 0.35)
    return out


def gen_mountain_wendigo_death(rng: random.Random) -> list[float]:
    dur = 0.50
    out = [0.0] * num_samples(dur)
    lament = synth_sweep(dur, 880.0, 210.0, osc_tri, lambda t, u: env_trapezoid(t, dur, 0.03, 0.22), vibrato_hz=11.0, vibrato_depth=0.05)
    ghost = synth_sweep(dur, 1320.0, 315.0, osc_sine, lambda t, u: env_trapezoid(t, dur, 0.04, 0.24), vibrato_hz=14.0, vibrato_depth=0.04)
    wind = sweep_bandpass_noise(rng, dur, 3000.0, 450.0, 2.5, lambda t, u: env_ar(t, 0.02, 0.18))
    mix_into(out, lament, 0.8)
    mix_into(out, ghost, 0.55)
    mix_into(out, wind, 0.65)
    return add_echo(out, 0.095, 0.4, 0.35)


# ============================================================================
# B. NIVEL 2 — JEFE GOLEM DE HIELO Y ENTORNO MONTAÑA (10 SFX)
# ============================================================================

def gen_boss_golem_roar(rng: random.Random) -> list[float]:
    dur = 0.95
    out = [0.0] * num_samples(dur)
    sub = synth_sweep(dur, 72.0, 38.0, osc_sine, lambda t, u: env_trapezoid(t, dur, 0.06, 0.28))
    growl = synth_sweep(dur, 118.0, 56.0, osc_saw, lambda t, u: env_trapezoid(t, dur, 0.07, 0.30), vibrato_hz=16.0, vibrato_depth=0.06)
    growl = biquad_bandpass(growl, 240.0, 1.3)
    ice_creak = synth_modal(
        rng, dur, 840.0,
        [(1.0, 0.6, 0.24), (1.62, 0.5, 0.18), (2.48, 0.4, 0.12), (3.71, 0.28, 0.08)],
        noise_gain=0.25, noise_decay=0.14,
    )
    blizzard = sweep_bandpass_noise(rng, dur, 1400.0, 380.0, 1.8, lambda t, u: env_trapezoid(t, dur, 0.08, 0.25))
    mix_into(out, sub, 1.0)
    mix_into(out, growl, 0.9)
    mix_into(out, ice_creak, 0.55)
    mix_into(out, blizzard, 0.5)
    return soft_clip(add_echo(out, 0.13, 0.42, 0.36), 2.0)


def gen_boss_golem_ice_spikes(rng: random.Random) -> list[float]:
    dur = 0.48
    out = [0.0] * num_samples(dur)
    for k in range(5):
        off = k * 0.072
        base_f = 980.0 + k * 210.0
        spike = synth_modal(
            rng, 0.16, base_f,
            [(1.0, 0.85, 0.055), (1.58, 0.65, 0.04), (2.63, 0.45, 0.025)],
            noise_gain=0.35, noise_decay=0.018,
        )
        crack = synth_sweep(0.09, 260.0 + k * 25.0, 80.0, osc_tri, lambda t, u: exp_decay(t, 0.028))
        mix_into(out, spike, 0.8, off)
        mix_into(out, crack, 0.65, off)
    return soft_clip(add_echo(out, 0.075, 0.3, 0.26), 1.4)


def gen_boss_golem_rock_throw(rng: random.Random) -> list[float]:
    dur = 0.36
    out = [0.0] * num_samples(dur)
    tear = sweep_bandpass_noise(rng, 0.16, 420.0, 1450.0, 1.8, lambda t, u: env_ar(t, 0.015, 0.06))
    heave = synth_sweep(dur, 85.0, 195.0, osc_tri, lambda t, u: env_trapezoid(t, dur, 0.03, 0.14))
    whoosh = sweep_bandpass_noise(rng, 0.24, 950.0, 220.0, 2.0, lambda t, u: env_ar(t, 0.02, 0.08))
    mix_into(out, tear, 0.65)
    mix_into(out, lowpass_filter(heave, 380.0), 0.85)
    mix_into(out, whoosh, 0.9, 0.10)
    return soft_clip(out, 1.5)


def gen_boss_golem_rock_shatter(rng: random.Random) -> list[float]:
    dur = 0.54
    out = [0.0] * num_samples(dur)
    sub = synth_sweep(0.42, 110.0, 28.0, osc_sine, lambda t, u: env_ar(t, 0.005, 0.15))
    shatter = sweep_bandpass_noise(rng, dur, 3400.0, 260.0, 1.3, lambda t, u: env_ar(t, 0.008, 0.17))
    splash = sweep_bandpass_noise(rng, 0.30, 1200.0, 2800.0, 2.0, lambda t, u: env_ar(t, 0.03, 0.10))
    mix_into(out, sub, 1.0)
    mix_into(out, shatter, 0.85)
    mix_into(out, splash, 0.55, 0.08)
    for k in range(6):
        off = 0.02 + k * 0.055
        shard = synth_modal(rng, 0.14, rng.uniform(1200.0, 3100.0), [(1.0, 0.8, 0.038), (1.71, 0.55, 0.024)], noise_gain=0.2, noise_decay=0.015)
        mix_into(out, shard, 0.5, off)
    return soft_clip(add_echo(out, 0.095, 0.34, 0.30), 1.8)


def gen_boss_golem_minion_throw(rng: random.Random) -> list[float]:
    dur = 0.32
    out = [0.0] * num_samples(dur)
    grab = synth_sweep(0.10, 180.0, 72.0, osc_tri, lambda t, u: exp_decay(t, 0.03))
    fling = sweep_bandpass_noise(rng, 0.24, 340.0, 1500.0, 2.2, lambda t, u: env_ar(t, 0.02, 0.08))
    lift = synth_sweep(0.24, 120.0, 310.0, osc_sine, lambda t, u: env_ar(t, 0.015, 0.09))
    mix_into(out, grab, 0.85)
    mix_into(out, fling, 0.9, 0.06)
    mix_into(out, lift, 0.65, 0.06)
    return soft_clip(out, 1.5)


def gen_boss_golem_minion_impact(rng: random.Random) -> list[float]:
    dur = 0.34
    out = [0.0] * num_samples(dur)
    sub = synth_sweep(0.26, 135.0, 38.0, osc_sine, lambda t, u: env_ar(t, 0.004, 0.09))
    crunch = sweep_bandpass_noise(rng, dur, 1800.0, 220.0, 1.5, lambda t, u: env_ar(t, 0.006, 0.11))
    ice = synth_modal(rng, 0.20, 1150.0, [(1.0, 0.7, 0.045), (1.92, 0.5, 0.028)], noise_gain=0.3, noise_decay=0.018)
    mix_into(out, sub, 1.0)
    mix_into(out, crunch, 0.85)
    mix_into(out, ice, 0.45, 0.01)
    return soft_clip(out, 1.7)


def gen_boss_golem_roll_start(rng: random.Random) -> list[float]:
    dur = 0.44
    out = [0.0] * num_samples(dur)
    morph = synth_sweep(dur, 62.0, 145.0, osc_saw, lambda t, u: env_trapezoid(t, dur, 0.04, 0.10))
    morph = lowpass_filter(morph, 320.0)
    grind = sweep_bandpass_noise(rng, dur, 350.0, 1300.0, 1.7, lambda t, u: env_trapezoid(t, dur, 0.05, 0.08))
    clunk = synth_modal(rng, 0.18, 320.0, [(1.0, 0.8, 0.05), (1.65, 0.6, 0.035)], noise_gain=0.4, noise_decay=0.025)
    mix_into(out, morph, 0.9)
    mix_into(out, grind, 0.8)
    mix_into(out, clunk, 0.75, 0.03)
    return soft_clip(out, 1.7)


def gen_boss_golem_roll_loop(rng: random.Random) -> list[float]:
    dur = 0.34
    out = [0.0] * num_samples(dur)
    n = len(out)
    dt = 1.0 / SAMPLE_RATE
    rumble_noise = lowpass_filter([rng.uniform(-1.0, 1.0) for _ in range(n)], 360.0)
    for i in range(n):
        t = i * dt
        pulse = 0.55 + 0.45 * math.sin(TWO_PI * 5.9 * t)
        sub = math.sin(TWO_PI * (52.0 + 14.0 * math.sin(TWO_PI * 5.9 * t)) * t)
        out[i] = (0.65 * sub + 0.75 * rumble_noise[i]) * pulse
    crisp = sweep_bandpass_noise(rng, dur, 900.0, 520.0, 1.8, lambda t, u: 0.5 + 0.5 * math.sin(TWO_PI * 5.9 * t))
    mix_into(out, crisp, 0.45)
    return soft_clip(out, 1.6)


def gen_boss_golem_death(rng: random.Random) -> list[float]:
    dur = 1.10
    out = [0.0] * num_samples(dur)
    groan = synth_sweep(0.85, 110.0, 26.0, osc_saw, lambda t, u: env_trapezoid(t, 0.85, 0.04, 0.32), vibrato_hz=12.0, vibrato_depth=0.06)
    groan = lowpass_filter(groan, 360.0)
    collapse = synth_sweep(0.65, 85.0, 22.0, osc_sine, lambda t, u: env_ar(t, 0.01, 0.25))
    shatter = sweep_bandpass_noise(rng, dur, 2800.0, 150.0, 1.2, lambda t, u: env_ar(t, 0.03, 0.34))
    mix_into(out, groan, 0.95)
    mix_into(out, collapse, 1.0, 0.34)
    mix_into(out, shatter, 0.85, 0.08)
    for k in range(10):
        off = 0.05 + k * 0.085 + rng.uniform(0.0, 0.025)
        shard = synth_modal(rng, 0.18, rng.uniform(950.0, 2900.0), [(1.0, 0.8, 0.05), (1.64, 0.55, 0.032)], noise_gain=0.25, noise_decay=0.016)
        mix_into(out, shard, 0.48, off)
    return soft_clip(add_echo(out, 0.14, 0.44, 0.38), 2.1)


def gen_env_mountain_ice_slide(rng: random.Random) -> list[float]:
    dur = 0.26
    out = [0.0] * num_samples(dur)
    scrape = sweep_bandpass_noise(rng, dur, 2400.0, 4800.0, 3.8, lambda t, u: env_trapezoid(t, dur, 0.03, 0.09))
    edge = sweep_bandpass_noise(rng, dur, 1500.0, 2600.0, 2.6, lambda t, u: env_trapezoid(t, dur, 0.02, 0.08))
    mix_into(out, scrape, 0.85)
    mix_into(out, edge, 0.55)
    return highpass_filter(out, 900.0)


# ============================================================================
# C. NIVEL 3 — ENEMIGOS DE VOLCÁN (19 SFX)
# ============================================================================

def gen_volcano_crab_attack(rng: random.Random) -> list[float]:
    dur = 0.16
    out = [0.0] * num_samples(dur)
    snap = synth_modal(
        rng, 0.11, 880.0,
        [(1.0, 0.9, 0.016), (1.84, 0.75, 0.012), (3.12, 0.55, 0.009)],
        noise_gain=0.5, noise_decay=0.012,
    )
    sizzle = sweep_bandpass_noise(rng, dur, 4200.0, 1800.0, 2.2, lambda t, u: env_ar(t, 0.008, 0.05))
    mix_into(out, snap, 0.95)
    mix_into(out, sizzle, 0.5, 0.01)
    return soft_clip(out, 1.5)


def gen_volcano_crab_death(rng: random.Random) -> list[float]:
    dur = 0.34
    out = [0.0] * num_samples(dur)
    crack = synth_bone_clacks(rng, 0.22, 4, 620.0)
    hiss = sweep_bandpass_noise(rng, dur, 4800.0, 1400.0, 1.8, lambda t, u: env_ar(t, 0.02, 0.12))
    thud = synth_sweep(0.14, 150.0, 48.0, osc_sine, lambda t, u: exp_decay(t, 0.045))
    mix_into(out, crack, 0.9)
    mix_into(out, hiss, 0.75, 0.03)
    mix_into(out, thud, 0.65)
    return soft_clip(out, 1.5)


def gen_volcano_skeleton_attack(rng: random.Random) -> list[float]:
    dur = 0.16
    out = [0.0] * num_samples(dur)
    slash = sweep_bandpass_noise(rng, dur, 2200.0, 540.0, 2.5, lambda t, u: env_ar(t, 0.012, 0.045))
    blade = synth_modal(rng, 0.12, 1180.0, [(1.0, 0.7, 0.025), (2.21, 0.55, 0.018)], noise_gain=0.25, noise_decay=0.012)
    rattle = synth_bone_clacks(rng, 0.14, 2, 920.0)
    mix_into(out, slash, 0.85)
    mix_into(out, blade, 0.65, 0.01)
    mix_into(out, rattle, 0.55)
    return out


def gen_volcano_skeleton_bone_throw(rng: random.Random) -> list[float]:
    dur = 0.18
    out = [0.0] * num_samples(dur)
    n = len(out)
    dt = 1.0 / SAMPLE_RATE
    spin = sweep_bandpass_noise(rng, dur, 1100.0, 1900.0, 3.0, lambda t, u: env_trapezoid(t, dur, 0.015, 0.05) * (0.55 + 0.45 * math.sin(TWO_PI * 24.0 * t)))
    clack = synth_bone_clacks(rng, 0.08, 2, 1050.0)
    mix_into(out, spin, 0.9)
    mix_into(out, clack, 0.7)
    return out


def gen_volcano_skeleton_build_pile(rng: random.Random) -> list[float]:
    dur = 0.42
    out = [0.0] * num_samples(dur)
    clacks = synth_bone_clacks(rng, dur, 8, 860.0)
    low = synth_sweep(0.28, 170.0, 82.0, osc_tri, lambda t, u: env_ar(t, 0.02, 0.11))
    mix_into(out, clacks, 1.0)
    mix_into(out, low, 0.4, 0.05)
    return out


def gen_volcano_skeleton_death(rng: random.Random) -> list[float]:
    dur = 0.36
    out = [0.0] * num_samples(dur)
    collapse = synth_bone_clacks(rng, dur, 9, 820.0)
    basalt = sweep_bandpass_noise(rng, 0.24, 1500.0, 320.0, 1.7, lambda t, u: env_ar(t, 0.01, 0.09))
    mix_into(out, collapse, 1.0)
    mix_into(out, basalt, 0.45, 0.04)
    return add_echo(out, 0.06, 0.25, 0.22)


def gen_volcano_bonepile_spawn(rng: random.Random) -> list[float]:
    dur = 0.30
    out = [0.0] * num_samples(dur)
    rise = synth_sweep(dur, 140.0, 390.0, osc_tri, lambda t, u: env_trapezoid(t, dur, 0.03, 0.10))
    clacks = synth_bone_clacks(rng, 0.26, 6, 940.0)
    mix_into(out, biquad_bandpass(rise, 420.0, 2.0), 0.7)
    mix_into(out, clacks, 0.95, 0.02)
    return out


def gen_volcano_bonepile_hit(rng: random.Random) -> list[float]:
    dur = 0.14
    out = [0.0] * num_samples(dur)
    clacks = synth_bone_clacks(rng, dur, 3, 980.0)
    thump = synth_sweep(0.08, 220.0, 75.0, osc_sine, lambda t, u: exp_decay(t, 0.022))
    mix_into(out, clacks, 0.95)
    mix_into(out, thump, 0.55)
    return out


def gen_volcano_bonepile_destroy(rng: random.Random) -> list[float]:
    dur = 0.48
    out = [0.0] * num_samples(dur)
    clacks = synth_bone_clacks(rng, dur, 14, 790.0)
    sub = synth_sweep(0.28, 125.0, 38.0, osc_sine, lambda t, u: env_ar(t, 0.005, 0.11))
    dust = sweep_bandpass_noise(rng, dur, 1600.0, 260.0, 1.5, lambda t, u: env_ar(t, 0.01, 0.16))
    mix_into(out, clacks, 1.0)
    mix_into(out, sub, 0.7)
    mix_into(out, dust, 0.55)
    return soft_clip(add_echo(out, 0.08, 0.3, 0.25), 1.4)


def gen_volcano_wyrm_spit(rng: random.Random) -> list[float]:
    dur = 0.28
    out = [0.0] * num_samples(dur)
    squirt = sweep_bandpass_noise(rng, dur, 480.0, 2400.0, 2.4, lambda t, u: env_ar(t, 0.015, 0.09))
    bubbles = synth_bubbles(rng, dur, 6, 160.0, 480.0)
    hiss = synth_sweep(0.22, 340.0, 130.0, osc_saw, lambda t, u: env_ar(t, 0.01, 0.08))
    mix_into(out, squirt, 0.85)
    mix_into(out, bubbles, 0.7)
    mix_into(out, lowpass_filter(hiss, 700.0), 0.55)
    return soft_clip(out, 1.5)


def gen_volcano_wyrm_lava_splash(rng: random.Random) -> list[float]:
    dur = 0.38
    out = [0.0] * num_samples(dur)
    pop = synth_sweep(0.22, 165.0, 42.0, osc_sine, lambda t, u: env_ar(t, 0.005, 0.08))
    sizzle = sweep_bandpass_noise(rng, dur, 4600.0, 820.0, 1.5, lambda t, u: env_ar(t, 0.012, 0.14))
    bubbles = synth_bubbles(rng, dur, 8, 120.0, 420.0)
    mix_into(out, pop, 0.9)
    mix_into(out, sizzle, 0.85)
    mix_into(out, bubbles, 0.65, 0.03)
    return soft_clip(out, 1.6)


def gen_volcano_wyrm_attack(rng: random.Random) -> list[float]:
    dur = 0.32
    out = [0.0] * num_samples(dur)
    lunge = sweep_bandpass_noise(rng, dur, 1400.0, 240.0, 1.8, lambda t, u: env_ar(t, 0.02, 0.11))
    roar = synth_sweep(dur, 230.0, 88.0, osc_saw, lambda t, u: env_ar(t, 0.015, 0.11), vibrato_hz=24.0, vibrato_depth=0.06)
    sub = synth_sweep(0.20, 120.0, 44.0, osc_sine, lambda t, u: exp_decay(t, 0.07))
    mix_into(out, lunge, 0.85)
    mix_into(out, biquad_bandpass(roar, 460.0, 1.6), 0.8)
    mix_into(out, sub, 0.75)
    return soft_clip(out, 1.7)


def gen_volcano_wyrm_death(rng: random.Random) -> list[float]:
    dur = 0.62
    out = [0.0] * num_samples(dur)
    shriek = synth_sweep(dur, 920.0, 130.0, osc_saw, lambda t, u: env_trapezoid(t, dur, 0.03, 0.24), vibrato_hz=28.0, vibrato_depth=0.08)
    shriek = biquad_bandpass(shriek, 680.0, 1.8)
    sizzle = sweep_bandpass_noise(rng, dur, 3600.0, 600.0, 1.6, lambda t, u: env_ar(t, 0.04, 0.22))
    sub = synth_sweep(0.45, 110.0, 34.0, osc_sine, lambda t, u: env_ar(t, 0.02, 0.18))
    mix_into(out, shriek, 0.9)
    mix_into(out, sizzle, 0.65)
    mix_into(out, sub, 0.7)
    return soft_clip(add_echo(out, 0.10, 0.35, 0.30), 1.8)


def gen_volcano_reaper_scythe(rng: random.Random) -> list[float]:
    dur = 0.28
    out = [0.0] * num_samples(dur)
    arc = sweep_bandpass_noise(rng, dur, 1900.0, 260.0, 2.6, lambda t, u: env_ar(t, 0.025, 0.09))
    steel = synth_modal(
        rng, dur, 580.0,
        [(1.0, 0.75, 0.085), (1.73, 0.6, 0.06), (2.91, 0.45, 0.04), (4.4, 0.25, 0.025)],
        noise_gain=0.2, noise_decay=0.02,
    )
    sub = synth_sweep(0.18, 145.0, 52.0, osc_sine, lambda t, u: env_ar(t, 0.015, 0.07))
    mix_into(out, arc, 0.9)
    mix_into(out, steel, 0.75)
    mix_into(out, sub, 0.6)
    return soft_clip(add_echo(out, 0.07, 0.3, 0.25), 1.4)


def gen_volcano_reaper_skull_throw(rng: random.Random) -> list[float]:
    dur = 0.26
    out = [0.0] * num_samples(dur)
    wail = synth_sweep(dur, 1120.0, 360.0, osc_tri, lambda t, u: env_ar(t, 0.02, 0.09), vibrato_hz=17.0, vibrato_depth=0.05)
    whoosh = sweep_bandpass_noise(rng, dur, 2400.0, 520.0, 3.0, lambda t, u: env_ar(t, 0.015, 0.08))
    mix_into(out, wail, 0.8)
    mix_into(out, whoosh, 0.85)
    return add_echo(out, 0.06, 0.32, 0.26)


def gen_volcano_reaper_skull_explode(rng: random.Random) -> list[float]:
    dur = 0.46
    out = [0.0] * num_samples(dur)
    sub = synth_sweep(0.40, 125.0, 28.0, osc_sine, lambda t, u: env_ar(t, 0.004, 0.15))
    boom = sweep_bandpass_noise(rng, dur, 1800.0, 140.0, 1.3, lambda t, u: env_ar(t, 0.008, 0.16))
    bell = synth_modal(rng, dur, 340.0, [(1.0, 0.7, 0.14), (1.41, 0.55, 0.11), (2.23, 0.4, 0.07)], noise_gain=0.2, noise_decay=0.03)
    mix_into(out, sub, 1.0)
    mix_into(out, boom, 0.85)
    mix_into(out, bell, 0.55)
    return soft_clip(add_echo(out, 0.10, 0.36, 0.30), 2.0)


def gen_volcano_reaper_teleport(rng: random.Random) -> list[float]:
    dur = 0.32
    out = [0.0] * num_samples(dur)
    fade_out = sweep_bandpass_noise(rng, 0.16, 2800.0, 320.0, 2.6, lambda t, u: env_trapezoid(t, 0.16, 0.02, 0.05))
    fade_in = sweep_bandpass_noise(rng, 0.18, 320.0, 2600.0, 2.8, lambda t, u: env_trapezoid(t, 0.18, 0.03, 0.06))
    tone = synth_sweep(dur, 480.0, 160.0, osc_sine, lambda t, u: env_trapezoid(t, dur, 0.03, 0.10))
    mix_into(out, fade_out, 0.85, 0.0)
    mix_into(out, fade_in, 0.9, 0.13)
    mix_into(out, tone, 0.45)
    return add_echo(out, 0.075, 0.35, 0.28)


def gen_volcano_reaper_buff(rng: random.Random) -> list[float]:
    dur = 0.46
    out = [0.0] * num_samples(dur)
    toll = synth_modal(
        rng, dur, 220.0,
        [(1.0, 0.95, 0.20), (1.5, 0.65, 0.16), (2.0, 0.5, 0.13), (2.37, 0.45, 0.10), (3.18, 0.3, 0.07)],
        noise_gain=0.12, noise_decay=0.02,
    )
    aura = sweep_bandpass_noise(rng, dur, 450.0, 1400.0, 3.2, lambda t, u: env_trapezoid(t, dur, 0.06, 0.18))
    mix_into(out, toll, 0.95)
    mix_into(out, aura, 0.45)
    return add_echo(out, 0.11, 0.42, 0.35)


def gen_volcano_reaper_death(rng: random.Random) -> list[float]:
    dur = 0.65
    out = [0.0] * num_samples(dur)
    dissolve = synth_sweep(dur, 420.0, 68.0, osc_saw, lambda t, u: env_trapezoid(t, dur, 0.03, 0.28), vibrato_hz=10.0, vibrato_depth=0.06)
    dissolve = biquad_bandpass(dissolve, 320.0, 1.6)
    chime = synth_modal(rng, dur, 310.0, [(1.0, 0.7, 0.22), (1.68, 0.55, 0.16), (2.82, 0.4, 0.11)], noise_gain=0.15, noise_decay=0.04)
    smoke = sweep_bandpass_noise(rng, dur, 2400.0, 260.0, 2.0, lambda t, u: env_ar(t, 0.03, 0.24))
    mix_into(out, dissolve, 0.85)
    mix_into(out, chime, 0.65)
    mix_into(out, smoke, 0.6)
    return soft_clip(add_echo(out, 0.12, 0.44, 0.38), 1.6)


# ============================================================================
# D. NIVEL 3 — JEFE SERPIENTE ESQUELÉTICA Y ENTORNO VOLCÁN (15 SFX)
# ============================================================================

def gen_boss_serpent_emerge(rng: random.Random) -> list[float]:
    dur = 0.85
    out = [0.0] * num_samples(dur)
    magma = synth_sweep(dur, 48.0, 125.0, osc_sine, lambda t, u: env_trapezoid(t, dur, 0.06, 0.24))
    hiss = sweep_bandpass_noise(rng, dur, 1100.0, 4200.0, 2.0, lambda t, u: env_trapezoid(t, dur, 0.10, 0.26))
    bones = synth_bone_clacks(rng, 0.70, 10, 640.0)
    bubbles = synth_bubbles(rng, 0.50, 9, 95.0, 320.0)
    mix_into(out, magma, 0.95)
    mix_into(out, hiss, 0.85)
    mix_into(out, bones, 0.75, 0.08)
    mix_into(out, bubbles, 0.55)
    return soft_clip(add_echo(out, 0.12, 0.38, 0.32), 1.8)


def gen_boss_serpent_fireball_shoot(rng: random.Random) -> list[float]:
    dur = 0.30
    out = [0.0] * num_samples(dur)
    blast = synth_sweep(dur, 240.0, 58.0, osc_saw, lambda t, u: env_ar(t, 0.01, 0.10))
    flame = sweep_bandpass_noise(rng, dur, 2200.0, 380.0, 1.7, lambda t, u: env_ar(t, 0.012, 0.11))
    clack = synth_bone_clacks(rng, 0.09, 2, 740.0)
    mix_into(out, lowpass_filter(blast, 520.0), 0.9)
    mix_into(out, flame, 0.9)
    mix_into(out, clack, 0.55)
    return soft_clip(out, 1.8)


def gen_boss_serpent_fireball_hit(rng: random.Random) -> list[float]:
    dur = 0.40
    out = [0.0] * num_samples(dur)
    sub = synth_sweep(0.36, 130.0, 30.0, osc_sine, lambda t, u: env_ar(t, 0.004, 0.13))
    fire = sweep_bandpass_noise(rng, dur, 2600.0, 200.0, 1.3, lambda t, u: env_ar(t, 0.008, 0.15))
    crackle = sweep_bandpass_noise(rng, 0.25, 4800.0, 1800.0, 2.2, lambda t, u: env_ar(t, 0.02, 0.09))
    mix_into(out, sub, 1.0)
    mix_into(out, fire, 0.9)
    mix_into(out, crackle, 0.5, 0.03)
    return soft_clip(add_echo(out, 0.09, 0.32, 0.28), 2.0)


def gen_boss_serpent_bite_lunge(rng: random.Random) -> list[float]:
    dur = 0.42
    out = [0.0] * num_samples(dur)
    rush = sweep_bandpass_noise(rng, 0.26, 420.0, 2400.0, 2.0, lambda t, u: env_trapezoid(t, 0.26, 0.03, 0.05))
    jaw = synth_modal(
        rng, 0.20, 480.0,
        [(1.0, 0.95, 0.03), (1.78, 0.8, 0.022), (2.94, 0.6, 0.015), (4.2, 0.4, 0.01)],
        noise_gain=0.65, noise_decay=0.018,
    )
    snap_sub = synth_sweep(0.18, 160.0, 45.0, osc_sine, lambda t, u: exp_decay(t, 0.055))
    mix_into(out, rush, 0.8)
    mix_into(out, jaw, 1.0, 0.18)
    mix_into(out, snap_sub, 0.9, 0.18)
    return soft_clip(out, 1.9)


def gen_boss_serpent_platform_stun(rng: random.Random) -> list[float]:
    dur = 0.48
    out = [0.0] * num_samples(dur)
    crash = synth_sweep(0.28, 145.0, 36.0, osc_sine, lambda t, u: env_ar(t, 0.004, 0.10))
    bones = synth_bone_clacks(rng, 0.32, 7, 680.0)
    wobble = synth_sweep(0.40, 380.0, 210.0, osc_tri, lambda t, u: env_trapezoid(t, 0.40, 0.02, 0.16), vibrato_hz=15.0, vibrato_depth=0.14)
    mix_into(out, crash, 0.95)
    mix_into(out, bones, 0.85)
    mix_into(out, wobble, 0.55, 0.06)
    return soft_clip(out, 1.7)


def gen_boss_serpent_submerge(rng: random.Random) -> list[float]:
    dur = 0.62
    out = [0.0] * num_samples(dur)
    dive = synth_sweep(dur, 165.0, 34.0, osc_sine, lambda t, u: env_trapezoid(t, dur, 0.04, 0.20))
    lava = sweep_bandpass_noise(rng, dur, 1800.0, 180.0, 1.6, lambda t, u: env_trapezoid(t, dur, 0.05, 0.22))
    bubbles = synth_bubbles(rng, dur, 12, 85.0, 310.0)
    mix_into(out, dive, 0.95)
    mix_into(out, lava, 0.8)
    mix_into(out, bubbles, 0.75, 0.04)
    return soft_clip(out, 1.6)


def gen_boss_serpent_platform_erupt(rng: random.Random) -> list[float]:
    dur = 0.72
    out = [0.0] * num_samples(dur)
    sub = synth_sweep(0.62, 120.0, 24.0, osc_sine, lambda t, u: env_ar(t, 0.006, 0.24))
    blast = sweep_bandpass_noise(rng, dur, 2400.0, 140.0, 1.1, lambda t, u: env_ar(t, 0.01, 0.25))
    bones = synth_bone_clacks(rng, 0.48, 8, 600.0)
    roar = synth_sweep(0.55, 190.0, 72.0, osc_saw, lambda t, u: env_ar(t, 0.02, 0.20))
    mix_into(out, sub, 1.0)
    mix_into(out, blast, 0.95)
    mix_into(out, bones, 0.65, 0.04)
    mix_into(out, lowpass_filter(roar, 460.0), 0.7, 0.02)
    return soft_clip(add_echo(out, 0.12, 0.4, 0.34), 2.2)


def gen_boss_serpent_death(rng: random.Random) -> list[float]:
    dur = 1.15
    out = [0.0] * num_samples(dur)
    agony = synth_sweep(0.90, 340.0, 44.0, osc_saw, lambda t, u: env_trapezoid(t, 0.90, 0.04, 0.34), vibrato_hz=18.0, vibrato_depth=0.08)
    agony = biquad_bandpass(agony, 380.0, 1.4)
    bones = synth_bone_clacks(rng, 0.95, 18, 620.0)
    magma_sink = sweep_bandpass_noise(rng, 0.75, 2200.0, 160.0, 1.3, lambda t, u: env_ar(t, 0.03, 0.28))
    sub = synth_sweep(0.80, 95.0, 22.0, osc_sine, lambda t, u: env_ar(t, 0.02, 0.32))
    mix_into(out, agony, 0.9)
    mix_into(out, bones, 0.85, 0.06)
    mix_into(out, magma_sink, 0.8, 0.28)
    mix_into(out, sub, 0.95, 0.25)
    return soft_clip(add_echo(out, 0.14, 0.44, 0.38), 2.2)


def gen_env_volcano_lava_sizzle(rng: random.Random) -> list[float]:
    dur = 0.28
    out = [0.0] * num_samples(dur)
    sizzle = sweep_bandpass_noise(rng, dur, 5600.0, 2200.0, 1.6, lambda t, u: env_ar(t, 0.01, 0.10))
    bubbles = synth_bubbles(rng, dur, 5, 180.0, 520.0)
    mix_into(out, highpass_filter(sizzle, 1600.0), 0.95)
    mix_into(out, bubbles, 0.45)
    return out


def gen_env_volcano_geyser_warn(rng: random.Random) -> list[float]:
    dur = 0.38
    out = [0.0] * num_samples(dur)
    rise = sweep_bandpass_noise(rng, dur, 220.0, 1250.0, 2.2, lambda t, u: (0.25 + 0.75 * u) * env_trapezoid(t, dur, 0.03, 0.04))
    pressure = synth_sweep(dur, 62.0, 165.0, osc_sine, lambda t, u: 0.3 + 0.7 * u)
    bubbles = synth_bubbles(rng, dur, 9, 110.0, 380.0)
    mix_into(out, rise, 0.8)
    mix_into(out, pressure, 0.75)
    mix_into(out, bubbles, 0.85)
    return soft_clip(out, 1.4)


def gen_env_volcano_geyser_erupt(rng: random.Random) -> list[float]:
    dur = 0.52
    out = [0.0] * num_samples(dur)
    jet = sweep_bandpass_noise(rng, dur, 2800.0, 420.0, 1.3, lambda t, u: env_ar(t, 0.015, 0.20))
    sub = synth_sweep(0.42, 130.0, 36.0, osc_sine, lambda t, u: env_ar(t, 0.008, 0.15))
    hiss = sweep_bandpass_noise(rng, dur, 4800.0, 1900.0, 2.0, lambda t, u: env_ar(t, 0.02, 0.18))
    mix_into(out, jet, 0.95)
    mix_into(out, sub, 0.9)
    mix_into(out, hiss, 0.55)
    return soft_clip(add_echo(out, 0.09, 0.3, 0.26), 1.9)


def gen_env_volcano_meteor_impact(rng: random.Random) -> list[float]:
    dur = 0.56
    out = [0.0] * num_samples(dur)
    whistle = synth_sweep(0.11, 1450.0, 220.0, osc_sine, lambda t, u: env_trapezoid(t, 0.11, 0.01, 0.02))
    sub = synth_sweep(0.48, 125.0, 24.0, osc_sine, lambda t, u: env_ar(t, 0.005, 0.18))
    blast = sweep_bandpass_noise(rng, 0.50, 2600.0, 130.0, 1.2, lambda t, u: env_ar(t, 0.008, 0.18))
    mix_into(out, whistle, 0.55, 0.0)
    mix_into(out, sub, 1.0, 0.06)
    mix_into(out, blast, 0.95, 0.06)
    return soft_clip(add_echo(out, 0.11, 0.36, 0.30), 2.1)


def gen_env_volcano_platform_crack(rng: random.Random) -> list[float]:
    dur = 0.36
    out = [0.0] * num_samples(dur)
    rumble = synth_sweep(dur, 76.0, 52.0, osc_sine, lambda t, u: env_trapezoid(t, dur, 0.03, 0.10), vibrato_hz=20.0, vibrato_depth=0.09)
    cracks = synth_bone_clacks(rng, dur, 5, 520.0)
    gravel = sweep_bandpass_noise(rng, dur, 1400.0, 360.0, 1.7, lambda t, u: env_trapezoid(t, dur, 0.02, 0.12))
    mix_into(out, rumble, 0.9)
    mix_into(out, cracks, 0.8)
    mix_into(out, gravel, 0.65)
    return soft_clip(out, 1.5)


def gen_env_volcano_platform_collapse(rng: random.Random) -> list[float]:
    dur = 0.50
    out = [0.0] * num_samples(dur)
    drop = synth_sweep(0.42, 115.0, 28.0, osc_sine, lambda t, u: env_ar(t, 0.008, 0.17))
    debris = sweep_bandpass_noise(rng, dur, 1900.0, 180.0, 1.3, lambda t, u: env_ar(t, 0.01, 0.18))
    splash = sweep_bandpass_noise(rng, 0.24, 3800.0, 950.0, 1.8, lambda t, u: env_ar(t, 0.02, 0.09))
    mix_into(out, drop, 0.95)
    mix_into(out, debris, 0.9)
    mix_into(out, splash, 0.6, 0.20)
    return soft_clip(add_echo(out, 0.095, 0.32, 0.28), 1.8)


def gen_env_volcano_platform_rebuild(rng: random.Random) -> list[float]:
    dur = 0.44
    out = [0.0] * num_samples(dur)
    rise = synth_sweep(dur, 48.0, 138.0, osc_tri, lambda t, u: env_trapezoid(t, dur, 0.05, 0.10))
    scrape = sweep_bandpass_noise(rng, dur, 260.0, 1400.0, 1.8, lambda t, u: env_trapezoid(t, dur, 0.04, 0.10))
    lock = synth_modal(rng, 0.14, 320.0, [(1.0, 0.85, 0.035), (1.76, 0.6, 0.024)], noise_gain=0.35, noise_decay=0.015)
    mix_into(out, lowpass_filter(rise, 380.0), 0.9)
    mix_into(out, scrape, 0.75)
    mix_into(out, lock, 0.85, 0.28)
    return soft_clip(out, 1.5)


CATALOGO_LOTE_2 = [
    # A. Nivel 2 — Enemigos de Montañas (17)
    ("mountain_golemite_attack.wav", gen_mountain_golemite_attack),
    ("mountain_golemite_death.wav", gen_mountain_golemite_death),
    ("mountain_dwarf_axe_attack.wav", gen_mountain_dwarf_axe_attack),
    ("mountain_dwarf_crossbow_shoot.wav", gen_mountain_dwarf_crossbow_shoot),
    ("mountain_dwarf_build_mine.wav", gen_mountain_dwarf_build_mine),
    ("mountain_dwarf_death.wav", gen_mountain_dwarf_death),
    ("mountain_mine_spawn.wav", gen_mountain_mine_spawn),
    ("mountain_mine_hit.wav", gen_mountain_mine_hit),
    ("mountain_mine_destroy.wav", gen_mountain_mine_destroy),
    ("mountain_yeti_frenzy_roar.wav", gen_mountain_yeti_frenzy_roar),
    ("mountain_yeti_exhausted.wav", gen_mountain_yeti_exhausted),
    ("mountain_yeti_slam.wav", gen_mountain_yeti_slam),
    ("mountain_yeti_death.wav", gen_mountain_yeti_death),
    ("mountain_wendigo_cast.wav", gen_mountain_wendigo_cast),
    ("mountain_wendigo_buff.wav", gen_mountain_wendigo_buff),
    ("mountain_wendigo_cloak.wav", gen_mountain_wendigo_cloak),
    ("mountain_wendigo_death.wav", gen_mountain_wendigo_death),
    # B. Nivel 2 — Jefe Golem de hielo y entorno Montaña (10)
    ("boss_golem_roar.wav", gen_boss_golem_roar),
    ("boss_golem_ice_spikes.wav", gen_boss_golem_ice_spikes),
    ("boss_golem_rock_throw.wav", gen_boss_golem_rock_throw),
    ("boss_golem_rock_shatter.wav", gen_boss_golem_rock_shatter),
    ("boss_golem_minion_throw.wav", gen_boss_golem_minion_throw),
    ("boss_golem_minion_impact.wav", gen_boss_golem_minion_impact),
    ("boss_golem_roll_start.wav", gen_boss_golem_roll_start),
    ("boss_golem_roll_loop.wav", gen_boss_golem_roll_loop),
    ("boss_golem_death.wav", gen_boss_golem_death),
    ("env_mountain_ice_slide.wav", gen_env_mountain_ice_slide),
    # C. Nivel 3 — Enemigos de Volcán (19)
    ("volcano_crab_attack.wav", gen_volcano_crab_attack),
    ("volcano_crab_death.wav", gen_volcano_crab_death),
    ("volcano_skeleton_attack.wav", gen_volcano_skeleton_attack),
    ("volcano_skeleton_bone_throw.wav", gen_volcano_skeleton_bone_throw),
    ("volcano_skeleton_build_pile.wav", gen_volcano_skeleton_build_pile),
    ("volcano_skeleton_death.wav", gen_volcano_skeleton_death),
    ("volcano_bonepile_spawn.wav", gen_volcano_bonepile_spawn),
    ("volcano_bonepile_hit.wav", gen_volcano_bonepile_hit),
    ("volcano_bonepile_destroy.wav", gen_volcano_bonepile_destroy),
    ("volcano_wyrm_spit.wav", gen_volcano_wyrm_spit),
    ("volcano_wyrm_lava_splash.wav", gen_volcano_wyrm_lava_splash),
    ("volcano_wyrm_attack.wav", gen_volcano_wyrm_attack),
    ("volcano_wyrm_death.wav", gen_volcano_wyrm_death),
    ("volcano_reaper_scythe.wav", gen_volcano_reaper_scythe),
    ("volcano_reaper_skull_throw.wav", gen_volcano_reaper_skull_throw),
    ("volcano_reaper_skull_explode.wav", gen_volcano_reaper_skull_explode),
    ("volcano_reaper_teleport.wav", gen_volcano_reaper_teleport),
    ("volcano_reaper_buff.wav", gen_volcano_reaper_buff),
    ("volcano_reaper_death.wav", gen_volcano_reaper_death),
    # D. Nivel 3 — Jefe Serpiente esquelética y entorno Volcán (15)
    ("boss_serpent_emerge.wav", gen_boss_serpent_emerge),
    ("boss_serpent_fireball_shoot.wav", gen_boss_serpent_fireball_shoot),
    ("boss_serpent_fireball_hit.wav", gen_boss_serpent_fireball_hit),
    ("boss_serpent_bite_lunge.wav", gen_boss_serpent_bite_lunge),
    ("boss_serpent_platform_stun.wav", gen_boss_serpent_platform_stun),
    ("boss_serpent_submerge.wav", gen_boss_serpent_submerge),
    ("boss_serpent_platform_erupt.wav", gen_boss_serpent_platform_erupt),
    ("boss_serpent_death.wav", gen_boss_serpent_death),
    ("env_volcano_lava_sizzle.wav", gen_env_volcano_lava_sizzle),
    ("env_volcano_geyser_warn.wav", gen_env_volcano_geyser_warn),
    ("env_volcano_geyser_erupt.wav", gen_env_volcano_geyser_erupt),
    ("env_volcano_meteor_impact.wav", gen_env_volcano_meteor_impact),
    ("env_volcano_platform_crack.wav", gen_env_volcano_platform_crack),
    ("env_volcano_platform_collapse.wav", gen_env_volcano_platform_collapse),
    ("env_volcano_platform_rebuild.wav", gen_env_volcano_platform_rebuild),
]


def main() -> None:
    root_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    out_dir = os.path.join(root_dir, "assets", "audio", "sfx")
    os.makedirs(out_dir, exist_ok=True)

    for filename, generator in CATALOGO_LOTE_2:
        rng = make_rng(filename)
        samples = generator(rng)
        out_path = os.path.join(out_dir, filename)
        write_wav(out_path, samples)

    print(f"[MIDival SFX Lote 2] Generados {len(CATALOGO_LOTE_2)} archivos WAV en: {out_dir}")


if __name__ == "__main__":
    main()
