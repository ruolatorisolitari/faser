#!/usr/bin/env python3
"""Compone campione.md con capitoli e tabelle veri, per valutare il tema."""
import re, pathlib
R = pathlib.Path(__file__).resolve().parents[2]
def sez(f, *titoli):
    L = (R / 'testi' / f'{f}.md').read_text(encoding='utf-8').split('\n'); out = []
    for t in titoli:
        i = L.index(t); n = len(t) - len(t.lstrip('#'))
        j = next((k for k in range(i + 1, len(L)) if re.match(r'#{1,%d} ' % n, L[k])), len(L))
        out += L[i:j]
    return '\n'.join(out)
def testa(f, t):   # solo l'inizio di un capitolo, fino alla prima sezione
    s = sez(f, t); return re.split(r'\n## ', s)[0]
def libro(i, t, m, b): return f'::: {{.libro id_libro="{i}" titolo="{t}" motto="{m}"}}\n{b}\n:::\n'
out = [
 libro('faser', 'FASER', 'Framework per Avventure Solitarie Emergenti di Ruolo', "L'emulatore di game master: l'Oracolo, le tecniche, i generatori."),
 testa('faser', "# Parte II: L'Oracolo"), sez('faser', '## Porre domande chiuse', '## Complicazione', '### Azione', '### Segreti'),
 libro('faserquest', 'FASERQuest', 'Regolamento d100 per FASER', "Un regolamento leggero che parla la stessa lingua dell'Oracolo."),
 testa('faserquest', '# Combattimento'), sez('faserquest', '## Attacchi', '## Danno', '## Armi', '## Usare un Potere', '## Esempi di effetti'),
 libro('faserparty', 'FASERParty', 'Emulatore di giocatori per FASER', 'Compagni che accettano, discutono e fanno di testa loro.'),
 sez('faserparty', '# Il profilo del compagno'), sez('faserparty', '# Accordo'),
]
(R / 'impaginazione/campione/campione.md').write_text('---\ntitle: FASER\n---\n\n' + '\n\n'.join(out) + '\n', encoding='utf-8')
