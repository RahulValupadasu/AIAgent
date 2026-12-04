"""Synthesize a corpus that exercises every classification branch."""
from pathlib import Path
from PIL import Image, ImageDraw
from pypdf import PdfWriter, PdfReader
import subprocess, io

here = Path(__file__).parent

# 1) Born-digital PDF: real text layer, no raster. Via LibreOffice from HTML.
(here / "_src.html").write_text(
    "<html><body><h1>Segmentation Waterfall SOP</h1>"
    + "<p>Mandatory columns for dbo.tblSegments include SegmentCode, AskGridID, "
      "PanelType and SuppressionFlag. Apply CASE WHEN waterfall before NEWID() splits. "
      "This paragraph exists purely to push the page over the character threshold "
      "used to decide whether a usable text layer is present in the document.</p>" * 3
    + "</body></html>", encoding="utf-8")
subprocess.run(["soffice","--headless","--convert-to","pdf","--outdir",str(here),
                str(here/"_src.html")], check=True, capture_output=True)
(here/"_src.pdf").rename(here/"native_born_digital.pdf")

# 2) Image-only PDF at decent DPI: simulates a clean scan.
def make_scan(name, dpi, text):
    w_in, h_in = 8.5, 11.0
    img = Image.new("L", (int(w_in*dpi), int(h_in*dpi)), 255)
    d = ImageDraw.Draw(img)
    for i, line in enumerate(text):
        d.text((int(0.8*dpi), int((1.0 + i*0.3)*dpi)), line, fill=0)
    img.save(here/name, "PDF", resolution=dpi)

make_scan("scan_clean_300dpi.pdf", 300,
          ["CREATE PROCEDURE dbo.ProcessKillFiles", "  @JobID INT", "AS BEGIN", "  -- strips CHAR(10)/CHAR(13)", "END"])
make_scan("scan_poor_150dpi.pdf", 150,
          ["FBW_NameBuilding stored procedure", "SELECT * FROM FBW.tblDonors", "WHERE LifetimeGift >= 1000"])

# 3) Text + full-page raster: an already-OCR'd scan.
scan = PdfReader(str(here/"scan_clean_300dpi.pdf")).pages[0]
native = PdfReader(str(here/"native_born_digital.pdf")).pages[0]
scan.merge_page(native)           # raster underneath, text layer on top
w = PdfWriter(); w.add_page(scan)
with open(here/"scan_already_ocrd.pdf","wb") as f: w.write(f)

# 4) Blank / vector-only page.
w = PdfWriter(); w.add_blank_page(width=612, height=792)
with open(here/"blank_page.pdf","wb") as f: w.write(f)

# 5) Native docx.
import docx
doc = docx.Document()
doc.add_heading("DEX Steps 6-12", 0)
doc.add_paragraph("Merge/Purge runs after name cleanup. Laser Lives reconciliation is mandatory before delivery.")
t = doc.add_table(rows=2, cols=2); t.cell(0,0).text="Step"; t.cell(0,1).text="Owner"
doc.save(here/"dex_steps_native.docx")

# 6) Derived markdown from a notebook, and a real SQL file.
(here/"gemini_notebook_memory_segmentation.md").write_text(
    "# Notebook memory\nThe waterfall uses CASE WHEN. Possibly 12 mandatory columns.\n", encoding="utf-8")
(here/"FBW_NameBuilding.sql").write_text(
    "CREATE PROCEDURE FBW.NameBuilding @CampaignID INT AS\nBEGIN\n  SELECT 1;\nEND\n", encoding="utf-8")

(here/"_src.html").unlink()
print("fixtures:", sorted(p.name for p in here.iterdir() if p.suffix in {'.pdf','.docx','.md','.sql'}))
