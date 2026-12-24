"""Stili dell'ODT: caratteri, colori e pagina del volume al posto di quelli di pandoc."""
import re

PET, INK = "#1f4a63", "#141c28"


def _p(nome, titolo, padre, para, testo="", extra=""):
    return (f'<style:style style:name="{nome}" style:display-name="{titolo}" style:family="paragraph" '
            f'style:parent-style-name="{padre}" {extra}><style:paragraph-properties {para}/>'
            f'<style:text-properties {testo}/></style:style>')


def _titolo(n, dim, sopra, sotto, extra=""):
    return _p(f"Heading_20_{n}", f"Heading {n}", "Heading",
              f'fo:margin-top="{sopra}" fo:margin-bottom="{sotto}" fo:keep-with-next="always" {extra}',
              f'style:font-name="Passion One" fo:font-size="{dim}" fo:font-weight="normal" fo:font-style="normal" fo:color="{PET}"',
              f'style:next-style-name="Text_20_body" style:default-outline-level="{n}" style:class="text"')


STILI = {
    "Heading_20_1": _titolo(1, "32pt", "0cm", "0.4cm", 'fo:break-before="page"'),
    "Heading_20_2": _titolo(2, "22pt", "0.9cm", "0.25cm"),
    "Heading_20_3": _titolo(3, "16pt", "0.6cm", "0.15cm"),
    "Heading_20_4": _titolo(4, "13pt", "0.4cm", "0.1cm"),
    "Text_20_body": _p("Text_20_body", "Text body", "Standard", 'fo:margin-top="0cm" fo:margin-bottom="0.22cm" fo:line-height="125%"', extra='style:class="text"'),
    "Title": _p("Title", "Title", "Standard", 'fo:margin-top="5cm" fo:margin-bottom="0.3cm" fo:text-align="center"', f'style:font-name="Passion One" fo:font-size="54pt" fo:color="{PET}"'),
    "Subtitle": _p("Subtitle", "Subtitle", "Standard", 'fo:margin-bottom="1cm" fo:text-align="center"', 'fo:font-size="14pt"'),
    "Table_20_Contents": _p("Table_20_Contents", "Table Contents", "Standard", 'fo:margin-left="0.08cm" fo:margin-right="0.08cm" fo:margin-top="0.02cm" fo:margin-bottom="0.02cm"', 'fo:font-size="9.5pt"'),
    "Table_20_Heading": _p("Table_20_Heading", "Table Heading", "Table_20_Contents", 'fo:text-align="start" fo:background-color="transparent" fo:keep-with-next="always"', f'fo:font-weight="bold" fo:color="{PET}"'),
}
ESEMPIO = _p("Esempio", "Esempio", "Text_20_body",
             f'fo:margin-left="0.4cm" fo:margin-right="0.2cm" fo:margin-top="0.3cm" fo:margin-bottom="0.4cm" fo:padding="0.25cm" fo:background-color="#eef3f6" fo:border-left="3pt solid {PET}" fo:border-right="none" fo:border-top="none" fo:border-bottom="none"')


def stili(s):
    for nome, nuovo in STILI.items():
        s = re.sub(rf'<style:style style:name="{nome}"[^>]*?(?:/>|>.*?</style:style>)', "", s, flags=re.S)
    s = re.sub(r'<style:style style:name="Esempio"[^>]*?(?:/>|>.*?</style:style>)', "", s, flags=re.S)
    s = s.replace("</office:styles>", "".join(STILI.values()) + ESEMPIO + "</office:styles>", 1)
    s = s.replace("</office:font-face-decls>", '<style:font-face style:name="Fira Sans" svg:font-family="\'Fira Sans\'" style:font-family-generic="swiss"/>'
                  '<style:font-face style:name="Passion One" svg:font-family="\'Passion One\'" style:font-family-generic="swiss"/></office:font-face-decls>', 1)
    s = s.replace('style:font-name="Times New Roman"', 'style:font-name="Fira Sans"').replace('style:font-name="Arial"', 'style:font-name="Passion One"')
    s = re.sub(r'fo:font-size="12pt"', 'fo:font-size="11pt"', s, count=1)
    for k, v in {"fo:page-width": "21cm", "fo:page-height": "29.7cm", "fo:margin-top": "2cm", "fo:margin-bottom": "2cm", "fo:margin-left": "2.2cm", "fo:margin-right": "2.2cm"}.items():
        s = re.sub(r"(<style:page-layout-properties[^>]*?)" + k + r'="[^"]*"', rf'\g<1>{k}="{v}"', s, flags=re.S)
    return s


def contenuto(s):
    """Righe sottili nelle tabelle e aria dopo ciascuna."""
    for nome, bordo in (("TableHeaderRowCell", f"1pt solid {PET}"), ("TableRowCell", "0.5pt solid #cfd8df")):
        s, n = re.subn(rf'<style:style style:name="{nome}" style:family="table-cell">.*?</style:style>',
                       f'<style:style style:name="{nome}" style:family="table-cell"><style:table-cell-properties fo:border="none" fo:border-bottom="{bordo}"/></style:style>', s, flags=re.S)
        assert n, nome
    return re.sub(r'(<style:style style:name="Table\d+" style:family="table"[^>]*>\s*<style:table-properties )', r'\1fo:margin-top="0.15cm" fo:margin-bottom="0.45cm" ', s)
