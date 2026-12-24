#!/usr/bin/env python3
"""Crea i file da scaricare di FASER: PDF digitale, EPUB, ODT e Markdown (SRD).

    python3 impaginazione/formati/formati.py [--out sito/scarica] [--senza-pdf]

Tutto nasce da testi/. Servono pandoc, pdftoppm (poppler) e, per il PDF,
md-typst-book. L'azione "Sito" lo esegue prima di pubblicare.
"""
import argparse, pathlib, re, shutil, subprocess, tempfile, zipfile
import yaml
from stili_odt import contenuto, stili

QUI = pathlib.Path(__file__).resolve().parent
REPO = QUI.parent.parent
LIBRO = REPO / "impaginazione/libri/faser.yml"
PARTI = [("faser", "FASER", "Un quaderno aperto sul davanzale; fuori, una strada si divide verso tre luci."),
         ("faserquest", "FASERQuest", "Un avventuriero balza da un dado e incrocia la spada con un artiglio."),
         ("faserparty", "FASERParty", "Tre compagni immaginari discutono al tavolo accanto a una sedia vuota."),
         ("appendici", "Appendici", None)]


def testo(id_):
    t = (REPO / f"testi/{id_}.md").read_text(encoding="utf-8")
    t = re.sub(r"\A---\n.*?\n---\n", "", t, flags=re.S)
    return re.sub(r"^\{\{<.*?>\}\}\n+", "", t, flags=re.M).strip()


def abbassa(t):
    return re.sub(r"^(#+ )", r"#\1", t, flags=re.M)


def esegui(*c):
    subprocess.run([str(x) for x in c], check=True)


ap = argparse.ArgumentParser()
ap.add_argument("--out", type=pathlib.Path, default=REPO / "sito/scarica")
ap.add_argument("--senza-pdf", action="store_true")
a = ap.parse_args()
fuori = a.out.resolve()
fuori.mkdir(parents=True, exist_ok=True)
m = yaml.safe_load(LIBRO.read_text(encoding="utf-8"))
versione = str(m["options"]["versione"])

# Markdown: testo puro, senza immagini né blocchi del volume
srd = [f"# {m['title']} {versione}", m["subtitle"], f"di {m['author']}", m["credits"].splitlines()[0], m["license"].strip()]
for id_, nome, _ in PARTI:
    srd += [f"# {nome}", re.sub(r"^:::.*\n", "", abbassa(testo(id_)), flags=re.M)]
(fuori / "FASER-SRD.md").write_text("\n\n".join(srd) + "\n", encoding="utf-8")

with tempfile.TemporaryDirectory() as tmp:
    tmp = pathlib.Path(tmp)
    corpo = []
    for id_, nome, alt in PARTI:
        corpo.append(f"# {nome}")
        if alt:
            shutil.copy(REPO / f"sito/assets/{id_}.jpg", tmp)
            corpo.append(f"![]({id_}.jpg){{.apertura alt=\"{alt}\" width=100%}}")
        corpo.append(abbassa(testo(id_)))
    corpo += ["## Crediti {.unnumbered}", m["credits"].strip().replace("\n", "\n\n"), m["license"].strip()]
    (tmp / "faser.md").write_text("\n\n".join(corpo) + "\n", encoding="utf-8")
    meta = {"title": f"{m['title']} {versione}", "subtitle": m["subtitle"], "author": m["author"], "lang": "it-IT",
            "date": str(m["year"]), "rights": "CC BY-SA 4.0", "publisher": "Ruolatori Solitari", "toc-title": "Indice",
            "identifier": f"https://faser.ruolatorisolitari.it/#{versione}"}
    (tmp / "meta.yml").write_text(yaml.safe_dump(meta, allow_unicode=True), encoding="utf-8")
    esegui("pdftoppm", "-r", 230, "-jpeg", "-jpegopt", "quality=85", "-singlefile", REPO / "impaginazione/copertine/faser.pdf", tmp / "copertina")
    comuni = ["pandoc", tmp / "faser.md", "--metadata-file", tmp / "meta.yml", "--resource-path", tmp,
              "-f", "markdown-implicit_figures", "--lua-filter", QUI / "formati.lua"]
    esegui(*comuni, "-t", "epub3", "--toc", "--toc-depth=2", "--split-level=2", "--css", QUI / "epub.css", "--epub-cover-image", tmp / "copertina.jpg",
           "--epub-embed-font", REPO / "impaginazione/temi/faser/fonts/PassionOne_400Regular.ttf", "-o", fuori / "FASER.epub")
    esegui(*comuni, "-t", "odt", "-o", tmp / "f.odt")

    # ODT: caratteri e colori del volume negli stili, così restano modificabili
    with zipfile.ZipFile(tmp / "f.odt") as z, zipfile.ZipFile(fuori / "FASER.odt", "w", zipfile.ZIP_DEFLATED) as w:
        for i in z.infolist():
            d = z.read(i)
            if i.filename == "styles.xml":
                d = stili(d.decode()).encode()
            elif i.filename == "content.xml":
                d = contenuto(d.decode()).encode()
            w.writestr(i, d, zipfile.ZIP_STORED if i.filename == "mimetype" else zipfile.ZIP_DEFLATED)

if not a.senza_pdf:
    esegui("md-typst-book", "build", LIBRO, "-o", fuori / "FASER.pdf")
for f in sorted(fuori.iterdir()):
    print(f"{f.name}: {f.stat().st_size / 1e6:.1f} MB")
