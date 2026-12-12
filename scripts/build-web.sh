#!/usr/bin/env bash
# Build the online edition into build/site/.
STEPS=3 source "$(dirname "$0")/common.sh"

step "Checking the artwork and the reading PDF"
[[ -f art/build/cover.pdf && -f art/build/title.pdf ]] || scripts/art.sh
[[ -f "$BUILD/vp-ne-vnp.pdf" ]] || scripts/build-pdf.sh

step "Typesetting the web pages"
rm -rf "$BUILD/site"
"${TYPST[@]}" --features html,bundle --format bundle web.typ "$BUILD/site" 2>&1 \
  | grep -v -e 'bundle export is experimental' -e '= hint:' -e '^$' || true

step "Adding the PDF download"
cp "$BUILD/vp-ne-vnp.pdf" "$BUILD/site/vp-ne-vnp.pdf"
touch "$BUILD/site/.nojekyll"
done_msg "build/site/"
