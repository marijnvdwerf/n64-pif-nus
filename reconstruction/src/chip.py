"""Unified data-store and die-scan loader for the PIF-NUS reconstruction."""

import csv
import io
import json
from collections import defaultdict
from pathlib import Path

import cv2 as cv
import numpy as np

root = Path(__file__).resolve().parents[2]
base = root / "reconstruction"
src = json.loads((base / "scans.json").read_text())["scans"]

pad_refs = {"pad receiver", "pad input", "pad pair"}
orientations = ("N", "H", "V", "HV", "T", "R90", "R270", "AT")


def read_csv(name):
    path = Path(name)
    if not path.is_absolute():
        path = base / (name if name.endswith(".csv") else f"{name}.csv")
    with path.open() as stream:
        return list(csv.DictReader(stream))


def read_json(name):
    path = Path(name)
    if not path.is_absolute():
        path = base / (name if name.endswith(".json") else f"{name}.json")
    return json.loads(path.read_text())


def by_cell(name):
    result = defaultdict(list)
    for row in read_csv(name):
        result[row["cell"]].append(row)
    return result


def scan(key):
    return cv.imread(str(root / "inputs" / src[key]["file"]), 0)


def scan_path(key):
    return root / "inputs" / src[key]["file"]


def serialize(records):
    s = io.StringIO()
    out = csv.DictWriter(s, records[0], lineterminator="\n")
    out.writeheader()
    out.writerows(records)
    return s.getvalue().encode()


def orient(a, f):
    """Die to reference: transpose first, then reflect along reference axes."""
    if f & 4:
        a = a.swapaxes(0, 1)
    return np.ascontiguousarray(a[:: -1 if f & 2 else 1, :: -1 if f & 1 else 1])


def aligned(a, f, split):
    if split:
        return np.hstack([orient(p, f) for p in np.hsplit(a, 2)])
    return orient(a, f)


def highpass(a):
    t = a.astype("f")
    return cv.GaussianBlur(t, (0, 0), 0.7) - cv.GaussianBlur(t, (0, 0), 3)


def peak(im, ref):
    scores = cv.matchTemplate(im, ref, cv.TM_CCOEFF_NORMED)
    _, value, _, (x, y) = cv.minMaxLoc(scores)

    def sub(v, i):
        if 0 < i < len(v) - 1:
            a, b, c = map(float, v[i - 1 : i + 2])
            if 2 * b > a + c:
                return 0.5 * (c - a) / (2 * b - a - c)
        return 0

    return value, x + sub(scores[y], x), y + sub(scores[:, x], y)


def photos(scans, x, y, w, h):
    """Align 20x metal and 20x etched crops to a native 50x metal window."""
    m, other, etch = scans
    a, b = max(72, (360 - w) // 2), max(72, (360 - h) // 2)
    u, v = x - a, y - b
    k = highpass(
        cv.resize(
            m[v : y + h + b, u : x + w + a],
            None,
            fx=0.361,
            fy=0.361,
            interpolation=cv.INTER_AREA,
        )
    )
    frames = [m[y : y + h, x : x + w]]
    coords = []
    for layer, offset in [(other, -6), (etch, 13)]:
        i, j = round(u * 0.361) - 20 - 32, round(v * 0.361) + offset - 32
        radius = 32
        if coords:
            X, Y = coords[0][:2]
            radius = 3
            i = round(X + 5.53 - 0.001082 * Y + 0.000011 * X - (a + 0.5) * 0.361 + 0.5) - radius
            j = round(Y + 15.09 + 0.000796 * X - 0.000236 * Y - (b + 0.5) * 0.361 + 0.5) - radius
        t = layer[j : j + len(k) + 2 * radius, i : i + k.shape[1] + 2 * radius]
        value, dx, dy = peak(highpass(t), k)
        p, q = i + dx + (a + 0.5) * 0.361 - 0.5, j + dy + (b + 0.5) * 0.361 - 0.5
        coords.append((round(p, 2), round(q, 2), round(value, 3)))
        mat = np.array([[0.361, 0, p], [0, 0.361, q]])
        frames.append(cv.warpAffine(layer, mat, (w, h), flags=cv.INTER_CUBIC | cv.WARP_INVERSE_MAP))
    return frames, coords
