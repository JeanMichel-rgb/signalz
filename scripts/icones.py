#!/usr/bin/env python3
"""icones.py DOSSIER : passe les icônes de Signal en noir et blanc, sauf la pastille rouge."""
import sys
from pathlib import Path

from PIL import Image


def noir_et_blanc(pixel):
    r, v, b, alpha = pixel
    # Le bleu de Signal devient noir ; 64 = part de rouge du bleu le plus clair
    blanc = max(0, (min(r, v, b) - 64) / (255 - 64))
    rouge = min(1, max(0, (r - b) / 190))
    gris = 255 * blanc
    return (min(255, round(gris + 245 * rouge)), min(255, round(gris + 67 * rouge)),
            min(255, round(gris + 54 * rouge)), alpha)


dossier = Path(sys.argv[1])
fichiers = [
    dossier / "images/signal-logo-desktop-linux.png",
    dossier / "images/app-icon-with-error.png",
    *sorted((dossier / "images/tray-icons").rglob("*.png")),
]
for fichier in fichiers:
    image = Image.open(fichier).convert("RGBA")
    pixels = image.load()
    for y in range(image.height):
        for x in range(image.width):
            pixels[x, y] = noir_et_blanc(pixels[x, y])
    image.save(fichier)
print(f"{len(fichiers)} icônes en noir et blanc")
