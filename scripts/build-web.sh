#!/usr/bin/env bash
# Build the online edition into build/site/.
STEPS=3 source "$(dirname "$0")/common.sh"

step "Checking the artwork and the reading PDF"
[[ -f art/build/cover.pdf && -f art/build/title.pdf ]] || scripts/art.sh
[[ -f "$BUILD/vp-ne-vnp.pdf" ]] || scripts/build-pdf.sh

step "Typesetting the web pages"
rm -rf "$BUILD/site"
# Tag asset URLs with the commit so browsers reload them after each deploy.
version=$(git rev-parse --short HEAD 2>/dev/null || date +%s)
"${TYPST[@]}" --features html,bundle --format bundle --input version="$version" web.typ "$BUILD/site" 2>&1 \
  | grep -v -e 'bundle export is experimental' -e '= hint:' -e '^$' || true

step "Adding the PDF download"
cp "$BUILD/vp-ne-vnp.pdf" "$BUILD/site/vp-ne-vnp.pdf"
touch "$BUILD/site/.nojekyll"
done_msg "build/site/"
