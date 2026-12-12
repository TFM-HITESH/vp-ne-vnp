#!/usr/bin/env bash
# Build everything: artwork, reading PDF, Pothi files and the website.
STEPS=4 source "$(dirname "$0")/common.sh"

step "Artwork";          scripts/art.sh
step "Reading edition";  scripts/build-pdf.sh
step "Pothi print files"; scripts/build-pothi.sh
step "Online edition";   scripts/build-web.sh
done_msg "All outputs are in build/"
