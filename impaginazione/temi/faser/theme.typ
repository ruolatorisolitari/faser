// Tema di FASER 2.0.
//
// Idea: la copertina mostra una stanza (legno, carta, dadi) e una finestra
// aperta su un altro mondo. All'interno la pagina è la stanza, chiara e
// ordinata; le aperture dei libri e dei capitoli sono la finestra. Il segno
// è quello del fumetto: contorni a inchiostro e ombre nette, senza sfumature.
#import "/lib/mdtb.typ": *

#let titoli = "Passion One"
#let testo = "Fira Sans"
#let stretto = "Fira Sans Cnd"

// --- Colori ---------------------------------------------------------------
#let _colore = state("faser-colore", true)
#let _libro = state("faser-libro", "faser")
#let inchiostro = rgb("#141c28")
#let notte = rgb("#1b2a3d")
#let giallo = rgb("#ffe400")
// tinta: fasce e titoli; velo: righe alterne e ombre; ogni libro ha i suoi
#let tavolozza = (
  faser: (tinta: rgb("#1f4a63"), vivo: rgb("#3f879e"), velo: rgb("#e3f1f4")),
  faserquest: (tinta: rgb("#a8430f"), vivo: rgb("#ee7a22"), velo: rgb("#fdeee0")),
  faserparty: (tinta: rgb("#5f3d28"), vivo: rgb("#a8713f"), velo: rgb("#f5ebdf")),
  appendici: (tinta: rgb("#1b2a3d"), vivo: rgb("#5b7088"), velo: rgb("#e9edf1")),
)
#let grigi = (tinta: luma(38), vivo: luma(120), velo: luma(238))
#let c(k) = if _colore.get() { tavolozza.at(_libro.get()).at(k) } else { grigi.at(k) }
#let luce() = if _colore.get() { giallo } else { white }
#let scuro() = if _colore.get() { notte } else { luma(25) }

#let nome-libro = (faser: "FASER", faserquest: "FASERQuest", faserparty: "FASERParty", appendici: "FASER")
#let horizontalrule = none

// --- Folio: il numero nell'esagono di un d20 --------------------------------
#let folio(n) = box(width: 26pt, height: 26pt, {
  place(polygon(fill: c("tinta"), (13pt, 0pt), (24.3pt, 6.5pt), (24.3pt, 19.5pt), (13pt, 26pt), (1.7pt, 19.5pt), (1.7pt, 6.5pt)))
  place(center + horizon, text(font: titoli, size: 11pt, fill: white, top-edge: "cap-height", bottom-edge: "baseline", str(n)))
})
#let piede = context {
  let p = here().page()
  // la pagina bianca prima dell'apertura di un libro resta bianca
  let pag(l) = query(l).map(x => x.location().page())
  if pag(<fine-libro>).zip(pag(<inizio-libro>)).any(((a, b)) => a < p and p < b) { return }
  let chs = query(heading.where(level: 1)).filter(h => h.location().page() <= p)
  let cap = if chs.len() > 0 { chs.last().body } else { [] }
  set text(font: stretto, size: 8pt, fill: c("tinta"))
  let f = folio(counter(page).get().first())
  let r(x) = align(horizon, x)
  if calc.even(p) { grid(columns: (26pt, 1fr), gutter: 7pt, f, r(strong(nome-libro.at(_libro.get())))) }
  else { grid(columns: (1fr, 26pt), gutter: 7pt, align(right + horizon, cap), f) }
}

// Titolo di un libro nei segnalibri e nel sommario, senza stampa sulla pagina.
#let _segna(t) = { show heading: none; heading(level: 1, outlined: false, bookmarked: true, t) }
// Le appendici tornano ai colori di FASER.
#let appendici = { pagebreak(weak: true); _libro.update("appendici"); _segna("Appendici") }

// --- Aperture ---------------------------------------------------------------
// Apertura di un libro: pagina intera al vivo. `arte`: immagine a tutta
// finestra (percorso dalla radice della compilazione), o niente.
#let libro(id, titolo, motto, testo-breve, arte: none) = {
  [#metadata(none) <fine-libro>]
  pagebreak(weak: true, to: "odd")
  [#metadata(none) <inizio-libro>]
  _libro.update(id)
  _segna(titolo)
  page(header: none, footer: none, margin: 0pt, context {
    let m = meta.get()
    let (tw, th) = m.trim
    let b = m.bleed
    let (x0, y0) = trim-origin()
    place(top + left, rect(width: 100%, height: 100%, fill: c("tinta")))
    // la finestra: telaio a inchiostro, montante a sinistra
    let (fx, fy, fw, fh) = (x0 + 46pt, y0 + 46pt, tw - 92pt, 330pt)
    place(top + left, dx: fx + 6pt, dy: fy + 6pt, rect(width: fw, height: fh, fill: inchiostro))
    place(top + left, dx: fx, dy: fy, block(width: fw, height: fh, fill: c("vivo"), stroke: 3.5pt + inchiostro, clip: true,
      if arte != none { image(arte, width: 100%, height: 100%, fit: "cover") } else {
        place(polygon(fill: c("velo").transparentize(72%), (0pt, 0pt), (fw * 0.5, 0pt), (fw * 0.12, fh), (0pt, fh)))
        place(polygon(fill: c("velo").transparentize(82%), (fw * 0.6, 0pt), (fw * 0.78, 0pt), (fw * 0.4, fh), (fw * 0.22, fh)))
        place(center + horizon, text(font: stretto, size: 8.5pt, fill: white)[illustrazione])
      }))
    let logo = if _colore.get() { "giallo" } else { "bianco" }
    place(top + left, dx: x0 + 44pt, dy: y0 + 404pt, {
      if id == "faser" { image("assets/logo-" + logo + ".svg", height: 74pt) } else {
        let coda = titolo.slice(5)
        stack(dir: ltr, spacing: 5pt, image("assets/logo-base-" + logo + ".svg", height: 58pt),
          box(height: 58pt, align(bottom, box(inset: (bottom: 6pt), {
            let z(f) = text(font: titoli, weight: "bold", size: 51pt, fill: f, top-edge: "cap-height", bottom-edge: "baseline", upper(coda))
            place(dx: 2.2pt, dy: 2.2pt, z(inchiostro)); z(luce())
          }))))
      }
    })
    place(top + left, dx: x0 + 46pt, dy: y0 + 494pt, block(width: tw - 92pt, {
      set text(fill: white); set par(justify: false, leading: 5pt, spacing: 7pt)
      text(font: testo, weight: 700, size: 12.5pt, motto); parbreak()
      text(font: testo, size: 10pt, testo-breve)
    }))
  })
}

#let _fascia(it) = context {
  let m = meta.get(); let o = m.options
  let (tw, th) = m.trim
  let (x0, y0) = trim-origin()
  let h = o.fascia
  let mg = o.margini
  let sx = if calc.odd(here().page()) { mg.inside } else { mg.outside }
  place(top + left, dx: -(sx + if calc.odd(here().page()) { 0pt } else { m.bleed }), dy: -(mg.top + m.bleed), {
    place(rect(width: tw + m.bleed, height: h + m.bleed, fill: c("tinta")))
    place(dy: h + m.bleed, rect(width: tw + m.bleed, height: 3.5pt, fill: inchiostro))
    // la luce della finestra
    place(polygon(fill: white.transparentize(91%), (tw * 0.56, 0pt), (tw * 0.74, 0pt), (tw * 0.6, h + m.bleed), (tw * 0.42, h + m.bleed)))
    place(polygon(fill: white.transparentize(93%), (tw * 0.79, 0pt), (tw * 0.85, 0pt), (tw * 0.71, h + m.bleed), (tw * 0.65, h + m.bleed)))
  })
  let corpo(f) = block(width: tw - mg.inside - mg.outside, par(justify: false, leading: 7pt,
    text(font: titoli, weight: "bold", size: 32pt, fill: f, hyphenate: false, top-edge: "cap-height", bottom-edge: "baseline", it.body)))
  let alto = measure(corpo(white)).height
  let y = h - mg.top - alto - 16pt
  place(top + left, dx: 2pt, dy: y + 2pt, corpo(inchiostro))
  place(top + left, dy: y, corpo(luce()))
}

// --- Tabelle ------------------------------------------------------------------
#let _testa(x) = text(font: titoli, size: 10.5pt, fill: white, tracking: 0.02em, x)

// Tabella comune: testata piena, righe alterne, contorno a inchiostro.
#let tabella(cols, testa, righe, intera: true) = context block(above: 10pt, below: 12pt, breakable: not intera, width: 100%, {
  let (tinta, velo) = (c("tinta"), c("velo")) // le funzioni di fill sono fuori dal contesto
  set text(font: stretto, size: 9.2pt, hyphenate: false)
  set par(justify: false, leading: 3.6pt)
  table(columns: cols, inset: (x: 6pt, y: 4pt), align: left + horizon,
    stroke: none, fill: (x, y) => if y == 0 { tinta } else if calc.even(y) { velo },
    table.header(..testa.map(_testa)), ..righe,
    table.hline(stroke: 1.4pt + inchiostro))
})

// L'Oracolo: i sei risultati vanno dalla notte (No, e) alla luce (Sì, e).
#let oracolo(testa, righe) = context block(above: 10pt, below: 14pt, breakable: false, width: 100%, {
  let col = _colore.get()
  let toni = if col { (rgb("#1b2a3d"), rgb("#1f4a63"), rgb("#3f879e"), rgb("#bfe3ea"), rgb("#ffef7a"), giallo) } else { (luma(20), luma(70), luma(125), luma(195), luma(225), white) }
  let su = (white, white, white, inchiostro, inchiostro, inchiostro)
  set text(font: stretto, size: 9.4pt)
  set par(justify: false)
  table(columns: (84pt,) + (1fr,) * 6, inset: (x: 5pt, y: 6pt), align: (x, y) => if x == 0 { left + horizon } else { center + horizon },
    stroke: (x, y) => (paint: inchiostro, thickness: 0.8pt),
    fill: (x, y) => if y == 0 { if x == 0 { inchiostro } else { toni.at(x - 1) } } else if x > 0 { toni.at(x - 1).transparentize(if x < 4 { 82% } else { 62% }) },
    ..testa.enumerate().map(((i, t)) => text(font: titoli, size: 11pt, fill: if i == 0 { white } else { su.at(i - 1) }, t)),
    ..righe.enumerate().map(((i, t)) => if calc.rem(i, 7) == 0 { strong(t) } else { t }))
})

// Tabella d100 su una pagina intera: titolo, descrizione e le 100 voci in due
// colonne. Voci lunghe: una colonna sola, 50 voci a pagina.
#let _d100(voci, corpo, riga: 9.55pt) = layout(z => context {
  set text(font: stretto, size: corpo, hyphenate: false, top-edge: "ascender", bottom-edge: "descender")
  set par(justify: false)
  let posto = z.width - 26pt
  // una voce troppo larga si stringe, non va a capo
  let entra(v) = { let w = measure(text(font: stretto, size: corpo, v)).width; if w > posto { text(size: corpo * (posto / w), v) } else { v } }
  block(width: 100%, stroke: (top: 1.4pt + inchiostro, bottom: 1.4pt + inchiostro), above: 0pt, below: 0pt,
    stack(..voci.enumerate().map(((i, v)) => block(width: 100%, height: riga, above: 0pt, below: 0pt,
      fill: if calc.even(calc.quo(i, 5)) { c("velo") },
      inset: (x: 4pt), align(left + horizon, {
        box(width: 17pt, text(font: titoli, size: corpo + 0.8pt, fill: c("tinta"), v.at(0))); entra(v.at(1))
      })))))
})
#let tavola(titolo, intro, voci, lunga: false, segue: none, gruppo: none) = {
  pagebreak(weak: true)
  // il titolo del generatore toglie spazio: righe un po' più strette
  let riga = if gruppo != none { 9.05pt } else { 9.55pt }
  if gruppo != none { gruppo }
  titolo
  if intro != none { block(above: 7pt, below: 9pt, intro) }
  if lunga {
    _d100(voci.slice(0, 50), 8.6pt, riga: riga)
    pagebreak()
    block(above: 0pt, below: 9pt, context text(font: titoli, size: 14pt, fill: c("tinta"), [#segue, da 51 a 00]))
    _d100(voci.slice(50), 8.6pt)
  } else {
    grid(columns: (1fr, 1fr), column-gutter: 14pt, _d100(voci.slice(0, 50), 8.4pt, riga: riga), _d100(voci.slice(50), 8.4pt, riga: riga))
  }
}

// Il paragrafo che introduce una tabella resta con la tabella.
#let lega(x) = block(sticky: true, above: 9pt, below: 9pt, x)

// Scheda delle liste, da fotocopiare: cinque caselle per il contatore.
#let scheda-liste(n) = context block(above: 6pt, below: 10pt, width: 100%, {
  let tinta = c("tinta")
  let caselle = stack(dir: ltr, spacing: 3pt, ..range(5).map(_ => rect(width: 8pt, height: 8pt, stroke: 0.9pt + inchiostro)))
  table(columns: (20pt, 1fr, 1fr, 62pt, 1fr), rows: (19pt,) + (36.5pt,) * n, inset: 4pt, align: center + horizon,
    stroke: 0.8pt + inchiostro, fill: (x, y) => if y == 0 { tinta },
    ..([N.], [PNG], [Eventi], [Contatore], [Luoghi]).map(_testa),
    ..range(n).map(i => (text(font: titoli, size: 12pt, fill: tinta, str(i + 1)), [], [], caselle, [])).flatten())
})

// Esempio: una vignetta, contorno a inchiostro e ombra netta.
#let vignetta(corpo) = context block(above: 23pt, below: 16pt, breakable: true, width: 100% - 4pt, {
  block(width: 100%, inset: (x: 11pt, top: 15pt, bottom: 10pt), fill: white, stroke: (left: 1.6pt + inchiostro, top: 1.6pt + inchiostro, right: 4pt + inchiostro, bottom: 4pt + inchiostro), {
    place(top + left, dx: -2pt, dy: -24pt, box(fill: luce(), stroke: 1.6pt + inchiostro, inset: (x: 7pt, y: 4pt),
      text(font: titoli, size: 11pt, fill: inchiostro, top-edge: "cap-height", bottom-edge: "baseline")[ESEMPIO]))
    corpo
  })
})

// --- Pagine iniziali -----------------------------------------------------------
#let frontespizio(m) = page(header: none, footer: none, margin: 0pt, context {
  let (tw, th) = m.trim
  let (x0, y0) = trim-origin()
  let al(x, y, w, b) = place(top + left, dx: x0 + x, dy: y0 + y, block(width: w, b))
  al(46pt, 150pt, tw - 92pt, image("assets/logo-inchiostro.svg", width: 100%))
  al(48pt, 298pt, 225pt, { set par(justify: false, leading: 6pt); text(font: testo, weight: 700, size: 15pt, fill: inchiostro, m.subtitle) })
  al(48pt, 352pt, tw - 92pt, { set text(font: testo, size: 11pt); [Con *FASERQuest* e *FASERParty*] })
  al(48pt, th - 122pt, 200pt, { set text(font: testo, size: 11pt); strong(m.author); linebreak(); [Versione #m.options.versione] })
  al(tw - 108pt, th - 128pt, 62pt, { set align(center); image("assets/ruolatori-solitari.png", width: 48pt); v(-5pt); text(font: stretto, weight: 700, size: 8pt)[Ruolatori Solitari] })
})
#let sommario(m) = page(header: none, footer: none, context {
  block(below: 16pt, text(font: titoli, weight: "bold", size: 26pt, fill: scuro())[Sommario])
  // libri e capitoli; i libri sono i titoli segnati da _segna
  let voci = query(heading.where(level: 1))
  let col = ("FASER": "faser", "FASERQuest": "faserquest", "FASERParty": "faserparty", "Appendici": "appendici")
  let ult = "faser"
  set par(spacing: 0pt, justify: false)
  for h in voci {
    let n = counter(page).at(h.location()).first()
    if not h.outlined {
      ult = col.at(if type(h.body) == str { h.body } else { h.body.text })
      block(above: 11pt, below: 5pt, link(h.location(), text(font: titoli, weight: "bold", size: 14pt,
        fill: if _colore.get() { tavolozza.at(ult).tinta } else { black }, h.body)))
    } else {
      block(above: 0pt, below: 4.6pt, link(h.location(), text(size: 9.6pt, [#h.body #box(width: 1fr, inset: (x: 3pt), repeat(gap: 2pt)[.]) #n])))
    }
  }
  place(bottom + left, block(width: 92%, {
    set text(font: stretto, size: 8pt); set par(justify: false, spacing: 5pt, leading: 3.4pt)
    [*#m.full_title #m.options.versione*, © #m.year #m.author]
    if m.credits != none { parbreak(); m.credits }
    if m.license != none { parbreak(); m.license }
    v(3pt); image("assets/cc-by-sa.svg", width: 62pt)
  }))
})

// --- Libro ----------------------------------------------------------------------
#let book(m, body) = {
  setup(m)
  let o = m.options
  _colore.update(o.colore and (m.edition == "digital" or o.stampa_a_colori))
  let (tw, th) = m.trim
  let b = m.bleed
  let g = o.margini
  set document(title: m.full_title, author: if m.author != none { m.author } else { () })
  set page(width: tw + b, height: th + 2 * b,
    margin: (inside: g.inside, outside: g.outside + b, top: g.top + b, bottom: g.bottom + b),
    footer-descent: 10pt, footer: piede)
  set text(font: testo, size: o.corpo, lang: m.lang, hyphenate: false, fill: inchiostro)
  set par(justify: false, leading: o.interlinea, spacing: o.spazio_paragrafi)
  set list(marker: context box(width: 5pt, height: 5pt, baseline: -1.2pt, polygon(fill: c("vivo"), (2.5pt, 0pt), (5pt, 2.5pt), (2.5pt, 5pt), (0pt, 2.5pt))), indent: 2pt, body-indent: 6pt, spacing: 4.9pt)
  set enum(indent: 0pt, body-indent: 6pt, spacing: 4.9pt, numbering: n => context text(font: titoli, size: 11.5pt, fill: c("tinta"), str(n)))
  show heading: set text(hyphenate: false)
  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    _fascia(it)
    v(o.fascia - g.top + 20pt)
  }
  show heading.where(level: 2): it => context block(above: 15pt, below: 7pt, sticky: true, width: 100%, {
    set par(leading: 3pt)
    text(font: titoli, weight: "bold", size: 18.5pt, fill: c("tinta"), it.body)
  })
  show heading.where(level: 3): it => block(above: 13pt, below: 6pt, sticky: true,
    text(font: titoli, weight: "regular", size: 14pt, fill: inchiostro, it.body))
  show outline.entry.where(level: 1): set text(weight: 700)
  show image: it => fit-image(it)
  if o.frontespizio { frontespizio(m) }
  if o.sommario { sommario(m) }
  body
}
