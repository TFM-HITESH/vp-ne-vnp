# VP != VNP

A textbook that starts from counting and ends with the two proofs, by
Anthropic and by OpenAI, that VP is not equal to VNP. It is written for
readers who can program but have never studied theoretical computer science.

- **Read online:** https://tfm-hitesh.github.io/vp-ne-vnp/
- **Download the PDF:** https://tfm-hitesh.github.io/vp-ne-vnp/vp-ne-vnp.pdf

The book is being published section by section as each one is reviewed.

## How the book is built

Everything is generated from one [Typst](https://typst.app) source. There are
three outputs:

| Output | Entry file | Command |
|---|---|---|
| Reading PDF, with cover | `book.typ` | `scripts/build-pdf.sh` |
| Print files for Pothi (CMYK interior and hardcover case wrap) | `print.typ`, `cover-wrap.typ` | `scripts/build-pothi.sh` |
| Online edition | `web.typ` | `scripts/build-web.sh` |

`scripts/build-all.sh` builds all of them into `build/`. Every push to `main`
rebuilds the book and publishes the online edition to GitHub Pages; tagging a
commit `vX.Y` also attaches the PDFs to a GitHub release.

### Requirements

- Typst 0.15.1 (the online edition uses Typst's experimental HTML and bundle export)
- Python 3 with `cairocffi`, for the artwork
- Ghostscript and `pdfinfo` (poppler-utils), for the print files

## Layout

```
book.typ          reading edition
print.typ         Pothi interior
cover-wrap.typ    Pothi hardcover case wrap
web.typ           online edition
template/         page layout, typography and the web page shell
front/            cover, title page, copyright page
chapters/         one folder per chapter, one file per section
art/              generator for the cover and title-page artwork
web/              stylesheet for the online edition
fonts/            Charis and IBM Plex Mono, under the SIL Open Font License
scripts/          build scripts
```

## Print specification

7 × 9 in trim, full colour on coated paper, hardcover, printed on demand by
[Pothi](https://pothi.com). The case wrap follows Pothi's formula: width =
0.787 + 7.276 + spine + 7.276 + 0.787 in, spine = 0.157 + 0.001968 × pages in,
height = 10.968 in. `scripts/build-pothi.sh` measures the interior and sizes
the spine automatically.
