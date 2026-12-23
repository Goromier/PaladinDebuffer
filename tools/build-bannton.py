#!/usr/bin/env python3
"""Erzeugt den eigenen Bann-Ton in neun Lautstaerken (Sounds/Bannton_10.ogg ... _90.ogg).

Noetig, weil WoW Forever den Ton fuer geheime Debuffs selbst abspielt
(AddAuraSound) und dabei keine Lautstaerke annimmt. Bei 100 % nimmt das
Addon den Originalton des Spiels. Braucht ffmpeg mit libvorbis.

Aufruf:  python3 tools/build-bannton.py <Ordner Sounds> [weitere Ordner]
"""
import array
import math
import os
import subprocess
import sys

RATE = 44100
DAUER = 0.75
SCHLAEGE = ((0.0, 659.26), (0.13, 987.77))              # Beginn, Grundton (e2, h2)
TEILTOENE = ((1.0, 1.0, 7), (2.0, 0.45, 10), (3.01, 0.2, 15))   # Faktor, Staerke, Abklingen


def welle():
    n = int(RATE * DAUER)
    out = [0.0] * n
    for start, f in SCHLAEGE:
        s0 = int(start * RATE)
        for i in range(s0, n):
            t = (i - s0) / RATE
            an = min(1.0, t / 0.004)
            out[i] += an * sum(a * math.exp(-k * t) * math.sin(2 * math.pi * f * m * t) for m, a, k in TEILTOENE)
    for i in range(int(RATE * 0.05)):                    # weich ausblenden
        out[n - 1 - i] *= i / (RATE * 0.05)
    spitze = max(map(abs, out))
    return [v / spitze * 0.95 for v in out]


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    w = welle()
    for ordner in sys.argv[1:]:
        os.makedirs(ordner, exist_ok=True)
        for p in range(10, 100, 10):
            pcm = array.array("h", (int(v * p / 100 * 32767) for v in w)).tobytes()
            subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(RATE), "-ac", "1", "-i", "-",
                            "-c:a", "libvorbis", "-q:a", "4", "-map_metadata", "-1",
                            "-fflags", "+bitexact", "-flags:a", "+bitexact",
                            os.path.join(ordner, "Bannton_%d.ogg" % p)], input=pcm, check=True)


if __name__ == "__main__":
    main()
