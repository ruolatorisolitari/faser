#!/usr/bin/env python3
"""Genera le pagine del sito dai testi in testi/. Quarto lo esegue prima di
ogni compilazione (pre-render in _quarto.yml).

Ogni titolo di primo livello diventa una pagina in sito/manuali/<manuale>/.
La Parte IV di FASER, molto lunga, si divide in una pagina per generatore.
Le pagine generate non stanno nel repo: si cambiano solo i testi.
"""
import pathlib, re, shutil, sys, unicodedata

QUI = pathlib.Path(__file__).resolve().parent
TESTI, FUORI = QUI.parent / "testi", QUI / "manuali"
MANUALI = {"faser": "FASER", "faserquest": "FASERQuest", "faserparty": "FASERParty", "appendici": "Appendici"}


def slug(t):
    t = unicodedata.normalize("NFKD", t.replace("'", "-").replace("’", "-")).encode("ascii", "ignore").decode()
    return re.sub(r"[^a-z0-9]+", "-", t.lower()).strip("-")


def dividi(t, livello):
    """[(titolo, corpo)]; il primo elemento ha titolo None (testo iniziale)."""
    p = re.split(rf"^{'#' * livello} (.+)$", t, flags=re.M)
    return [(None, p[0])] + list(zip(p[1::2], p[2::2]))


pagine = []
if FUORI.exists():
    shutil.rmtree(FUORI)
for id_, nome in MANUALI.items():
    t = (TESTI / f"{id_}.md").read_text(encoding="utf-8")
    t = re.sub(r"\A---\n.*?\n---\n", "", t, flags=re.S)
    t = t.replace("{{< pagebreak >}}\n", "")
    capitoli = []
    for titolo, corpo in dividi(t, 1)[1:]:
        if titolo.startswith("Parte IV"):
            intro, *gen = dividi(corpo, 2)
            for i, (tt, cc) in enumerate(gen):
                capitoli.append((tt, (intro[1] if i == 0 else "") + cc, 2))
        else:
            capitoli.append((titolo, corpo, 1))
    (FUORI / id_).mkdir(parents=True)
    for titolo, corpo, liv in capitoli:
        # il titolo passa nel frontespizio della pagina: i sottotitoli partono da ##
        if liv == 2:
            corpo = re.sub(r"^##(#+ )", r"#\1", corpo, flags=re.M)
        s = slug(re.sub(r"^Parte [IV]+: ", "", titolo))
        f = FUORI / id_ / f"{s}.md"
        f.write_text(f'---\ntitle: "{titolo}"\npagetitle: "{titolo} | {nome}"\nbody-classes: "m-{id_}"\n---\n\n{corpo.strip()}\n', encoding="utf-8")
        pagine.append(f.relative_to(QUI).as_posix())

# Il menu è scritto a mano in _quarto.yml: controllo che sia completo.
menu = set(re.findall(r"manuali/[\w/-]+\.md", (QUI / "_quarto.yml").read_text(encoding="utf-8")))
if menu != set(pagine):
    sys.exit(f"Il menu in _quarto.yml non corrisponde alle pagine.\n  mancano: {sorted(set(pagine) - menu)}\n  di troppo: {sorted(menu - set(pagine))}")
print(f"{len(pagine)} pagine generate dai testi")
