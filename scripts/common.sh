# Shared helpers for the build scripts. Source this file; do not run it.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD="$ROOT/build"
TYPST=(typst compile --root "$ROOT" --font-path "$ROOT/fonts" --ignore-system-fonts)

cd "$ROOT"
mkdir -p "$BUILD"

_step=0
_steps="${STEPS:-1}"
_started=$SECONDS

# step "message": print a numbered progress line, e.g. "[2/4] Building ...".
step() {
  _step=$((_step + 1))
  printf '\033[1m[%d/%d]\033[0m %s\n' "$_step" "$_steps" "$1"
}

# done_msg "message": print the closing line with the elapsed time.
done_msg() {
  printf '\033[32m✓\033[0m %s (%ds)\n' "$1" "$((SECONDS - _started))"
}

page_count() {
  pdfinfo "$1" 2>/dev/null | awk '/^Pages:/ { print $2 }'
}

# to_cmyk IN OUT: convert a PDF to CMYK with all fonts embedded, as printers ask.
to_cmyk() {
  gs -q -dNOPAUSE -dBATCH -dSAFER \
    -sDEVICE=pdfwrite -dPDFSETTINGS=/prepress \
    -sColorConversionStrategy=CMYK -dProcessColorModel=/DeviceCMYK \
    -dEmbedAllFonts=true -dAutoRotatePages=/None \
    -sOutputFile="$2" "$1"
}
