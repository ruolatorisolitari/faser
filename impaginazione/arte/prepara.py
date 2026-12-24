#!/usr/bin/env python3
"""Prepara le aperture dei libri per il tema: ritaglio, 300 ppi, colore e grigio.

    python3 impaginazione/arte/prepara.py

Legge arte/aperture/<id>.jpg e scrive temi/faser/assets/aperture/<id>.jpg e
<id>-grigio.jpg (edizione di stampa). La finestra misura 340 x 330 pt.
"""
import pathlib
from PIL import Image, ImageOps
QUI = pathlib.Path(__file__).resolve().parent
FUORI = QUI.parent / "temi/faser/assets/aperture"
FUORI.mkdir(exist_ok=True)
for f in sorted((QUI / "aperture").glob("*.jpg")):
    im = ImageOps.fit(Image.open(f).convert("RGB"), (1417, 1375), Image.LANCZOS)
    im.save(FUORI / f"{f.stem}.jpg", quality=90, subsampling=0, dpi=(300, 300))
    # in grigio le ombre si chiudono: le apro un poco
    g = ImageOps.autocontrast(im.convert("L"), cutoff=(0.3, 0.3)).point(lambda v: round(255 * (v / 255) ** 0.82))
    g.save(FUORI / f"{f.stem}-grigio.jpg", quality=90, dpi=(300, 300))
    print(f.stem)
