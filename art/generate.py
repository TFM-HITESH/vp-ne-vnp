#!/usr/bin/env python3
"""Generate the tendril artwork used on the cover and the title page.

The artwork is a field of branching, tapering tendrils that grow upward and
stop at a single orange line. It is drawn with cairo straight to PDF so the
result stays vector at any print size.

Usage:
    python3 art/generate.py cover OUT.pdf
    python3 art/generate.py title OUT.pdf
"""

import argparse
import math
import random
import sys

import cairocffi as cairo

CM = 72 / 2.54  # PDF points per centimetre

PALETTES = {
    "dark": {
        "background": "0B1026",
        "shades": ["E2E9FF", "B4C4FF", "8EA4FA", "6B84F0", "4B66DC", "3A50B8"],
    },
    "light": {
        "background": "FFFFFF",
        "shades": ["9DB0F2", "7D93E8", "5C74D6", "4058BE", "2D43A0", "23317F"],
    },
}
LINE_COLOUR = "E0703F"

# Pothi hardcover geometry for a 7 x 9 in trim, in inches.
FLAP = 0.787
BOARD_W = 7.276
BOARD_H = 9.394
MAX_SPINE = 2.0  # wide enough for any page count Pothi binds

PRESETS = {
    # A canvas wide enough for the whole wrap at the largest spine width. The
    # front cover is cut from its right-hand edge, so the front stays the same
    # whatever the page count.
    "cover": dict(
        width=(2 * FLAP + 2 * BOARD_W + MAX_SPINE) * 2.54,
        height=(2 * FLAP + BOARD_H) * 2.54,
        line=(FLAP + 0.516 * BOARD_H) * 2.54,
        palette="dark", seed=9, roots=82, haze=600, stars=700, bar=0.17,
    ),
    # Fits inside the 0.6 in safe margin of a 7 x 9 in interior page.
    "title": dict(
        width=(7 - 1.2) * 2.54,
        height=(9 - 1.2) * 2.54,
        line=10.0,
        palette="light", seed=9, roots=26, haze=180, stars=120, bar=0.12,
    ),
}


class Tendrils:
    """Grows the strokes for one piece of artwork."""

    def __init__(self, width, height, line, seed, roots, haze):
        self.w, self.h, self.line = width, height, line
        self.rng = random.Random(seed)
        self.strokes = []  # (points, start width, end width, opacity, shade)
        self.haze = []  # (points, opacity, shade)
        for i in range(roots):
            x = (i + self.rng.random()) * width / roots
            bold = self.rng.random() < 0.3
            self._grow(
                x, -0.3,
                math.pi / 2 + self.rng.uniform(-0.3, 0.3),
                depth=0,
                width=2.2 if bold else 1.4,
                opacity=0.95 if bold else 0.75,
                shade=self.rng.randrange(6),
            )
        for i in range(haze):
            self._haze_line((i + self.rng.random()) * width / haze)

    def _shift(self, shade, choices):
        return max(0, min(5, shade + self.rng.choice(choices)))

    def _twig(self, x, y, angle, length, width, opacity, shade):
        curl = self.rng.choice([-1, 1]) * self.rng.uniform(0.25, 0.7)
        points = [(x, y)]
        for _ in range(int(length / 0.08)):
            angle += curl * 0.08 / max(0.25, length * 0.5)
            x += 0.08 * math.cos(angle)
            y += 0.08 * math.sin(angle)
            if y >= self.line:
                break
            points.append((x, y))
            if length > 0.7 and self.rng.random() < 0.06:
                self._twig(x, y, angle - curl * 1.2, length * 0.45,
                           max(0.12, width * 0.6), opacity, shade)
        if len(points) > 2:
            self.strokes.append((points, width, 0.05, opacity, shade))

    def _grow(self, x, y, angle, depth, width, opacity, shade):
        points = [(x, y)]
        start_width = width
        while True:
            angle += self.rng.gauss(0, 0.16)
            angle = angle * 0.9 + math.pi / 2 * 0.1
            angle = max(0.35, min(math.pi - 0.35, angle))
            x += 0.12 * math.cos(angle)
            y += 0.12 * math.sin(angle)
            if y >= self.line:
                points.append((x, self.line))
                break
            points.append((x, y))
            if x < -1 or x > self.w + 1:
                break
            if self.rng.random() < 0.11:
                self._twig(
                    x, y,
                    angle + self.rng.choice([-1, 1]) * self.rng.uniform(0.5, 1.3),
                    self.rng.uniform(0.35, 1.5),
                    max(0.25, width * 0.5), min(1.0, opacity),
                    self._shift(shade, [-1, 0, 1]),
                )
            if depth < 5 and self.rng.random() < 0.018:
                self._grow(x, y, angle + self.rng.uniform(0.3, 0.7), depth + 1,
                           width * 0.7, opacity * 0.92,
                           self._shift(shade, [-2, -1, 1, 2]))
                angle -= self.rng.uniform(0.15, 0.4)
                width *= 0.85
            if depth >= 2 and self.rng.random() < 0.006:
                break
        end_width = 0.08 if points[-1][1] < self.line else max(0.2, width * 0.55)
        self.strokes.append((points, start_width, end_width, opacity, shade))

    def _haze_line(self, x):
        y = -0.3
        angle = math.pi / 2 + self.rng.uniform(-0.4, 0.4)
        points = [(x, y)]
        while y < self.line:
            angle += self.rng.gauss(0, 0.2)
            angle = angle * 0.88 + math.pi / 2 * 0.12
            x += 0.25 * math.cos(angle)
            y += 0.25 * math.sin(angle)
            points.append((x, min(y, self.line)))
        self.haze.append((points, self.rng.uniform(0.06, 0.15), self.rng.randrange(6)))


def rgb(hex_colour):
    return tuple(int(hex_colour[i:i + 2], 16) / 255 for i in (0, 2, 4))


def smooth_path(ctx, points):
    """Catmull-Rom spline through the points, drawn as cubic Béziers."""
    ctx.move_to(*points[0])
    t = 0.5 / 3
    for k in range(len(points) - 1):
        p0 = points[k - 1] if k > 0 else points[k]
        p1, p2 = points[k], points[k + 1]
        p3 = points[k + 2] if k + 2 < len(points) else p2
        c1 = (p1[0] + (p2[0] - p0[0]) * t, p1[1] + (p2[1] - p0[1]) * t)
        c2 = (p2[0] - (p3[0] - p1[0]) * t, p2[1] - (p3[1] - p1[1]) * t)
        ctx.curve_to(*c1, *c2, *p2)


def render(preset, out_path):
    p = PRESETS[preset]
    palette = PALETTES[p["palette"]]
    w, h, line = p["width"], p["height"], p["line"]
    art = Tendrils(w, h, line, p["seed"], p["roots"], p["haze"])

    surface = cairo.PDFSurface(out_path, w * CM, h * CM)
    ctx = cairo.Context(surface)
    ctx.translate(0, h * CM)
    ctx.scale(CM, -CM)  # centimetres, y pointing up
    ctx.set_line_cap(cairo.LINE_CAP_ROUND)
    ctx.set_line_join(cairo.LINE_JOIN_ROUND)
    ctx.rectangle(0, 0, w, h)
    ctx.clip()

    def colour(hex_colour, alpha):
        ctx.set_source_rgba(*rgb(hex_colour), alpha)

    colour(palette["background"], 1)
    ctx.paint()

    stars = random.Random(p["seed"] + 1000)
    for _ in range(p["stars"]):
        x = stars.uniform(0, w)
        y = stars.uniform(line + 0.4, h)
        fade = 1 - (y - line) / (h - line + 8)
        colour(palette["shades"][0], stars.uniform(0.08, 0.4) * fade)
        ctx.arc(x, y, stars.choice([0.25, 0.35, 0.5, 0.7]) / CM, 0, 2 * math.pi)
        ctx.fill()

    for points, alpha, shade in art.haze:
        colour(palette["shades"][shade], alpha)
        ctx.set_line_width(0.25 / CM)
        smooth_path(ctx, points)
        ctx.stroke()

    for points, w0, w1, alpha, shade in art.strokes:
        colour(palette["shades"][shade], alpha)
        n = len(points)
        i = 0
        while i < n - 1:  # draw in short runs so the stroke can taper
            j = min(n - 1, i + 5)
            t = (i + j) / 2 / (n - 1)
            ctx.set_line_width((w0 + (w1 - w0) * t) / CM)
            smooth_path(ctx, points[i:j + 1])
            ctx.stroke()
            i = j

    colour(LINE_COLOUR, 1)
    ctx.rectangle(0, line - p["bar"] * 0.35, w, p["bar"])
    ctx.fill()
    surface.finish()


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("preset", choices=sorted(PRESETS))
    parser.add_argument("out")
    args = parser.parse_args()
    render(args.preset, args.out)


if __name__ == "__main__":
    sys.exit(main())
