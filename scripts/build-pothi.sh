#!/usr/bin/env bash
# Build the files Pothi needs for a 7 x 9 in hardcover:
#   build/pothi/interior.pdf  the pages inside the covers, CMYK, even count
#   build/pothi/cover.pdf     the case wrap, CMYK, spine sized to the interior
STEPS=5 source "$(dirname "$0")/common.sh"

OUT="$BUILD/pothi"
TMP="$OUT/tmp"
mkdir -p "$TMP"

step "Checking the artwork"
[[ -f art/build/cover.pdf && -f art/build/title.pdf ]] || scripts/art.sh

step "Typesetting the interior"
"${TYPST[@]}" print.typ "$TMP/interior.pdf"
pages=$(page_count "$TMP/interior.pdf")
if (( pages % 2 == 1 )); then
  "${TYPST[@]}" --input pad=1 print.typ "$TMP/interior.pdf"
  pages=$(page_count "$TMP/interior.pdf")
fi
echo "    $pages pages"
if (( pages < 150 )); then
  echo "    note: Pothi only casebinds books of 150 pages or more"
fi

step "Typesetting the case wrap"
"${TYPST[@]}" --input pages="$pages" cover-wrap.typ "$TMP/cover.pdf"
spine=$(python3 -c "print(f'{0.157 + 0.001968 * $pages:.3f}')")
echo "    spine ${spine} in"

step "Converting the interior to CMYK"
to_cmyk "$TMP/interior.pdf" "$OUT/interior.pdf"

step "Converting the case wrap to CMYK"
to_cmyk "$TMP/cover.pdf" "$OUT/cover.pdf"

rm -rf "$TMP"
done_msg "build/pothi/interior.pdf and build/pothi/cover.pdf"
