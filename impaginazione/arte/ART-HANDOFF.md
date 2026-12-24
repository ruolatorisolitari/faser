# FASER 2.0: brief per le illustrazioni

Per chi genera o disegna le immagini. Il file basta da solo. Le immagini sono
quattro: la copertina e tre aperture, una per libro.

## Il lavoro

FASER è un emulatore di game master: serve a giocare di ruolo da soli. La
copertina attuale (`copertina/riferimento-1.2.jpg`) lo dice con una scena
sola: una persona scrive al tavolo e la finestra si apre sul mondo che
immagina. L'idea resta. L'esecuzione va rifatta.

**Da conservare:** il profilo a sinistra che guarda fuori e sorride; la
camicia di jeans petrolio sulla maglietta scura; la matita arancione sul
quaderno aperto; la stanza calda di legno e mattoni contro il cielo freddo;
il drago blu notte con l'occhio arancione; le figure incappucciate nella valle
innevata; il d20 blu e il d20 arancione; il segno a inchiostro.

**Da correggere:** la mano sinistra deforme; la figura che vola con la coda;
i draghetti confusi dietro al titolo; i numeri illeggibili sui dadi; i dadi
coperti dal logo.

## Le immagini

| # | File | Dove | Pixel finali | Genera a |
| --- | --- | --- | --- | --- |
| 1 | `copertina/fronte.png` | copertina, al vivo, a colori | 1838 x 2775 | verticale 2:3 |
| 2 | `aperture/faser.jpg` | apertura di FASER | 1420 x 1376 | quadrata 1:1 |
| 3 | `aperture/faserquest.jpg` | apertura di FASERQuest | 1420 x 1376 | quadrata 1:1 |
| 4 | `aperture/faserparty.jpg` | apertura di FASERParty | 1420 x 1376 | quadrata 1:1 |

Consegna i file grandi come escono, senza ritagli né ingrandimenti: il
ritaglio si fa qui. Dai `riferimento-1.2.jpg` al generatore come immagine di
riferimento.

### Zone libere della copertina

Percentuali dell'immagine, da sinistra e dall'alto.

- **Logo e sottotitolo:** da 38% a 94% in orizzontale, da 3% a 25% in
  verticale. Solo cielo notturno, scuro e quasi vuoto.
- **Fascia in basso:** da 86% in giù è coperta. Il tavolo continua, ma mani,
  matita e dadi stanno sopra l'84%.
- **Taglio:** niente di importante nel 4% dei bordi.

### Stile: da mettere in ogni prompt

> Modern European comic book illustration, confident black ink outlines of
> varied weight, cel shading with two or three flat tones per surface, crisp
> hard-edged shadows, no soft airbrush gradients, no photorealism. Warm
> interior palette of wood brown and brick orange against a cold outdoor
> palette of night blue, teal and pale icy cyan. The single strongest accent
> is a glowing orange. No text, no letters, no logos, no signature, no
> watermark, no border.

Non nominare artisti viventi, studi, marchi, film o giochi.

### Prompt

1. **fronte.** Vertical cover, same composition as the reference image. On the
   left, a young adult with tousled brown hair, seen in profile from the chest
   up, sits at a wooden desk in a brick-walled room at night and looks out of
   a large open window with a slight, amazed smile. Teal denim shirt with
   rolled sleeves over a dark t-shirt. The right hand holds an orange pencil
   on an open notebook with blank pages; the left hand rests flat on the page,
   with five natural fingers. Two twenty-sided dice on the desk, one deep blue
   and one glowing orange, whole and clearly visible, faces blank. The window
   fills the right two thirds. Outside, the head and neck of a colossal night
   blue dragon enter from the right edge at mid height, jaws half open, one
   glowing orange eye that looks at the person at the desk. Below, on a snowy
   ridge above a frozen river valley, two small cloaked travellers, one with a
   spear, face the dragon. The upper quarter of the window is plain dark
   starry sky with nothing in it. The snow light falls on the face and on the
   notebook.
2. **faser.** The same window seen straight on from inside the dark room, no
   people. Outside, a misty valley at night with a road that splits into
   several paths, and far lights at the end of each. On the windowsill, an open
   blank notebook and an orange pencil.
3. **faserquest.** Close view of a glowing orange twenty-sided die, faces
   blank, at the moment it bounces on a wooden desk; from the impact splinters
   of wood turn into a cloaked fighter who parries the claw of a night blue
   beast. Strong diagonal.
4. **faserparty.** The same desk from slightly above, lit by a warm lamp.
   One real chair with a teal denim shirt on its back; around the table three
   adventurers made of cold blue light sit as if they were players: a careful
   woman who points at a map, a bold man who leans forward, an old smiling
   negotiator. The map is blank.

Fai tre varianti della copertina; sceglie l'autore. Le tre aperture vanno
fatte dopo la scelta, con la copertina scelta come riferimento di stile. Devono
reggere anche in scala di grigi.

### Controlli prima della consegna

- Cinque dita per mano, matita impugnata in modo credibile.
- Dadi a venti facce veri, con le facce vuote.
- Nessun testo, numero, firma o cornice.
- Zone libere rispettate.
- Lato corto di almeno 1024 px, meglio di più.

## Inserimento

1. Salva `fronte.png` a 1838 x 2775 px in `impaginazione/arte/copertina/`.
2. `python3 impaginazione/copertine/fronte.py`.
3. Nei crediti del file libro scrivi il modello usato davvero, o il nome di
   chi ha disegnato.
