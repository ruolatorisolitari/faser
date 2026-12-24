#!/usr/bin/env python3
"""Converte un'esportazione Markdown di Google Docs in un sorgente del repo.

Uso: python3 strumenti/normalizza_gdocs.py ESPORTAZIONE.md testi/ID.md

Non cambia le parole del testo. Cambia solo la forma:
- titolo, sottotitolo e versione passano nel blocco YAML in testa;
- i titoli salgono di un livello (## diventa #, un capitolo);
- toglie il grassetto dai titoli, i segni dei commenti e gli escape inutili;
- la prima riga di ogni tabella diventa la sua intestazione;
- toglie le linee orizzontali (erano salti pagina) e le righe vuote doppie.
"""
import re
import sys
from pathlib import Path


def celle(riga):
    return [c.strip() for c in riga.strip().strip("|").split("|")]


def tabella(righe):
    r = [celle(x) for x in righe]
    if all(not c for c in r[0]):          # intestazione vuota di Google Docs
        testa, corpo = r[2], r[3:]
    else:
        testa, corpo = r[0], r[2:]
    testa = [re.sub(r"^\*\*(.*)\*\*$", r"\1", c) for c in testa]
    # larghezze relative delle colonne per pandoc: trattini in proporzione
    n = len(testa)
    lung = [max(len(x[i]) if i < len(x) else 0 for x in [testa] + corpo) for i in range(n)]
    lung = [min(max(l, 5), 60) for l in lung]
    out = ["| " + " | ".join(testa) + " |",
           "| " + " | ".join(":" + "-" * l for l in lung) + " |"]
    return out + ["| " + " | ".join(x) + " |" for x in corpo]


def converti(t):
    t = re.sub(r"<comment_(start|end) id=[^>]*>", "", t)
    t = re.sub(r"\\+([*\[\]+\-<>])", r"\1", t)
    righe = [re.sub(r"\s+$", "", x) for x in t.split("\n")]
    out, meta, i, testa = [], {}, 0, True
    while i < len(righe):
        r = righe[i]
        m = re.match(r"^(#+)\s+(.*)$", r)
        if m:
            liv, tit = len(m[1]), re.sub(r"^\*\*(.*)\*\*$", r"\1", m[2])
            tit = re.sub(r"^(\d+)\\\.", r"\1.", tit)
            if liv == 1:
                meta["title"] = tit
            else:
                testa = False
                out += ["", "#" * (liv - 1) + " " + tit, ""]
        elif r.startswith("|"):
            j = i
            while j < len(righe) and righe[j].startswith("|"):
                j += 1
            out += [""] + tabella(righe[i:j]) + [""]
            i = j
            continue
        elif testa and r:
            v = re.match(r"^Versione (.*)$", r)
            meta["version" if v else "subtitle"] = v[1] if v else r.strip("*")
        elif re.fullmatch(r"-{3,}", r):
            out.append("")
        elif not testa:
            out.append(re.sub(r"^( *)-   *", r"\1- ", r))
        i += 1
    corpo = "\n".join(out)
    corpo = re.sub(r"(?m)^  (- )", r"\1", corpo)
    corpo = re.sub(r"\n{3,}", "\n\n", corpo).strip()
    yaml = "\n".join(f'{k}: "{v}"' for k, v in meta.items())
    return f"---\n{yaml}\n---\n\n{corpo}\n"


if __name__ == "__main__":
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    Path(sys.argv[2]).write_text(converti(Path(sys.argv[1]).read_text(encoding="utf-8")), encoding="utf-8")
