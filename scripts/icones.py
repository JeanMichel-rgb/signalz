#!/usr/bin/env python3
"""icones.py DOSSIER : icônes de Signal avec bulle noire, fond blanc et fin contour noir.
La pastille rouge des messages non lus garde ses couleurs."""
import math
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw

ECHELLE = 4  # travail en plus grand, pour des bords lisses


def interieur(alpha, epaisseur):
    """Forme de l'icône, rétrécie de l'épaisseur du contour."""
    l, h = alpha.size
    marge = math.ceil(epaisseur) + 1
    grand = Image.new("L", ((l + 2 * marge) * ECHELLE, (h + 2 * marge) * ECHELLE))
    grand.paste(alpha.resize((l * ECHELLE, h * ECHELLE), Image.Resampling.BICUBIC),
                (marge * ECHELLE, marge * ECHELLE))
    forme = grand
    for i in range(48):
        angle = 2 * math.pi * i / 48
        forme = ImageChops.darker(forme, ImageChops.offset(
            grand, round(epaisseur * ECHELLE * math.cos(angle)),
            round(epaisseur * ECHELLE * math.sin(angle))))
    return forme.resize((l + 2 * marge, h + 2 * marge), Image.Resampling.BOX).crop(
        (marge, marge, marge + l, marge + h))


def convertir(source, cible):
    image = Image.open(source).convert("RGBA")
    rouge, vert, bleu, alpha = image.split()
    # Le rouge vaut au plus 64 dans le bleu de Signal et 255 dans le blanc : on inverse
    fond = rouge.point(lambda r: 255 - max(0, round((r - 64) * 255 / 191)))
    gris = ImageChops.multiply(fond, interieur(alpha, max(0.8, image.width / 64)))
    resultat = Image.merge("RGBA", (gris, gris, gris, alpha))

    pastille = ImageChops.subtract(rouge, bleu).point(lambda d: 255 if d > 120 else 0).getbbox()
    if pastille:
        masque = Image.new("L", (image.width * ECHELLE, image.height * ECHELLE))
        g, h, d, b = (c * ECHELLE for c in pastille)
        ImageDraw.Draw(masque).ellipse((g, h, d - 1, b - 1), fill=255)
        resultat.paste(image, (0, 0), masque.resize(image.size, Image.Resampling.BOX))
    resultat.save(cible)


dossier = Path(sys.argv[1])
images = dossier / "images"
# Même dessin et même taille que l'icône du Signal officiel
convertir(dossier / "build/icons/png/512x512.png", images / "signal-logo-desktop-linux.png")
autres = [images / "app-icon-with-error.png", *sorted((images / "tray-icons").rglob("*.png"))]
for fichier in autres:
    convertir(fichier, fichier)
print(f"{len(autres) + 1} icônes en noir et blanc")
