"""Builds the paper in the IEEE conference layout: pandoc writes a .docx from
paper.md, python-docx sets the two-column page, styles, numbered equations
and captions, and Word writes the PDF and a .doc copy.

    python3 build_paper.py      (WSL; needs pandoc, python-docx and Word)
"""

import copy
import shutil
import subprocess
from pathlib import Path

from docx import Document
from docx.enum.table import WD_CELL_VERTICAL_ALIGNMENT, WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Inches, Pt

HERE = Path(__file__).resolve().parent
PANDOC = shutil.which("pandoc") or str(Path.home() / ".local/bin/pandoc")
NAME = "Wideband_Balun_Paper"
FONT = "Times New Roman"


def style(d, name, size, bold=None, italic=None, align=None, before=0, after=0, indent=None, caps=False):
    try:
        s = d.styles[name]
    except KeyError:
        return
    s.font.name = FONT
    rf = s.element.rPr.rFonts
    for a in ("w:asciiTheme", "w:hAnsiTheme", "w:eastAsiaTheme", "w:cstheme"):
        rf.attrib.pop(qn(a), None)
    for a in ("w:ascii", "w:hAnsi", "w:eastAsia", "w:cs"):
        rf.set(qn(a), FONT)
    s.font.size = Pt(size)
    s.font.color.rgb = None
    if bold is not None:
        s.font.bold = bold
    if italic is not None:
        s.font.italic = italic
    s.font.small_caps = caps
    pf = s.paragraph_format
    pf.space_before = Pt(before)
    pf.space_after = Pt(after)
    pf.line_spacing = 1.0
    if align is not None:
        pf.alignment = align
    if indent is not None:
        pf.first_line_indent = indent


def no_borders(tbl):
    pr = tbl._tbl.tblPr
    for e in pr.findall(qn("w:tblStyle")):
        pr.remove(e)
    b = OxmlElement("w:tblBorders")
    for side in ("top", "left", "bottom", "right", "insideH", "insideV"):
        e = OxmlElement(f"w:{side}")
        e.set(qn("w:val"), "nil")
        b.append(e)
    pr.append(b)


def rule_borders(tbl):
    pr = tbl._tbl.tblPr
    b = OxmlElement("w:tblBorders")
    for side in ("top", "bottom", "insideH", "left", "right", "insideV"):
        e = OxmlElement(f"w:{side}")
        e.set(qn("w:val"), "single")
        e.set(qn("w:sz"), "4")
        e.set(qn("w:color"), "000000")
        b.append(e)
    pr.append(b)


def number_equations(d):
    n = 0
    for p in list(d.paragraphs):
        if p._p.find(".//" + qn("m:oMathPara")) is None:
            continue
        n += 1
        t = d.add_table(rows=1, cols=2)
        no_borders(t)
        t.alignment = WD_TABLE_ALIGNMENT.CENTER
        t.autofit = False
        for cell, w in zip(t.rows[0].cells, (Inches(3.0), Inches(0.42))):
            cell.width = w
            cell.vertical_alignment = WD_CELL_VERTICAL_ALIGNMENT.CENTER
            tcb = OxmlElement("w:tcBorders")
            for side in ("top", "left", "bottom", "right"):
                e = OxmlElement(f"w:{side}")
                e.set(qn("w:val"), "nil")
                tcb.append(e)
            cell._tc.get_or_add_tcPr().append(tcb)
        p._p.addnext(t._tbl)
        c0, c1 = t.rows[0].cells
        c0._tc.remove(c0.paragraphs[0]._p)
        c0._tc.append(p._p)
        p.paragraph_format.first_line_indent = Inches(0)
        p.paragraph_format.space_before = Pt(2)
        p.paragraph_format.space_after = Pt(2)
        q = c1.paragraphs[0]
        q.alignment = WD_ALIGN_PARAGRAPH.RIGHT
        r = q.add_run(f"({n})")
        r.font.size = Pt(10)
        r.font.name = FONT
        nxt = t._tbl.getnext()
        if nxt is not None and nxt.tag == qn("w:p"):
            text = "".join(x.text or "" for x in nxt.iter(qn("w:t"))).lstrip()
            if text[:1].islower():
                pf = nxt.get_or_add_pPr()
                ind = OxmlElement("w:ind")
                ind.set(qn("w:firstLine"), "0")
                pf.append(ind)


def table_captions(d):
    for p in d.paragraphs:
        if p.style.name != "Table Caption" or "|" not in p.text:
            continue
        head, title = p.text.split("|", 1)
        for r in p.runs[1:]:
            r._r.getparent().remove(r._r)
        p.runs[0].text = head
        p.runs[0].add_break()
        r = p.add_run(title)
        r.font.small_caps = True
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.paragraph_format.keep_with_next = True


def data_tables(d):
    for t in d.tables:
        if t._tbl.tblPr.find(qn("w:tblBorders")) is not None:
            continue
        rule_borders(t)
        t.alignment = WD_TABLE_ALIGNMENT.CENTER
        for k, row in enumerate(t.rows):
            row._tr.get_or_add_trPr().append(OxmlElement("w:cantSplit"))
            for cell in row.cells:
                for p in cell.paragraphs:
                    p.paragraph_format.first_line_indent = Inches(0)
                    p.paragraph_format.space_before = Pt(0.5)
                    p.paragraph_format.space_after = Pt(0.5)
                    p.paragraph_format.keep_with_next = k < len(t.rows) - 1
                    for r in p.runs:
                        r.font.size = Pt(8)
                        r.font.name = FONT
                        r.font.bold = False
                    for m in p._p.iter(qn("m:r")):
                        rpr = m.find(qn("w:rPr"))
                        if rpr is None:
                            rpr = OxmlElement("w:rPr")
                            m.insert(0, rpr)
                        sz = OxmlElement("w:sz")
                        sz.set(qn("w:val"), "16")
                        rpr.append(sz)


def columns(d):
    body = d.element.body
    final = body.find(qn("w:sectPr"))
    for tag in ("w:cols", "w:type"):
        for e in final.findall(qn(tag)):
            final.remove(e)

    def with_cols(sect, n, continuous):
        s = copy.deepcopy(sect)
        for tag in ("w:cols", "w:type"):
            for e in s.findall(qn(tag)):
                s.remove(e)
        if continuous:
            ty = OxmlElement("w:type")
            ty.set(qn("w:val"), "continuous")
            s.insert(0, ty)
        c = OxmlElement("w:cols")
        c.set(qn("w:num"), str(n))
        c.set(qn("w:space"), "360")
        s.append(c)
        return s

    paras = d.paragraphs
    affil = [p for p in paras if p.style.name == "PaperAffil"][-1]
    last = d.add_paragraph()
    last.paragraph_format.space_after = Pt(0)
    affil._p.get_or_add_pPr().append(with_cols(final, 1, False))
    last._p.get_or_add_pPr().append(with_cols(final, 2, True))
    body.replace(final, with_cols(final, 1, True))


def tidy(path):
    d = Document(path)
    s = d.sections[0]
    s.page_width, s.page_height = Inches(8.5), Inches(11)
    s.top_margin, s.bottom_margin = Inches(0.75), Inches(1.0)
    s.left_margin = s.right_margin = Inches(0.625)

    J, C, L = WD_ALIGN_PARAGRAPH.JUSTIFY, WD_ALIGN_PARAGRAPH.CENTER, WD_ALIGN_PARAGRAPH.LEFT
    style(d, "Normal", 10, align=J)
    for n in ("Body Text", "First Paragraph"):
        style(d, n, 10, align=J, indent=Inches(0.14))
    style(d, "Compact", 8)
    style(d, "PaperTitle", 24, align=C, after=10)
    style(d, "PaperAuthors", 11, align=C, after=2)
    style(d, "PaperAffil", 10, italic=True, align=C, after=14)
    style(d, "PaperAbstract", 9, bold=True, align=J, after=4, indent=Inches(0.14))
    style(d, "Heading 1", 10, bold=False, align=C, before=8, after=4, caps=True)
    style(d, "Heading 2", 10, bold=False, italic=True, align=L, before=5, after=3)
    style(d, "Image Caption", 8, italic=False, align=J, after=8)
    style(d, "Captioned Figure", 10, align=C, before=4, after=2)
    style(d, "Table Caption", 8, italic=False, align=C, before=6, after=3)
    style(d, "PaperRef", 8, align=J, after=1)
    for n in ("Heading 1", "Heading 2"):
        d.styles[n].paragraph_format.keep_with_next = True
    ref = d.styles["PaperRef"].paragraph_format
    ref.left_indent, ref.first_line_indent = Inches(0.25), Inches(-0.25)

    for p in d.paragraphs:
        if p.style.name == "Image Caption":
            p.paragraph_format.first_line_indent = Inches(0)
        if p.style.name == "Heading 1" and p.text.strip() == "References":
            p.alignment = C

    number_equations(d)
    table_captions(d)
    data_tables(d)
    columns(d)
    st = d.settings.element
    st.append(OxmlElement("w:autoHyphenation"))
    d.core_properties.author = "Rushil Jain; Jainam Sonigara"
    d.core_properties.title = "Full-Wave Reproduction and Klopfenstein Redesign of a Microstrip to Parallel Strip Balun"
    d.core_properties.comments = ""
    d.save(path)


EXPORT = r"""
param([string]$Path)
$full = (Resolve-Path $Path).Path
$word = New-Object -ComObject Word.Application
$word.Visible = $false
$word.DisplayAlerts = 0
try {
    $doc = $word.Documents.Open($full)
    $doc.Save()
    $doc.SaveAs([ref]([System.IO.Path]::ChangeExtension($full, ".pdf")), [ref]17)
    $doc.SaveAs([ref]([System.IO.Path]::ChangeExtension($full, ".doc")), [ref]0)
    $doc.Close()
} finally {
    $word.Quit()
}
"""


def main():
    out = HERE / f"{NAME}.docx"
    subprocess.run([PANDOC, "paper.md", "-o", str(out), "--columns=40", "--resource-path", str(HERE)], check=True, cwd=HERE)
    tidy(out)
    ps1 = HERE / "_export.ps1"
    ps1.write_text(EXPORT)
    try:
        win = lambda p: subprocess.check_output(["wslpath", "-w", str(p)], text=True).strip()
        subprocess.run(["powershell.exe", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", win(ps1), win(out)],
                       check=True)
    finally:
        ps1.unlink()
    print("wrote", out.with_suffix(".pdf").name, out.with_suffix(".doc").name, out.name)


if __name__ == "__main__":
    main()
