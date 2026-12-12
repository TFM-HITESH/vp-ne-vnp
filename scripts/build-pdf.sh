#!/usr/bin/env bash
# Build the reading edition: build/vp-ne-vnp.pdf, with the front cover.
STEPS=2 source "$(dirname "$0")/common.sh"

step "Checking the artwork"
[[ -f art/build/cover.pdf && -f art/build/title.pdf ]] || scripts/art.sh
step "Typesetting the reading edition"
"${TYPST[@]}" book.typ "$BUILD/vp-ne-vnp.pdf"
done_msg "build/vp-ne-vnp.pdf ($(page_count "$BUILD/vp-ne-vnp.pdf") pages)"
