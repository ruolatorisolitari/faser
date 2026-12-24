# FASER

Sorgenti Markdown di **FASER 2.0**, l'emulatore di game master in italiano di
Ruolatori Solitari. Un volume solo con tre manuali:

| Manuale | Che cos'è | Sorgente |
| --- | --- | --- |
| FASER | Framework per Avventure Solitarie Emergenti di Ruolo | `testi/faser.md` |
| FASERQuest | Regolamento d100 per FASER | `testi/faserquest.md` |
| FASERParty | Emulatore di giocatori per FASER | `testi/faserparty.md` |

Novità, riconoscimenti e licenza sono in `testi/appendici.md`.

Lo stato di ogni titolo è in [catalogo.yml](catalogo.yml).

## Struttura

- `testi/`: i sorgenti, uno per titolo. Sono la fonte di verità.
- `impaginazione/libri/faser.yml`: il file libro del volume.
- `impaginazione/TRADE-DRESS.md`: la veste grafica; il tema è in `impaginazione/temi/faser/`.
- `impaginazione/arte/ART-HANDOFF.md`: brief per le illustrazioni, generate con
  Seedream 5.5. `arte/prepara.py` le porta nel tema, a colori e in grigio.
- `impaginazione/copertine/`: `fronte.py` compone il fronte, `stampa.py` la
  copertina KDP completa (dorso calcolato dalle pagine), `quarta.yml` il testo
  della quarta.
- `sito/`: il sito Quarto, generato da `testi/` (vedi `sito/README.md`).
- `docs/`: le pagine del vecchio sito, con il testo della versione 1.0.1 (docsify).
  `index.html`, `CNAME` e `.nojekyll` restano nella radice, da cui GitHub
  Pages lo pubblica. Si eliminano quando Pages passa a `gh-pages`.
- `archivio/1.0.1/`: il testo unico e l'ODT della versione 1.0.1.
- `strumenti/normalizza_gdocs.py`: converte un'esportazione di Google Docs.

## Impaginare

```sh
pip install git+https://github.com/zeruhur/md-typst-book   # serve anche pandoc >= 3.1
md-typst-book build impaginazione/libri/faser.yml           # PDF digitale, a colori
md-typst-book build --print impaginazione/libri/faser.yml   # PDF di stampa, in grigio
```

Su GitHub, "Compila i libri" crea i PDF a ogni modifica dei testi e
"Rilascio libro" li allega a una release.

## Licenza

Testi © 2023-2026 Roberto Bisceglie, con licenza Creative Commons
Attribuzione - Condividi allo stesso modo 4.0 Internazionale (CC BY-SA 4.0).
FASERQuest contiene testo adattato da Hack100 di Joe Carruthers, CC BY-SA
4.0. Le attribuzioni complete sono nei Riconoscimenti di ciascun titolo.
