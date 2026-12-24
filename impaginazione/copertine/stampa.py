#!/usr/bin/env python3
"""Copertina di stampa per KDP: quarta, dorso e fronte in una pagina.

    python3 impaginazione/copertine/stampa.py INTERNO_STAMPA.pdf [--out FILE]

Il dorso viene dal numero di pagine dell'interno (carta bianca, interno in
bianco e nero: 0,002252 in a pagina; --carta crema: 0,0025). Prima esegui
fronte.py. Il testo della quarta è in quarta.yml. L'area del codice a barre
(2 x 1,2 in, in basso a destra della quarta) resta vuota.
"""
import argparse, json, pathlib, shutil, tempfile
import typst, yaml
from pypdf import PdfReader

QUI = pathlib.Path(__file__).resolve().parent
TEMA = QUI.parent / "temi/faser"
TYP = r"""
#let d = json("q.json")
#let (b, w, h, s) = (9pt, 432pt, 648pt, d.dorso * 1pt)
#set document(title: "FASER 2.0, copertina", author: "Roberto Bisceglie")
#let ink = rgb("#141c28"); #let gia = rgb("#ffe400")
#set page(width: 2 * (w + b) + s, height: h + 2 * b, margin: 0pt, fill: ink)
#set text(font: "Fira Sans", fill: white, lang: "it", hyphenate: false, size: 10.4pt)
#set par(justify: false, leading: 5.4pt, spacing: 9pt)
#place(top + left, dx: b + w + s, image("fronte.pdf", width: w + b, height: h + 2 * b))
// quarta
#place(top + left, dx: b + 40pt, dy: b + 40pt, block(width: w - 80pt, {
  text(font: "Passion One", weight: "bold", size: 22pt, fill: gia, d.titolo)
  v(6pt); d.apertura
  v(4pt); strong(d.introduzione); v(10pt)
  for m in d.manuali {
    block(above: 0pt, below: 14pt, grid(columns: (78pt, 1fr), column-gutter: 15pt, align: horizon,
      box(width: 78pt, height: 78pt, stroke: 1.6pt + gia, clip: true, image(m.id + ".jpg", width: 100%, height: 100%, fit: "cover")),
      { text(font: "Passion One", weight: "bold", size: 15pt, fill: gia, m.nome); v(0pt); m.testo }))
  }
  v(4pt); strong(d.chiusura)
}))
#place(top + left, dx: b + 40pt, dy: b + h - 108pt, block(width: 196pt, {
  set text(size: 8pt); set par(leading: 3.6pt, spacing: 6pt)
  emph(d.sostegno); parbreak(); strong(d.contatto)
  v(1pt); grid(columns: 2, column-gutter: 10pt, align: horizon, image("cc.svg", width: 62pt), image("lupo.png", width: 26pt))
}))
// dorso: 0,0625 in liberi per lato
#place(top + left, dx: b + w, dy: 0pt, box(width: s, height: h + 2 * b, place(center + horizon, rotate(90deg, reflow: true, {
  let a = s - 9pt
  box(width: h - 80pt, height: a, {
    place(left + horizon, image("logo.svg", height: a))
    place(right + horizon, text(font: "Passion One", size: a * 1.12, top-edge: "cap-height", bottom-edge: "baseline")[ROBERTO BISCEGLIE])
  })
}))))
#if d.guide {
  let r(x, y, ww, hh, c) = place(top + left, dx: x, dy: y, rect(width: ww, height: hh, stroke: 0.7pt + c))
  r(b, b, w, h, red); r(b + w, 0pt, s, h + 2 * b, aqua); r(b + w - 18pt - 144pt, b + h - 18pt - 86.4pt, 144pt, 86.4pt, yellow)
}
"""
ap = argparse.ArgumentParser()
ap.add_argument("interno", type=pathlib.Path)
ap.add_argument("--carta", choices=["bianca", "crema"], default="bianca")
ap.add_argument("--guide", action="store_true", help="disegna taglio, dorso e codice a barre")
ap.add_argument("--out", type=pathlib.Path, default=QUI / "faser-copertina-kdp.pdf")
a = ap.parse_args()
n = len(PdfReader(a.interno).pages)
dorso = n * {"bianca": 0.002252, "crema": 0.0025}[a.carta] * 72
with tempfile.TemporaryDirectory() as t:
    t = pathlib.Path(t)
    q = yaml.safe_load((QUI / "quarta.yml").read_text(encoding="utf-8")) | {"dorso": dorso, "guide": a.guide}
    (t / "q.json").write_text(json.dumps(q), encoding="utf-8")
    shutil.copy(QUI / "faser-stampa.pdf", t / "fronte.pdf")
    for m in q["manuali"]:
        shutil.copy(TEMA / f"assets/aperture/{m['id']}.jpg", t)
    for x, y in (("logo-giallo.svg", "logo.svg"), ("cc-by-sa.svg", "cc.svg"), ("ruolatori-solitari.png", "lupo.png")):
        shutil.copy(TEMA / "assets" / x, t / y)
    (t / "c.typ").write_text(TYP, encoding="utf-8")
    typst.compile(str(t / "c.typ"), output=str(a.out), font_paths=[str(TEMA / "fonts")], ignore_system_fonts=True)
print(f"{n} pagine, dorso {dorso / 72:.4f} in, {a.out}")
