"""Phase 1: corpus inventory and OCR-need triage.

Pure measurement. No OCR, no LLM, no network. Answers one question per file:
how much do we trust its text, and does it need OCR at all?

The headline finding this produces is usually that a chunk of the "scanned"
corpus already carries a text layer (scanner-side or Acrobat OCR), which is a
materially different problem from image-only pages.

Classification of PDF pages
---------------------------
native_text  text layer, no full-page raster     -> exact characters, trust it
ocr_layer    text layer *and* full-page raster   -> someone already OCR'd it;
                                                    unknown quality, verify
image_only   full-page raster, no usable text    -> OCR required
empty        neither                             -> blank or vector-only page
"""

from __future__ import annotations

import json
import subprocess
from collections import Counter
from dataclasses import asdict, dataclass, field
from pathlib import Path

import pdfplumber

# A page needs this many extracted characters before we call its text layer
# usable. Scanned pages often yield a handful of stray glyphs from stamps,
# headers or scanner artefacts; that is not a text layer.
MIN_CHARS_FOR_TEXT_LAYER = 120

# Fraction of page area a raster image must cover to count as "full-page",
# i.e. a scan of the page rather than an embedded figure.
FULL_PAGE_IMAGE_COVERAGE = 0.55

# Below this effective DPI, OCR accuracy degrades badly enough that rescanning
# is cheaper than any amount of pipeline work.
DPI_RESCAN_THRESHOLD = 200
DPI_MARGINAL_THRESHOLD = 300

TEXTUAL_SUFFIXES = {".md", ".txt", ".sql", ".csv", ".json", ".yaml", ".yml"}
OFFICE_SUFFIXES = {".docx", ".doc", ".xlsx", ".xls", ".pptx", ".ppt"}


@dataclass
class PageReport:
    page_no: int
    char_count: int
    image_count: int
    max_image_coverage: float
    effective_dpi: int | None
    state: str


@dataclass
class FileReport:
    path: str
    suffix: str
    size_bytes: int
    kind: str  # pdf | office | text | other
    # Fidelity verdict used downstream as `source_fidelity` in Gold frontmatter.
    fidelity: str = "unknown"
    ocr_required: bool = False
    page_count: int = 0
    pages: list[PageReport] = field(default_factory=list)
    page_state_counts: dict[str, int] = field(default_factory=dict)
    min_dpi: int | None = None
    median_dpi: int | None = None
    char_total: int = 0
    looks_like_sql: bool = False
    derived_artifact: bool = False
    notes: list[str] = field(default_factory=list)
    error: str | None = None


def _median(values: list[int]) -> int | None:
    if not values:
        return None
    ordered = sorted(values)
    mid = len(ordered) // 2
    if len(ordered) % 2:
        return ordered[mid]
    return (ordered[mid - 1] + ordered[mid]) // 2


def _effective_dpi(img: dict, page_width_pt: float, page_height_pt: float) -> int | None:
    """Rendered resolution of an embedded raster, in DPI.

    pdfplumber gives the placed box in PDF points (72 pt = 1 inch) plus the
    source pixel dimensions. DPI is pixels divided by placed inches. We take
    the smaller of the two axes, since that is what limits legibility.
    """
    src_w = img.get("srcsize", (None, None))[0]
    src_h = img.get("srcsize", (None, None))[1]
    if not src_w or not src_h:
        return None

    placed_w_pt = abs(img.get("x1", 0) - img.get("x0", 0)) or page_width_pt
    placed_h_pt = abs(img.get("bottom", 0) - img.get("top", 0)) or page_height_pt
    if placed_w_pt <= 0 or placed_h_pt <= 0:
        return None

    dpi_w = src_w / (placed_w_pt / 72.0)
    dpi_h = src_h / (placed_h_pt / 72.0)
    return int(min(dpi_w, dpi_h))


def _image_coverage(img: dict, page_area_pt: float) -> float:
    if page_area_pt <= 0:
        return 0.0
    w = abs(img.get("x1", 0) - img.get("x0", 0))
    h = abs(img.get("bottom", 0) - img.get("top", 0))
    return min((w * h) / page_area_pt, 1.0)


def inspect_pdf(path: Path) -> FileReport:
    rep = FileReport(
        path=str(path),
        suffix=path.suffix.lower(),
        size_bytes=path.stat().st_size,
        kind="pdf",
    )
    try:
        with pdfplumber.open(str(path)) as pdf:
            rep.page_count = len(pdf.pages)
            dpis: list[int] = []
            for idx, page in enumerate(pdf.pages, start=1):
                text = page.extract_text() or ""
                chars = len(text.strip())
                page_area = float(page.width) * float(page.height)

                coverages: list[float] = []
                page_dpis: list[int] = []
                for img in page.images:
                    coverages.append(_image_coverage(img, page_area))
                    d = _effective_dpi(img, float(page.width), float(page.height))
                    if d:
                        page_dpis.append(d)

                max_cov = max(coverages) if coverages else 0.0
                has_text = chars >= MIN_CHARS_FOR_TEXT_LAYER
                has_full_page_raster = max_cov >= FULL_PAGE_IMAGE_COVERAGE

                if has_text and has_full_page_raster:
                    state = "ocr_layer"
                elif has_text:
                    state = "native_text"
                elif has_full_page_raster:
                    state = "image_only"
                else:
                    state = "empty"

                # Only scan rasters constrain OCR quality; figure DPI is noise here.
                page_dpi = min(page_dpis) if (page_dpis and has_full_page_raster) else None
                if page_dpi:
                    dpis.append(page_dpi)

                rep.pages.append(
                    PageReport(
                        page_no=idx,
                        char_count=chars,
                        image_count=len(page.images),
                        max_image_coverage=round(max_cov, 3),
                        effective_dpi=page_dpi,
                        state=state,
                    )
                )
                rep.char_total += chars

            rep.page_state_counts = dict(Counter(p.state for p in rep.pages))
            rep.min_dpi = min(dpis) if dpis else None
            rep.median_dpi = _median(dpis)
            _verdict_pdf(rep)
    except Exception as exc:  # noqa: BLE001 - inventory must never abort mid-corpus
        rep.error = f"{type(exc).__name__}: {exc}"
        rep.fidelity = "unreadable"
        rep.notes.append("Could not parse; inspect manually.")
    return rep


def _verdict_pdf(rep: FileReport) -> None:
    counts = rep.page_state_counts
    n = max(rep.page_count, 1)
    native = counts.get("native_text", 0)
    ocr_layer = counts.get("ocr_layer", 0)
    image_only = counts.get("image_only", 0)

    if native == 0 and ocr_layer == 0 and image_only == 0:
        rep.fidelity = "empty_or_vector"
        rep.ocr_required = False
        rep.notes.append(
            "No text layer and no raster: blank, or vector-only artwork (e.g. a process "
            "map drawn as vectors). Vector diagrams carry no extractable text — render "
            "to image and treat as image_only if the page has real content."
        )
        return
    if image_only == 0 and ocr_layer == 0 and native > 0:
        rep.fidelity = "native_text"
        rep.ocr_required = False
        rep.notes.append("Born-digital text layer. Extract directly; no OCR.")
    elif image_only > 0 and native == 0 and ocr_layer == 0:
        rep.fidelity = "ocr_raw"
        rep.ocr_required = True
        rep.notes.append("Image-only. OCR required.")
    elif ocr_layer > 0 and image_only == 0:
        rep.fidelity = "ocr_layer_unverified"
        rep.ocr_required = False
        rep.notes.append(
            "Already carries an OCR text layer of unknown quality. "
            "Extract it, but verify against the page image before trusting identifiers."
        )
    else:
        rep.fidelity = "mixed"
        rep.ocr_required = image_only > 0
        rep.notes.append(
            f"Mixed pages (native={native}, ocr_layer={ocr_layer}, image_only={image_only}). "
            "Handle per page, not per file."
        )

    if rep.min_dpi is not None:
        if rep.min_dpi < DPI_RESCAN_THRESHOLD:
            rep.notes.append(
                f"LOW SCAN QUALITY: min {rep.min_dpi} DPI (<{DPI_RESCAN_THRESHOLD}). "
                "Rescanning beats any OCR tuning."
            )
        elif rep.min_dpi < DPI_MARGINAL_THRESHOLD:
            rep.notes.append(
                f"Marginal scan quality: min {rep.min_dpi} DPI. "
                "Expect identifier-level OCR errors; verification mandatory."
            )

    if native and (image_only or ocr_layer):
        rep.notes.append(
            "Prefer the native-text pages as authority where content overlaps scanned pages."
        )


def inspect_office(path: Path) -> FileReport:
    rep = FileReport(
        path=str(path),
        suffix=path.suffix.lower(),
        size_bytes=path.stat().st_size,
        kind="office",
    )
    if path.suffix.lower() == ".docx":
        try:
            import docx  # python-docx

            d = docx.Document(str(path))
            body = "\n".join(p.text for p in d.paragraphs)
            table_text = "\n".join(
                cell.text
                for t in d.tables
                for row in t.rows
                for cell in row.cells
            )
            rep.char_total = len(body.strip()) + len(table_text.strip())
            rep.page_count = 0  # docx has no fixed pagination
            n_images = sum(
                1 for r in d.part.rels.values() if "image" in r.reltype
            )
            rep.fidelity = "native_text"
            rep.notes.append(
                f"Native text ({len(d.paragraphs)} paragraphs, {len(d.tables)} tables). "
                "Exact characters — highest fidelity source."
            )
            if n_images:
                rep.notes.append(
                    f"Contains {n_images} embedded image(s). If any hold SQL or tables, "
                    "those regions still need OCR and do NOT inherit native fidelity."
                )
            if rep.char_total < 50 and n_images:
                rep.fidelity = "ocr_raw"
                rep.ocr_required = True
                rep.notes.append(
                    "Almost no text but images present: this is a scan pasted into Word. "
                    "Treat as image_only."
                )
        except Exception as exc:  # noqa: BLE001
            rep.error = f"{type(exc).__name__}: {exc}"
            rep.fidelity = "unreadable"
    else:
        rep.fidelity = "needs_conversion"
        rep.notes.append(
            "Legacy/other Office format. Convert with "
            "`soffice --headless --convert-to docx` then re-inventory."
        )
    return rep


def inspect_text(path: Path) -> FileReport:
    rep = FileReport(
        path=str(path),
        suffix=path.suffix.lower(),
        size_bytes=path.stat().st_size,
        kind="text",
    )
    try:
        content = path.read_text(encoding="utf-8", errors="replace")
    except Exception as exc:  # noqa: BLE001
        rep.error = f"{type(exc).__name__}: {exc}"
        rep.fidelity = "unreadable"
        return rep

    rep.char_total = len(content)
    rep.fidelity = "native_text"
    lowered = content.lower()

    if path.suffix.lower() == ".sql" or any(
        kw in lowered for kw in ("create procedure", "create proc", "select ", "insert into")
    ):
        rep.looks_like_sql = True
        rep.notes.append("Contains SQL. Route to the verbatim track; never summarize.")

    # Markdown emitted by a notebook/LLM is a derived artefact, not a source.
    # Ingesting it as evidence launders upstream OCR errors into the Gold layer,
    # where two 'independent' sources then appear to corroborate one mistake.
    name = path.name.lower()
    derived_markers = ("gemini", "notebook", "notebooklm", "summary", "memory", "brief")
    if path.suffix.lower() == ".md" and any(m in name for m in derived_markers):
        rep.derived_artifact = True
        rep.fidelity = "derived"
        rep.notes.append(
            "DERIVED ARTIFACT (LLM/notebook output). Use as a checklist of topics to "
            "verify against primary sources. Never cite as evidence for a rule."
        )
    return rep


def inspect(path: Path) -> FileReport:
    suffix = path.suffix.lower()
    if suffix == ".pdf":
        return inspect_pdf(path)
    if suffix in OFFICE_SUFFIXES:
        return inspect_office(path)
    if suffix in TEXTUAL_SUFFIXES:
        return inspect_text(path)
    return FileReport(
        path=str(path),
        suffix=suffix,
        size_bytes=path.stat().st_size if path.exists() else 0,
        kind="other",
        fidelity="skipped",
        notes=["Unrecognized type; not inventoried."],
    )


def walk(root: Path) -> list[FileReport]:
    reports: list[FileReport] = []
    for p in sorted(root.rglob("*")):
        if p.is_file() and not p.name.startswith("."):
            reports.append(inspect(p))
    return reports


def summarize(reports: list[FileReport]) -> dict:
    ocr_pages = sum(r.page_state_counts.get("image_only", 0) for r in reports)
    unverified_pages = sum(r.page_state_counts.get("ocr_layer", 0) for r in reports)
    native_pages = sum(r.page_state_counts.get("native_text", 0) for r in reports)
    low_dpi = [r.path for r in reports if r.min_dpi and r.min_dpi < DPI_RESCAN_THRESHOLD]
    return {
        "files_total": len(reports),
        "by_kind": dict(Counter(r.kind for r in reports)),
        "by_fidelity": dict(Counter(r.fidelity for r in reports)),
        "pdf_pages_total": sum(r.page_count for r in reports),
        "pdf_pages_native_text": native_pages,
        "pdf_pages_ocr_layer_unverified": unverified_pages,
        "pdf_pages_image_only_need_ocr": ocr_pages,
        "files_needing_ocr": sum(1 for r in reports if r.ocr_required),
        "files_with_sql": sum(1 for r in reports if r.looks_like_sql),
        "derived_artifacts": sum(1 for r in reports if r.derived_artifact),
        "unreadable": [r.path for r in reports if r.error],
        "low_dpi_rescan_candidates": low_dpi,
    }


def render_markdown(reports: list[FileReport], summary: dict) -> str:
    lines = ["# Corpus Inventory & OCR Triage", ""]
    lines.append("## Summary")
    lines.append("")
    lines.append("| Metric | Value |")
    lines.append("| --- | --- |")
    for k, v in summary.items():
        if isinstance(v, list):
            v = f"{len(v)}" + (f" ({', '.join(Path(x).name for x in v[:3])}…)" if v else "")
        elif isinstance(v, dict):
            v = ", ".join(f"{a}={b}" for a, b in sorted(v.items()))
        lines.append(f"| {k} | {v} |")

    lines += ["", "## Files", "", "| File | Kind | Fidelity | Pages | OCR? | Min DPI | Notes |", "| --- | --- | --- | --- | --- | --- | --- |"]
    for r in sorted(reports, key=lambda x: (x.fidelity, x.path)):
        note = "; ".join(r.notes)[:160]
        lines.append(
            f"| `{Path(r.path).name}` | {r.kind} | **{r.fidelity}** | "
            f"{r.page_count or '-'} | {'YES' if r.ocr_required else 'no'} | "
            f"{r.min_dpi or '-'} | {note} |"
        )
    return "\n".join(lines) + "\n"


def main(argv: list[str] | None = None) -> int:
    import argparse

    ap = argparse.ArgumentParser(description="Inventory a raw knowledge-base corpus.")
    ap.add_argument("root", type=Path, help="Directory holding the raw corpus")
    ap.add_argument("--json-out", type=Path, default=None)
    ap.add_argument("--md-out", type=Path, default=None)
    args = ap.parse_args(argv)

    if not args.root.is_dir():
        print(f"error: {args.root} is not a directory")
        return 2

    reports = walk(args.root)
    summary = summarize(reports)

    payload = {"summary": summary, "files": [asdict(r) for r in reports]}
    if args.json_out:
        args.json_out.parent.mkdir(parents=True, exist_ok=True)
        args.json_out.write_text(json.dumps(payload, indent=2), encoding="utf-8")
    md = render_markdown(reports, summary)
    if args.md_out:
        args.md_out.parent.mkdir(parents=True, exist_ok=True)
        args.md_out.write_text(md, encoding="utf-8")
    print(md)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
