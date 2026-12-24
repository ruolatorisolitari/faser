#!/usr/bin/env python3
"""Copertina di FASER 2.0, prima pagina, dall'illustrazione.

    python3 impaginazione/copertine/fronte.py [--arte FILE] [--out DIR]

Illustrazione: impaginazione/arte/copertina/fronte.png, 1838 x 2775 px (6 x 9 in
con abbondanza sopra, sotto e a destra, 300 ppi). Logo, testi e fascia sono
vettoriali. Scrive:
- faser.pdf          6 x 9 in, per l'edizione digitale
- faser-stampa.pdf   con abbondanza, pannello per la copertina di stampa
"""
import argparse, pathlib, shutil, tempfile
import typst
from PIL import Image

QUI = pathlib.Path(__file__).resolve().parent
TEMA = QUI.parent / "temi/faser"
TYP = r"""
#let b = BLEED * 1pt
#set document(title: "FASER 2.0", author: "Roberto Bisceglie")
#set page(width: 432pt + b, height: 648pt + 2 * b, margin: 0pt, fill: rgb("#141c28"))
#set text(font: "Fira Sans", top-edge: "cap-height", bottom-edge: "baseline")
#set par(justify: false)
#let ink = rgb("#141c28"); #let gia = rgb("#ffe400")
#let at(x, y, c) = place(top + left, dx: x * 1pt, dy: y * 1pt + b, c)
#place(top + left, dy: b - 9pt, image("arte.jpg", width: 441pt, height: 666pt))
#let tit(f) = { set text(fill: f, weight: 700, size: 13.4pt); set par(leading: 6pt); [Framework per Avventure\ Solitarie Emergenti di Ruolo] }
#at(171, 26, image("logo-giallo.svg", width: 236pt))
#for (dx, dy) in ((1.4, 1.4), (-0.7, 0), (0.7, 0), (0, -0.7), (0, 0.7)) { at(176 + dx, 122 + dy, tit(ink)) }
#at(176, 122, tit(white))
#at(0, 570, rect(width: 441pt, height: 87pt + b, fill: ink))
#at(0, 566, rect(width: 441pt, height: 4pt, fill: gia))
#at(30, 587, { set text(fill: white, size: 13pt); set par(leading: 7pt)
  text(font: "Passion One", weight: "bold", size: 21pt, fill: gia)[VERSIONE 2.0]; linebreak()
  [Con *FASERQuest* e *FASERParty*] })
#at(264, 589, { set text(fill: white, size: 10.5pt); block(width: 88pt, align(right, { set par(leading: 5pt); [a cura di\ *Roberto Bisceglie*] })) })
#at(364, 581, image("lupo.png", width: 40pt))
#at(349, 625, block(width: 70pt, align(center, text(fill: white, weight: 700, size: 7.2pt)[Ruolatori Solitari])))
"""
ap = argparse.ArgumentParser()
ap.add_argument("--arte", type=pathlib.Path, default=QUI.parent / "arte/copertina/fronte.png")
ap.add_argument("--out", type=pathlib.Path, default=QUI)
a = ap.parse_args()
with tempfile.TemporaryDirectory() as t:
    t = pathlib.Path(t)
    Image.open(a.arte).convert("RGB").save(t / "arte.jpg", quality=95, subsampling=0, dpi=(300, 300))
    shutil.copy(TEMA / "assets/logo-giallo.svg", t)
    shutil.copy(TEMA / "assets/ruolatori-solitari.png", t / "lupo.png")
    for nome, bl in (("faser.pdf", 0), ("faser-stampa.pdf", 9)):
        (t / "f.typ").write_text(TYP.replace("BLEED", str(bl)), encoding="utf-8")
        typst.compile(str(t / "f.typ"), output=str(a.out / nome), font_paths=[str(TEMA / "fonts")], ignore_system_fonts=True)
        print("scritto", a.out / nome)
