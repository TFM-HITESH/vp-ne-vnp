# VP != VNP

In November 2026, Anthropic and OpenAI each published a proof that VP is not
equal to VNP, answering a question Leslie Valiant asked in 1979. This book
builds everything needed to follow both proofs, starting from counting.
Nothing is assumed beyond school algebra and some programming.

It's published here a section at a time, as each one is finished.

- **Read online:** https://tfm-hitesh.github.io/vp-ne-vnp/
- **PDF:** https://tfm-hitesh.github.io/vp-ne-vnp/vp-ne-vnp.pdf

## Building

The book is written in [Typst](https://typst.app). One source produces all
three editions:

| Edition | Source | Script |
|---|---|---|
| Reading PDF, with cover | `book.typ` | `scripts/build-pdf.sh` |
| Print files for Pothi: CMYK interior and hardcover case wrap | `print.typ`, `cover-wrap.typ` | `scripts/build-pothi.sh` |
| Website | `web.typ` | `scripts/build-web.sh` |

`scripts/build-all.sh` builds everything into `build/`. Every push to `main`
rebuilds the book and updates the website, and tagged releases (`vX.Y`) come
with the PDFs attached.

You'll need Typst 0.15.1, Python 3 with `cairocffi` for the artwork, and
Ghostscript and poppler-utils for the print files.

## Layout

```
book.typ          reading edition
print.typ         print interior
cover-wrap.typ    hardcover case wrap
web.typ           website
template/         page layout, typography, web page shell
front/            cover, title page, copyright page, preface
chapters/         one folder per chapter, one file per section
art/              cover and title-page artwork
web/              website stylesheet
fonts/            Charis, IBM Plex Mono (SIL Open Font License) and
                  TeX Gyre Heros (GUST Font License)
scripts/          build scripts
```

## Print edition

A 7 × 9 inch hardcover, printed in full colour on coated paper by
[Pothi](https://pothi.com). The case wrap follows Pothi's formula:

- width = 0.787 + 7.276 + spine + 7.276 + 0.787 in
- spine = 0.157 + 0.001968 × pages in
- height = 10.968 in

`scripts/build-pothi.sh` counts the interior pages and sizes the spine to match.

## License

The book is licensed under the Creative Commons
Attribution-NonCommercial-NoDerivatives 4.0 International licence
([CC BY-NC-ND 4.0](https://creativecommons.org/licenses/by-nc-nd/4.0/)).
You may share it unchanged, with credit, for non-commercial purposes.
The full terms are in [LICENSE](LICENSE). The fonts in `fonts/` keep their
own licences.

Anthropic and OpenAI are trademarks of their respective owners. This book is
an independent work and is not affiliated with, sponsored by or endorsed by
either company.
