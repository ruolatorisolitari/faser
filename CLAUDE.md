# CLAUDE.md

Guida per Claude Code in questo repository. Leggi prima `README.md` e
`catalogo.yml`.

## Regole

- Lingua: italiano per testi, documentazione e messaggi di commit.
- I testi in `testi/` sono la fonte di verità. I documenti Google sono la
  provenienza dell'importazione, non si riallineano a mano.
- Terminologia di FASER: le liste sono PNG, Eventi e Luoghi; Costo e
  Spiraglio; Manierismo, Passato, Posta in gioco, Tana.
- Le tabelle dei generatori hanno 100 voci diverse, valide in ogni
  ambientazione. Se cambi una voce, controlla gli esempi: molti citano il
  numero del tiro e la voce, anche da FASERParty e FASERQuest.
- La tabella dell'Oracolo compare due volte in `testi/faser.md` (Parte II e
  Scheda riassuntiva): cambiale insieme.
- Nessun testo o tabella di UNE, MUNE o Mythic va riprodotto. L'autore di
  MUNE è anonimo e non va nominato.
- Conserva attribuzioni e licenze, compresa quella di Hack100.
- Dopo una modifica compila il titolo:
  `md-typst-book build impaginazione/libri/faser.yml`, e guarda le pagine.
- Una voce lunga in una tabella d100 a due colonne si stringe da sola: sopra
  le 38 battute la tabella passa a due pagine.
- Il sito (`sito/`) si genera dai testi: non scrivere testo dei manuali lì. Se
  cambi un titolo di primo livello, aggiorna il menu in `sito/_quarto.yml`.
