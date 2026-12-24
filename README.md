# FASER

Sorgenti Markdown di **FASER**, l'emulatore di game master in italiano di
Ruolatori Solitari, e dei suoi due manuali compagni.

| Titolo | Che cos'è | Sorgente | File libro |
| --- | --- | --- | --- |
| FASER | Framework per Avventure Solitarie Emergenti di Ruolo | `testi/faser.md` | `impaginazione/libri/faser.yml` |
| FASERParty | Emulatore di giocatori per FASER | `testi/faserparty.md` | `impaginazione/libri/faserparty.yml` |
| FASERQuest | Regolamento d100 per FASER | `testi/faserquest.md` | `impaginazione/libri/faserquest.yml` |

Lo stato di ogni titolo è in [catalogo.yml](catalogo.yml).

## Struttura

- `testi/`: i sorgenti, uno per titolo. Sono la fonte di verità.
- `impaginazione/libri/`: un file libro per titolo.
- `docs/`: le pagine del sito, con il testo della versione 1.0.1 (docsify).
  `index.html`, `CNAME` e `.nojekyll` restano nella radice, da cui GitHub
  Pages pubblica il sito.
- `archivio/1.0.1/`: il testo unico e l'ODT della versione 1.0.1.
- `strumenti/normalizza_gdocs.py`: converte un'esportazione di Google Docs.

## Impaginare

```sh
pip install git+https://github.com/zeruhur/md-typst-book   # serve anche pandoc >= 3.1
md-typst-book build impaginazione/libri/faser.yml           # PDF digitale
md-typst-book build --print impaginazione/libri/faser.yml   # PDF di stampa
```

Su GitHub, "Compila i libri" crea i PDF a ogni modifica dei testi e
"Rilascio libro" li allega a una release. La veste grafica è quella neutra
di md-typst-book, in attesa di un tema dedicato.

## Licenza

Testi © 2023-2026 Roberto Bisceglie, con licenza Creative Commons
Attribuzione - Condividi allo stesso modo 4.0 Internazionale (CC BY-SA 4.0).
FASERQuest contiene testo adattato da Hack100 di Joe Carruthers, CC BY-SA
4.0. Le attribuzioni complete sono nei Riconoscimenti di ciascun titolo.
