#!/usr/bin/env bash
# Generate the cover and title-page artwork into art/build/.
STEPS=2 source "$(dirname "$0")/common.sh"

mkdir -p art/build
step "Drawing the cover artwork"
python3 art/generate.py cover art/build/cover.pdf
step "Drawing the title-page artwork"
python3 art/generate.py title art/build/title.pdf
done_msg "Artwork ready in art/build/"
