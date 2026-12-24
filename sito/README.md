# Sito di FASER

Sito Quarto per faser.ruolatorisolitari.it, sul modello
[zeruhur/quarto_website](https://github.com/zeruhur/quarto_website).

- I testi non si scrivono qui: `prepara.py` genera le pagine da `../testi/` a
  ogni compilazione. Se aggiungi o rinomini un titolo di primo livello,
  aggiorna il menu in `_quarto.yml`; la compilazione si ferma se non coincide.
- `index.qmd`: la pagina iniziale.
- `assets/custom.scss` e `assets/scuro.scss`: il trade dress, chiaro e scuro.
- `_extensions/faser.lua`: tabelle d100, Oracolo, esempi.

```sh
quarto preview sito     # anteprima, Quarto 1.6
quarto render sito      # risultato in sito/_site/
```

A ogni modifica su `main`, l'azione "Sito" pubblica nel ramo `gh-pages`.
In Settings > Pages la sorgente deve essere `gh-pages`, cartella `/ (root)`.
