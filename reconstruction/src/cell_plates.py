"""Original scan crops and device rows for the PIF cell reference."""

from collections import Counter
from html import escape
from io import BytesIO
from pathlib import Path

import cv2 as cv
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from chip import aligned, orientations, pad_refs, root, src


def _load_font(size):
    for candidate in (
        "/System/Library/Fonts/Supplemental/Arial.ttf",
        "/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
    ):
        if Path(candidate).exists():
            return ImageFont.truetype(candidate, size)
    return ImageFont.load_default()


def windows(ref, devices):
    if ref["cell_id"] == "MLUP":
        return [(29750, 21460, 150, 1100)]
    if ref["source_ref"] not in pad_refs:
        return [tuple(ref[k] for k in ("x", "y", "width", "height"))]
    out = []
    for ch in "pn":
        pts = [(int(d["x"]), int(d["y"])) for d in devices if d["channel"] == ch
               and (ref["cell_id"] != "MLUD" or d["device"].endswith("1"))]
        x, y = np.rint(np.mean(pts, axis=0)).astype(int)
        out.append((x - 48, y - 48, 96, 96))
    return out


def colours(refs, bank, devices):
    """Crop each original scan at its native resolution, using the audit alignment."""
    out = {k: [] for k in refs}
    for i, layer in enumerate(("metal", "metal20", "etched")):
        scan = cv.imread(str(root / "inputs" / src[layer]["file"]), cv.IMREAD_COLOR)
        for k, r in refs.items():
            boxes = windows(r, devices[k])
            split = len(boxes) > 1
            tiles = []
            for j, (x, y, w, h) in enumerate(boxes):
                if i == 0:
                    t = scan[y : y + h, x : x + w]
                else:
                    coords = bank[k][1]
                    a, b, _ = (coords[j] if split else coords)[i - 1]
                    # Select whole pixels around the registered center. Subpixel
                    # interpolation belongs to the matcher, not the reference PNG.
                    sw, sh = round(w * 0.361), round(h * 0.361)
                    left = round(a + ((w - 1) * 0.361 - (sw - 1)) / 2)
                    top = round(b + ((h - 1) * 0.361 - (sh - 1)) / 2)
                    t = scan[top : top + sh, left : left + sw]
                tiles.append(cv.cvtColor(t, cv.COLOR_BGR2RGB))
            out[k].append(
                aligned(np.hstack(tiles), orientations.index(r["orientation"]), split)
            )
        del scan
    return out


def location(ref, devices, x, y, channel=None):
    f = orientations.index(ref["orientation"])
    boxes = windows(ref, devices)
    for i, (a, b, w, h) in enumerate(boxes):
        if len(boxes) > 1 and channel and channel != "pn"[i]:
            continue
        u, v = (x - a + 0.5) / w, (y - b + 0.5) / h
        if not (0 <= u <= 1 and 0 <= v <= 1):
            continue
        if f & 4:
            u, v = v, u
        return ((i + (1 - u if f & 1 else u)) / len(boxes), 1 - v if f & 2 else v)


def pin_rows(ref, pins, devices):
    """Put labels in the margin. Gate rows provide a fallback for remote ports."""
    marks = []
    for label, direction, raw, p in pins:
        if p is None:
            continue

        def pos(d):
            if d["x"] and d["y"]:
                return location(
                    ref, devices, int(d["x"]), int(d["y"]), d.get("channel")
                )

        site = pos(p)
        if direction == "in":
            gates = [
                pos(d)
                for d in devices
                if d["channel"] != "footprint"
                and (
                    d["gate"] in (raw, p["net"].split("/")[-1])
                    or d["device"] + "@" in p["device_centers"]
                    and label.startswith("IN")
                )
            ]
            gates = [g for g in gates if g]
            if gates and (
                not site or len(gates) == 2 and abs(gates[0][1] - gates[1][1]) < 0.17
            ):
                site = np.mean(gates, axis=0)
        if (
            site is None
            and ref["cell_type"].startswith(("DFF", "DLATCH"))
            and (direction == "out" or label == "D")
        ):
            rows = [pos(d) for d in devices if raw in (d["a"], d["b"]) and pos(d)]
            if rows and np.ptp([r[1] for r in rows]) < 0.075:
                site = np.mean(rows, axis=0)
        if (
            site is None
            and p.get("device_centers")
            and ref["cell_type"].startswith(("DFF", "DLATCH"))
        ):
            rows = [
                pos(d)
                for d in devices
                if d["device"] + "@" in p["device_centers"] and pos(d)
            ]
            if rows:
                site = rows[0]
        marks.append((label, site[1] if site is not None else None))
    return sorted(marks, key=lambda t: t[1] if t[1] is not None else 2)


def plate(rgb, ref, pins, devices):
    """Add a separate label margin without changing the scan pixels."""
    im = Image.fromarray(rgb)
    # Replicating whole pixels lets even the smallest crops carry legible text.
    zoom = max(1, round(min(800 / im.width, 1800 / im.height)))
    w, h = im.width * zoom, im.height * zoom
    if zoom > 1:
        im = im.resize((w, h), Image.Resampling.NEAREST)
    marks = pin_rows(ref, pins, devices)
    split = len(windows(ref, devices)) > 1
    gap = max(3, round(w * 0.01)) if split else 0
    w += gap
    size = max(18, round(w / 24))
    font = _load_font(size)
    step = round(size * 1.3)
    margin = round(size * 1.25)
    width = w + (
        margin + max(round(font.getlength(k)) for k, _ in marks) + size // 2
        if marks
        else 0
    )
    height = max(h, len(marks) * step)
    sheet = Image.new("RGB", (width, height), "white")
    top = (height - h) // 2
    if split:
        mid = im.width // 2
        sheet.paste(im.crop((0, 0, mid, h)), (0, top))
        sheet.paste(im.crop((mid, 0, im.width, h)), (mid + gap, top))
    else:
        sheet.paste(im, (0, top))
    draw = ImageDraw.Draw(sheet)
    last = -step // 2
    if (
        len(marks) == 2
        and marks[1][1] is None
        and marks[0][1] is not None
        and marks[0][1] > 0.6
    ):
        marks = marks[::-1]
    for j, (label, row) in enumerate(marks):
        intended = (
            top + round(h * row)
            if row is not None
            else (height - step // 2 if j else step // 2)
        )
        ty = min(
            height - step // 2 - (len(marks) - 1 - j) * step, max(last + step, intended)
        )
        last = ty
        if row is not None:
            draw.line(
                [
                    (w + 1, intended),
                    (w + margin // 4, intended),
                    (w + 2 * margin // 3, ty),
                    (w + 5 * margin // 6, ty),
                ],
                fill="#333",
                width=max(1, round(size / 18)),
            )
        draw.text(
            (w + margin, ty),
            label,
            font=font,
            anchor="lm",
            fill="#111" if row is not None else "#606060",
        )
    stream = BytesIO()
    sheet.save(stream, "PNG")
    return stream.getvalue(), width, height


def numbered(devices):
    counts = Counter()
    for d in devices:
        if d["channel"] == "footprint":
            continue
        ch = {"n": "N", "p": "P", "pass": "T", "resistor": "R", "esd": "E", "contact": "C"}[d["channel"]]
        counts[ch] += 1
        yield d, ch + str(counts[ch])


class Drawing:
    def __init__(self):
        self.body = []

    def add(self, text):
        self.body.append(text)

    def label(self, x, y, s, size=13, align="middle", colour="#111"):
        self.add(
            f'<text x="{x:g}" y="{y+size*.33:g}" text-anchor="{align}" font-size="{size}" fill="{colour}" stroke="none">{escape(s)}</text>'
        )

    def path(self, d, attr=""):
        self.add(f'<path d="{d}" {attr}/>')

    def wire(self, *pts):
        self.path("M" + " ".join(f"{x:g},{y:g}" for x, y in pts))

    def circle(self, x, y, r=2.8, fill="#111"):
        self.add(f'<circle cx="{x:g}" cy="{y:g}" r="{r}" fill="{fill}"/>')

    def svg(self, title, w, h):
        return (
            (
                f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}"><title>{escape(title)}</title>'
                '<rect width="100%" height="100%" fill="white"/><g stroke="#111" stroke-width="1.45" fill="none" stroke-linejoin="round" font-family="Arial,sans-serif">'
                + "".join(self.body)
                + "</g></svg>"
            ).encode(),
            w,
            h,
        )


def layout(ref, devices, nets):
    """Show terminal sharing in channel order for complementary pairs."""
    s = Drawing()
    columns = []
    for ch in "pn":
        ds = [
            (location(ref, devices, int(d["x"]), int(d["y"]), ch), k, d)
            for d, k in numbered(devices)
            if d["channel"] == ch
        ]
        if not ds:
            return None
        if any(loc is None for loc, _, _ in ds):
            return None  # shared aisle devices outside the end-driver crop
        columns.append(sorted(ds, key=lambda r: r[0][::-1]))
    if len(columns[0]) != len(columns[1]):
        return None
    columns.sort(key=lambda col: np.mean([loc[0] for loc, k, d in col]))

    # One row per gate. Choose the reversible source/drain order that
    # maximizes shared terminals between consecutive devices on both sides.
    def arrange(col):
        options = [(0, [])]
        for _, k, d in col:
            choices = []
            for a, b in [(d["a"], d["b"]), (d["b"], d["a"])]:
                choices.append(
                    max(
                        (score + int(bool(seq) and seq[-1][1] == a), seq + [(a, b)])
                        for score, seq in options
                    )
                )
            options = choices
        return max(options)[1]

    def net(v):
        return nets.get(v, v.split("_", 1)[-1].upper())

    sides = [arrange(col) for col in columns]
    s.add('<g transform="translate(48 0)">')
    prev = 0
    centers = [154, 504]
    for i, pair in enumerate(zip(*columns)):
        joins = [i > 0 and side[i - 1][1] == side[i][0] for side in sides]
        cy = prev + 46 if not i or all(joins) else prev + 88
        if not i:
            cy = 42
        for j, (_, k, d) in enumerate(pair):
            x = centers[j]
            a, b = sides[j][i]
            top = prev + 23 if joins[j] else cy - 23
            colour = "#58a94c" if k[0] == "P" else "#269d9a"
            fill = "#e3f6da" if k[0] == "P" else "#d7f0ef"
            s.add(
                f'<rect x="{x-48}" y="{top}" width="96" height="{cy+23-top}" fill="{fill}" stroke="{colour}" stroke-width="1"/>'
            )
            for track, v in [(top, a), (cy + 23, b)]:
                side = -1 if not j else 1
                s.path(f"M{x} {track}h{side*65}", 'stroke="#36aee6" stroke-width="7"')
                s.add(
                    f'<rect x="{x-4}" y="{track-4}" width="8" height="8" fill="#404958" stroke="white" stroke-width="1"/>'
                )
                label = net(v)
                if not (track == top and joins[j]):
                    s.label(
                        x + side * 72,
                        track,
                        label,
                        min(12, 164 / max(len(label), 1)),
                        "end" if not j else "start",
                    )
            s.add(f'<title>{escape(d["device"])}</title>')
        g1, g2 = [d["gate"] for _, _, d in pair]
        if g1 == g2:
            s.path(f"M94 {cy}H564", 'stroke="#f685ad" stroke-width="10"')
            s.label(329, cy, net(g1), 13)
        else:
            s.path(f"M94 {cy}H232M426 {cy}H564", 'stroke="#f685ad" stroke-width="10"')
            s.label(240, cy, net(g1), 12, "start")
            s.label(418, cy, net(g2), 12, "end")
        for x, (_, k, d) in zip(centers, pair):
            s.label(x, cy, k, 12)
        prev = cy
    s.add("</g>")
    return s.svg(ref["cell_type"] + " · proposed device rows", 760, prev + 42)
