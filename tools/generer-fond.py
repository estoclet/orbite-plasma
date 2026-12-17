#!/usr/bin/env python3
# SPDX-FileCopyrightText: 2026 Eric STOCLET (Stoelabs) <https://stoelabs.fr>
# SPDX-License-Identifier: GPL-3.0-or-later
"""Génère le fond d'écran « Orbite Nébuleuse » : nébuleuse violette, étoiles et halo de planète.

Entièrement procédural (aucune image externe). Résultat identique à chaque exécution.
Usage : generer-fond.py SORTIE.jpg [LARGEUR HAUTEUR]   (nécessite numpy et Pillow)
"""
import sys

import numpy as np
from PIL import Image, ImageFilter

sortie = sys.argv[1]
L, H = (int(sys.argv[2]), int(sys.argv[3])) if len(sys.argv) > 3 else (3840, 2160)
rng = np.random.default_rng(1977)


def bruit(echelle_min=3, octaves=7):
    """Bruit fractal : somme d'octaves de bruit lissé, normalisée entre 0 et 1."""
    total = np.zeros((H, L))
    amplitude, poids = 1.0, 0.0
    for o in range(octaves):
        n = echelle_min * 2 ** o
        grille = rng.random((max(2, n * H // L + 2), n + 2))
        couche = Image.fromarray((grille * 255).astype(np.uint8)).resize((L, H), Image.BICUBIC)
        total += amplitude * np.asarray(couche, float) / 255
        poids += amplitude
        amplitude *= 0.55
    total /= poids
    return (total - total.min()) / (np.ptp(total) + 1e-9)


y, x = np.mgrid[0:H, 0:L] / H
fond = np.array([16, 11, 27], float)

# Nébuleuse : deux nuages colorés, une bande diagonale et des filaments sombres.
n1, n2, poussiere = bruit(), bruit(2, 6), bruit(5, 6)
bande = np.exp(-(((y - 0.62) - 0.45 * (x - L / H / 2) * 0.6) ** 2) / 0.09)
nuage_violet = np.clip(n1 * 1.6 - 0.55, 0, 1) ** 1.6 * bande
nuage_rose = np.clip(n2 * 1.7 - 0.75, 0, 1) ** 1.8 * bande
sombre = np.clip(poussiere * 1.8 - 0.9, 0, 1)
img = (fond
       + nuage_violet[..., None] * np.array([140, 70, 215])
       + nuage_rose[..., None] * np.array([250, 120, 215])
       - sombre[..., None] * np.array([30, 25, 40]) * bande[..., None])

# Halo de planète en bas à droite, avec un fin croissant lumineux.
cx, cy, r = L / H * 0.86, 1.32, 0.62
d = np.hypot(x - cx, y - cy)
planete = d < r
img[planete] = img[planete] * 0.18 + np.array([10, 7, 20])
croissant = np.exp(-((d - r) / 0.006) ** 2) * np.clip((cy - y) * 2.2, 0, 1)
halo = np.exp(-np.clip(d - r, 0, None) / 0.09) * (d >= r)
img += croissant[..., None] * np.array([231, 161, 254]) + halo[..., None] * np.array([70, 30, 110])

# Étoiles : beaucoup de petites, quelques brillantes avec un léger flou.
etoiles = np.zeros((H, L))
nb = int(L * H / 900)
ex, ey = rng.integers(0, L, nb), rng.integers(0, H, nb)
etoiles[ey, ex] = rng.random(nb) ** 3.5 * 255
calque = Image.fromarray(np.clip(etoiles, 0, 255).astype(np.uint8))
etoiles = np.maximum(etoiles, np.asarray(calque.filter(ImageFilter.GaussianBlur(1.4)), float) * 3)
etoiles[planete] = 0
img += etoiles[..., None] * np.array([1.0, 0.95, 1.0])

# Vignettage léger, puis grain pour éviter les bandes de dégradé.
vignette = 1 - 0.35 * np.clip(np.hypot(x / (L / H) - 0.5, y - 0.5) * 1.4, 0, 1) ** 2
img = img * vignette[..., None] + rng.normal(0, 1.2, img.shape)
Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)).save(sortie, quality=92, optimize=True)
print(f"{sortie} : {L}×{H}")
