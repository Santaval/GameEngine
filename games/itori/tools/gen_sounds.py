#!/usr/bin/env python3
"""Genera sonidos SINTETICOS de prueba para el sandbox de Itori.

Solo sirven para oir algo mientras no hay clips reales. No se parecen lo
suficiente a una motosierra o un disparo reales como para entrenar o evaluar
un modelo. Reemplazar cada archivo por un clip real con el mismo nombre.

Uso (desde la raiz del repo):
    python3 games/itori/tools/gen_sounds.py
Necesita numpy y ffmpeg.
"""
import os
import subprocess
import tempfile
import wave

import numpy as np

SR = 22050
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "sounds")
rng = np.random.default_rng(7)


def t(sec):
    return np.arange(int(SR * sec)) / SR


def lowpass(x, alpha):
    y = np.empty_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc += alpha * (v - acc)
        y[i] = acc
    return y


def pink(n):
    w = rng.standard_normal(n)
    return lowpass(w, 0.05) + 0.3 * lowpass(w, 0.3)


def fade(x, ms=30):
    k = int(SR * ms / 1000)
    env = np.ones_like(x)
    env[:k] = np.linspace(0, 1, k)
    env[-k:] = np.linspace(1, 0, k)
    return x * env


def loopable(x, ms=400):
    """Cruza el final con el principio para que el loop no haga clic."""
    k = int(SR * ms / 1000)
    head, tail = x[:k].copy(), x[-k:]
    ramp = np.linspace(0, 1, k)
    x = x[:-k].copy()
    x[:k] = tail * (1 - ramp) + head * ramp
    return x


def bosque():
    n = int(SR * 20)
    x = 0.25 * pink(n)
    # chicharras: tono alto modulado que entra y sale
    tt = t(20)
    cic = np.sin(2 * np.pi * 4200 * tt) * (0.5 + 0.5 * np.sin(2 * np.pi * 38 * tt))
    x += 0.04 * cic * (0.5 + 0.5 * np.sin(2 * np.pi * 0.07 * tt))
    # pajaros: chirridos cortos al azar
    for _ in range(25):
        start = rng.integers(0, n - SR)
        d = rng.uniform(0.08, 0.25)
        tc = t(d)
        f0 = rng.uniform(2000, 3500)
        chirp = np.sin(2 * np.pi * (f0 + 1500 * tc / d) * tc) * np.hanning(len(tc))
        x[start:start + len(tc)] += 0.15 * chirp
    return loopable(x)


def motosierra():
    tt = t(4.4)
    f = 110 + 6 * np.sin(2 * np.pi * 0.7 * tt)  # motor con algo de variacion
    phase = 2 * np.pi * np.cumsum(f) / SR
    saw = 2 * ((phase / (2 * np.pi)) % 1) - 1
    x = 0.6 * saw + 0.25 * np.sign(np.sin(2 * phase))
    x += 0.35 * lowpass(rng.standard_normal(len(tt)), 0.5)  # cadena y madera
    x *= 0.8 + 0.2 * np.sin(2 * np.pi * 9 * tt)
    return loopable(x)


def disparo():
    tt = t(1.5)
    env = np.exp(-tt / 0.03) + 0.25 * np.exp(-tt / 0.35)  # golpe + eco
    x = rng.standard_normal(len(tt)) * env
    x += 0.8 * np.sin(2 * np.pi * 70 * tt) * np.exp(-tt / 0.05)
    return fade(x, 5)


def vehiculo():
    tt = t(4.4)
    f = 42 + 3 * np.sin(2 * np.pi * 0.3 * tt)
    phase = 2 * np.pi * np.cumsum(f) / SR
    x = np.sin(phase) + 0.5 * np.sin(2 * phase) + 0.3 * np.sin(3 * phase)
    x += 0.4 * lowpass(rng.standard_normal(len(tt)), 0.08)
    return loopable(x)


def congo():
    n = int(SR * 8)
    x = np.zeros(n)
    pos = int(SR * 0.3)
    while pos < n - SR * 2:
        d = rng.uniform(0.9, 1.6)
        tc = t(d)
        f = 300 + 150 * np.sin(np.pi * tc / d)  # rugido que sube y baja
        ph = 2 * np.pi * np.cumsum(f) / SR
        voice = np.sign(np.sin(ph)) * 0.5 + np.sin(2 * ph) * 0.3
        voice += 0.4 * rng.standard_normal(len(tc))
        x[pos:pos + len(tc)] += lowpass(voice, 0.25) * np.hanning(len(tc))
        pos += len(tc) + int(SR * rng.uniform(0.2, 0.6))
    return loopable(x)


def trueno():
    tt = t(4.0)
    env = np.minimum(tt / 0.15, 1) * np.exp(-tt / 1.2)
    x = lowpass(rng.standard_normal(len(tt)), 0.03) * env * 4
    x += 0.5 * rng.standard_normal(len(tt)) * np.exp(-tt / 0.08)
    return fade(x, 10)


def save(name, x):
    x = x / (np.max(np.abs(x)) + 1e-9) * 0.9
    pcm = (x * 32767).astype(np.int16)
    with tempfile.TemporaryDirectory() as tmp:
        wav = os.path.join(tmp, name + ".wav")
        with wave.open(wav, "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes(pcm.tobytes())
        mp3 = os.path.join(OUT, name + ".mp3")
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", wav, "-b:a", "96k", mp3], check=True)
    print("ok", name)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for fn in (bosque, motosierra, disparo, vehiculo, congo, trueno):
        save(fn.__name__, fn())
