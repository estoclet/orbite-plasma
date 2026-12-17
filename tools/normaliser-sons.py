#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Eric STOCLET (Stoelabs) <https://stoelabs.fr>
# SPDX-License-Identifier: GPL-3.0-or-later
"""Applique un même gain à tous les sons d'un dossier pour que le plus fort culmine à -1 dBFS.

La hiérarchie des niveaux entre les sons est conservée. Étape appliquée au thème
Orbite Pulsar après sa génération par generer-sons.py (+8,6 dB).

Usage : normaliser-sons.py DOSSIER_STEREO [CRETE_DBFS]
"""
import array
import math
import sys
import wave
from pathlib import Path

dossier = Path(sys.argv[1])
cible = float(sys.argv[2]) if len(sys.argv) > 2 else -1.0
sons = {}
for p in sorted(dossier.glob("*.wav")):
    with wave.open(str(p)) as w:
        if w.getsampwidth() != 2:
            sys.exit(f"{p.name} : seuls les WAV 16 bits sont pris en charge")
        sons[p] = (w.getparams(), array.array("h", w.readframes(w.getnframes())))

crete = max(max(map(abs, a)) for _, a in sons.values())
gain = 32767 * 10 ** (cible / 20) / crete
for p, (params, a) in sons.items():
    b = array.array("h", (max(-32768, min(32767, round(x * gain))) for x in a))
    with wave.open(str(p), "wb") as w:
        w.setparams(params)
        w.writeframes(b.tobytes())
print(f"{len(sons)} sons, gain {20 * math.log10(gain):+.1f} dB, crête {cible} dBFS")
