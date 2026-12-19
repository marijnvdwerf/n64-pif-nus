#!/usr/bin/env python3
"""Build-time asset generator for the PIF-NUS Astro site.

Generates (with manifest-based caching):
  1. Deep-zoom WebP tile pyramids (256x256, Google/Leaflet XYZ layout) for:
       - 50x Metal (native 33,863 x 29,943, z=0..8)
       - 20x Metal (globally affine-aligned to 50x frame at 16,932 x 14,972, z=0..7)
       - 20x Etched (globally affine-aligned to 50x frame at 16,932 x 14,972, z=0..7)
  2. Cell reference plates (50x metal, 20x metal, 20x etched PNGs) + layout &
     schematic SVGs for all 109 canonical cell types in site/public/cells/.
  3. Compact JSON data bundles for the interactive map (site/public/data/) and
     Astro build-time static pages (site/src/data/generated/).

Usage:
  ../.venv/bin/python -sB scripts/generate_assets.py [--force] [--only tiles|cells|data]
"""

from __future__ import annotations

import argparse
import hashlib
import json
import os
import shutil
import subprocess
import sys
import time
from collections import Counter, defaultdict
from pathlib import Path
from statistics import median

import cv2 as cv
import numpy as np

SITE_DIR = Path(__file__).resolve().parents[1]
REPO_ROOT = SITE_DIR.parent
RECON_SRC = REPO_ROOT / "reconstruction" / "src"
sys.path.insert(0, str(RECON_SRC))

import chip  # noqa: E402
import cell_plates  # noqa: E402
import cell_reference  # noqa: E402
import cell_schematic  # noqa: E402

PUBLIC_DIR = SITE_DIR / "public"
TILES_DIR = PUBLIC_DIR / "tiles"
CELLS_OUT_DIR = PUBLIC_DIR / "cells"
DATA_OUT_DIR = PUBLIC_DIR / "data"
GEN_SRC_DATA_DIR = SITE_DIR / "src" / "data" / "generated"
MANIFEST_PATH = PUBLIC_DIR / ".asset-manifest.json"
WORK_DIR = Path("/tmp/pif-work/site-gen")

DIE_W = 33863
DIE_H = 29943
HALF_W = (DIE_W + 1) // 2  # 16932
HALF_H = (DIE_H + 1) // 2  # 14972
TILE_SIZE = 256
PIPELINE_VERSION = "1.0.0"


def file_sig(path: Path) -> str:
    st = path.stat()
    return f"{path.name}:{st.st_size}:{int(st.st_mtime)}"


def compute_signature(paths: list[Path], extra: str = "") -> str:
    h = hashlib.sha256()
    h.update(PIPELINE_VERSION.encode())
    h.update(extra.encode())
    for p in sorted(paths):
        h.update(file_sig(p).encode())
        h.update(b"\n")
    return h.hexdigest()[:16]


def load_manifest() -> dict:
    if MANIFEST_PATH.exists():
        try:
            return json.loads(MANIFEST_PATH.read_text())
        except Exception:
            return {}
    return {}


def save_manifest(manifest: dict) -> None:
    MANIFEST_PATH.parent.mkdir(parents=True, exist_ok=True)
    MANIFEST_PATH.write_text(json.dumps(manifest, indent=2, sort_keys=True) + "\n")


def run_vips_dzsave(input_path: Path, out_dir: Path, quality: int = 82) -> None:
    """Run libvips dzsave to produce 256x256 Google/Leaflet XYZ WebP tiles."""
    if out_dir.exists():
        shutil.rmtree(out_dir)
    out_dir.parent.mkdir(parents=True, exist_ok=True)
    cmd = [
        "vips",
        "dzsave",
        str(input_path),
        str(out_dir),
        "--layout",
        "google",
        "--tile-size",
        str(TILE_SIZE),
        "--overlap",
        "0",
        "--suffix",
        f".webp[Q={quality}]",
        "--background",
        "0",
    ]
    t0 = time.time()
    subprocess.run(cmd, check=True)
    # Remove vips metadata/blank files if present to keep deploy tidy
    for extra in (out_dir / "vips-properties.xml", out_dir / "blank.png", out_dir.parent / "vips-properties.xml"):
        if extra.exists():
            extra.unlink()
    dt = time.time() - t0
    tile_count = sum(1 for _ in out_dir.rglob("*.webp"))
    print(f"  [tiles] {out_dir.name}: {tile_count:,} WebP tiles generated in {dt:.1f}s")


def fit_global_affines(gray_scans: list[np.ndarray]) -> dict[str, np.ndarray]:
    """Fit global 2D affine matrices mapping native 50x (x, y) -> 20x metal & 20x etched."""
    print("  [align] Sampling 5x5 control grid across die to fit global 20x affines...")
    xs = [4500, 10500, 16500, 22500, 28500]
    ys = [4500, 9500, 15000, 20500, 25500]
    w, h = 360, 360

    pts_src = {"metal20": [], "etched": []}
    pts_dst = {"metal20": [], "etched": []}

    for y in ys:
        for x in xs:
            try:
                _, coords = chip.photos(gray_scans, x, y, w, h)
            except Exception:
                continue
            for idx, key in enumerate(("metal20", "etched")):
                p, q, val = coords[idx]
                if val >= 0.40:
                    pts_src[key].append([float(x), float(y)])
                    pts_dst[key].append([float(p), float(q)])

    affines: dict[str, np.ndarray] = {}
    for key in ("metal20", "etched"):
        src_arr = np.array(pts_src[key], dtype=np.float64)
        dst_arr = np.array(pts_dst[key], dtype=np.float64)
        if len(src_arr) < 6:
            raise RuntimeError(f"Too few anchor points ({len(src_arr)}) for {key}")
        M, inliers = cv.estimateAffine2D(
            src_arr, dst_arr, method=cv.RANSAC, ransacReprojThreshold=2.5
        )
        assert M is not None, f"Failed to estimate affine for {key}"
        pred = (src_arr @ M[:, :2].T) + M[:, 2]
        err = np.linalg.norm(pred - dst_arr, axis=1)
        inlier_mask = inliers.ravel().astype(bool)
        med_err = float(np.median(err[inlier_mask]))
        max_err = float(np.max(err[inlier_mask]))
        print(
            f"  [align] {key}: {int(inlier_mask.sum())}/{len(src_arr)} inliers, "
            f"median residual {med_err:.2f} px (20x) / {med_err/0.361:.1f} px (50x), "
            f"max {max_err:.2f} px (20x)"
        )
        affines[key] = M
    return affines


def generate_tiles(manifest: dict, force: bool, gray_scans_cache: list | None) -> list | None:
    scan_metal = chip.scan_path("metal")
    scan_metal20 = chip.scan_path("metal20")
    scan_etched = chip.scan_path("etched")
    script_path = Path(__file__).resolve()

    sig_metal = compute_signature([scan_metal, script_path], "metal:Q82")
    sig_metal20 = compute_signature([scan_metal, scan_metal20, script_path], "metal20:Q84")
    sig_etched = compute_signature([scan_metal, scan_metal20, scan_etched, script_path], "etched:Q84")

    need_metal = force or manifest.get("tiles_metal") != sig_metal or not (TILES_DIR / "metal" / "0" / "0" / "0.webp").exists()
    need_metal20 = force or manifest.get("tiles_metal20") != sig_metal20 or not (TILES_DIR / "metal20" / "0" / "0" / "0.webp").exists()
    need_etched = force or manifest.get("tiles_etched") != sig_etched or not (TILES_DIR / "etched" / "0" / "0" / "0.webp").exists()

    if not (need_metal or need_metal20 or need_etched):
        print("[tiles] All 3 tile pyramids up-to-date, skipping.")
        return gray_scans_cache

    if need_metal:
        print("[tiles] Generating 50x metal tile pyramid (z=0..8)...")
        run_vips_dzsave(scan_metal, TILES_DIR / "metal", quality=82)
        manifest["tiles_metal"] = sig_metal
        save_manifest(manifest)

    if need_metal20 or need_etched:
        if gray_scans_cache is None:
            print("[tiles] Loading grayscale scans for global 20x affine registration...")
            gray_scans_cache = [chip.scan(k) for k in ("metal", "metal20", "etched")]
        affines = fit_global_affines(gray_scans_cache)
        WORK_DIR.mkdir(parents=True, exist_ok=True)

        for key, need, sig, src_path in (
            ("metal20", need_metal20, sig_metal20, scan_metal20),
            ("etched", need_etched, sig_etched, scan_etched),
        ):
            if not need:
                continue
            print(f"[tiles] Warping and tiling aligned {key} ({HALF_W}x{HALF_H}, z=0..7)...")
            t0 = time.time()
            # Map half-res pixel (x_h, y_h) -> native 50x center (2*x_h + 0.5, 2*y_h + 0.5) -> layer (u, v)
            M50 = affines[key]
            M_half = np.zeros((2, 3), dtype=np.float64)
            M_half[:, :2] = M50[:, :2] * 2.0
            M_half[:, 2] = M50[:, :2] @ np.array([0.5, 0.5]) + M50[:, 2]

            color_img = cv.imread(str(src_path), cv.IMREAD_COLOR)
            warped = cv.warpAffine(
                color_img,
                M_half,
                (HALF_W, HALF_H),
                flags=cv.INTER_CUBIC | cv.WARP_INVERSE_MAP,
                borderMode=cv.BORDER_CONSTANT,
                borderValue=(0, 0, 0),
            )
            del color_img
            tmp_tif = WORK_DIR / f"aligned_{key}.tif"
            cv.imwrite(str(tmp_tif), warped)
            del warped
            print(f"  [warp] {key} warped in {time.time() - t0:.1f}s")
            run_vips_dzsave(tmp_tif, TILES_DIR / key, quality=84)
            tmp_tif.unlink(missing_ok=True)
            manifest[f"tiles_{key}"] = sig
            save_manifest(manifest)

    return gray_scans_cache


def load_typed_instances() -> list[dict]:
    records = chip.read_csv("cell-instances.csv")
    for r in records:
        r["x"] = int(r["x"])
        r["y"] = int(r["y"])
        r["width"] = int(r["width"])
        r["height"] = int(r["height"])
    return records


def generate_cells(manifest: dict, force: bool, gray_scans_cache: list | None) -> list | None:
    inputs = [
        chip.base / "cell-catalog.csv",
        chip.base / "cell-instances.csv",
        chip.base / "devices.csv",
        chip.base / "ports.csv",
        RECON_SRC / "cell_plates.py",
        RECON_SRC / "cell_schematic.py",
        RECON_SRC / "cell_reference.py",
        Path(__file__).resolve(),
    ]
    sig = compute_signature(inputs, "cells:v1")
    cells_meta_path = GEN_SRC_DATA_DIR / "cells.json"

    if not force and manifest.get("cells") == sig and cells_meta_path.exists() and CELLS_OUT_DIR.exists():
        print("[cells] Cell plates, SVGs, and metadata up-to-date, skipping.")
        return gray_scans_cache

    print("[cells] Generating plates, SVGs, and metadata for all 109 canonical cell types...")
    t0 = time.time()
    records = load_typed_instances()
    ports_by_cell = chip.by_cell("ports")
    devices_by_cell = chip.by_cell("devices")

    grouped: dict[str, list[dict]] = defaultdict(list)
    by_id: dict[str, dict] = {}
    for r in records:
        grouped[r["cell_type"]].append(r)
        by_id[r["cell_id"]] = r

    refs = {k: r for k, r in by_id.items() if k == r["template_id"]}

    if gray_scans_cache is None:
        print("  [cells] Loading grayscale scans for local template alignment...")
        gray_scans_cache = [chip.scan(k) for k in ("metal", "metal20", "etched")]

    bank = {}
    for k, r in refs.items():
        boxes = cell_plates.windows(r, devices_by_cell[k])
        if len(boxes) > 1:
            bank[k] = (None, [chip.photos(gray_scans_cache, *box)[1] for box in boxes])
        else:
            bank[k] = chip.photos(gray_scans_cache, *boxes[0])

    print("  [cells] Cropping color RGB plates from all 3 scans...")
    images_rgb = cell_plates.colours(refs, bank, devices_by_cell)

    CELLS_OUT_DIR.mkdir(parents=True, exist_ok=True)
    GEN_SRC_DATA_DIR.mkdir(parents=True, exist_ok=True)

    ordered_names = sorted(
        grouped,
        key=lambda k: (
            cell_reference.category(k),
            {"INV_X1": 0, "INV_X2": 1, "INV_X2_B": 2, "INV_WIDE": 3}.get(k, 4),
            k,
        ),
    )

    cells_data = []
    file_count = 0

    for name in ordered_names:
        group = grouped[name]
        ref = by_id[group[0]["template_id"]]
        ref_id = ref["cell_id"]
        pins = cell_reference.pins_for(ref, ports_by_cell)
        stats = Counter(r["silicon_status"] for r in group)
        w, h = ref["width"], ref["height"]
        if chip.orientations.index(ref["orientation"]) & 4:
            w, h = h, w

        photos = images_rgb[ref_id]
        devs = devices_by_cell[ref_id]
        tall = bool(len(photos[0]) > 1.5 * photos[0].shape[1])

        plates_info = {}
        for key, idx, label in cell_reference.layers:
            data, pw, ph = cell_plates.plate(photos[idx], ref, pins, devs)
            fname = f"{name}_{key}.png"
            (CELLS_OUT_DIR / fname).write_bytes(data)
            file_count += 1
            plates_info[key] = {
                "src": f"/cells/{fname}",
                "width": pw,
                "height": ph,
                "label": label,
            }

        diagrams_info = {}
        for key, drawing in (
            ("layout", cell_plates.layout(ref, devs, cell_schematic.aliases(pins, devs))),
            (
                "schematic",
                None if stats["unmodeled_custom"] else cell_schematic.schematic(ref, pins, devs),
            ),
        ):
            if not drawing:
                continue
            data, pw, ph = drawing
            fname = f"{name}_{key}.svg"
            (CELLS_OUT_DIR / fname).write_bytes(data)
            file_count += 1
            caption = (
                "Proposed device rows"
                if key == "layout"
                else "Proposed circuit" if len(devs) > 1 else "Proposed logic only"
            )
            diagrams_info[key] = {
                "src": f"/cells/{fname}",
                "width": pw,
                "height": ph,
                "caption": caption,
            }

        metal_vals = [float(r["metal_ncc"]) for r in group]
        etch_vals = [float(r["etched_ncc"]) for r in group]

        pin_entries = []
        for label, direction, raw, port_obj in pins:
            pin_entries.append(
                {
                    "label": label,
                    "direction": direction,
                    "raw": raw,
                    "net": port_obj["net"] if port_obj else "",
                    "description": cell_reference.description(name, label, direction, raw),
                }
            )

        inst_entries = [
            {
                "id": r["cell_id"],
                "x": r["x"],
                "y": r["y"],
                "w": r["width"],
                "h": r["height"],
                "orientation": r["orientation"],
                "metalNcc": round(float(r["metal_ncc"]), 4),
                "etchedNcc": round(float(r["etched_ncc"]), 4),
                "status": r["silicon_status"],
                "wiring": r["internal_wiring"],
                "notes": r.get("notes", ""),
            }
            for r in sorted(group, key=lambda item: item["cell_id"])
        ]

        cells_data.append(
            {
                "cellType": name,
                "category": cell_reference.categories[cell_reference.category(name)],
                "categoryIndex": cell_reference.category(name),
                "templateId": ref_id,
                "templateX": ref["x"],
                "templateY": ref["y"],
                "width": w,
                "height": h,
                "tall": tall,
                "deviceCount": len(devs),
                "instanceCount": len(group),
                "function": cell_reference.function(name, ref),
                "verified": stats["verified"],
                "obstructed": stats["obstructed"],
                "unmodeledCustom": stats["unmodeled_custom"],
                "medianMetalNcc": round(median(metal_vals), 5),
                "minMetalNcc": round(min(metal_vals), 5),
                "medianEtchedNcc": round(median(etch_vals), 5),
                "minEtchedNcc": round(min(etch_vals), 5),
                "plates": plates_info,
                "diagrams": diagrams_info,
                "pins": pin_entries,
                "instances": inst_entries,
            }
        )

    payload = {
        "categories": list(cell_reference.categories),
        "totalTypes": len(cells_data),
        "totalInstances": len(records),
        "cells": cells_data,
    }
    cells_meta_path.write_text(json.dumps(payload, separators=(",", ":")))
    manifest["cells"] = sig
    save_manifest(manifest)
    print(f"  [cells] Generated {file_count} plates/SVGs for {len(cells_data)} cell types in {time.time() - t0:.1f}s")
    return gray_scans_cache


def generate_data(manifest: dict, force: bool) -> None:
    inputs = [
        chip.base / "cell-catalog.csv",
        chip.base / "cell-instances.csv",
        chip.base / "devices.csv",
        chip.base / "ports.csv",
        chip.base / "connections.csv",
        chip.base / "routes.csv",
        chip.base / "memories.json",
        chip.base / "pads.csv",
        Path(__file__).resolve(),
    ]
    sig = compute_signature(inputs, "data:v1")

    core_path = DATA_OUT_DIR / "map-core.json"
    routes_path = DATA_OUT_DIR / "map-routes.json"
    nets_path = DATA_OUT_DIR / "map-nets.json"
    stats_path = GEN_SRC_DATA_DIR / "stats.json"

    if (
        not force
        and manifest.get("data") == sig
        and core_path.exists()
        and routes_path.exists()
        and nets_path.exists()
        and stats_path.exists()
    ):
        print("[data] Map and site JSON bundles up-to-date, skipping.")
        return

    print("[data] Compiling compact JSON bundles from reconstruction/ tables...")
    t0 = time.time()
    DATA_OUT_DIR.mkdir(parents=True, exist_ok=True)
    GEN_SRC_DATA_DIR.mkdir(parents=True, exist_ok=True)

    catalog = chip.read_csv("cell-catalog.csv")
    instances = load_typed_instances()
    devices = chip.read_csv("devices.csv")
    ports = chip.read_csv("ports.csv")
    connections = chip.read_csv("connections.csv")
    routes = chip.read_csv("routes.csv")
    memories = chip.read_json("memories.json")
    pads = chip.read_csv("pads.csv")

    state_ids = set(memories["cell_roles"]["state_ids"])

    # 1. Cell types index
    cell_types = []
    type_to_idx = {}
    for idx, row in enumerate(catalog):
        ctype = row["cell_type"]
        type_to_idx[ctype] = idx
        cell_types.append(
            {
                "t": ctype,
                "c": row["category"],
                "f": row["function"],
                "w": int(row["width"]),
                "h": int(row["height"]),
                "n": int(row["instances"]),
                "r": row["template_id"],
            }
        )

    # 2. Cells array: [id, typeIdx, x, y, w, h, orient, isState, metalNcc, etchNcc, notes]
    cells_compact = []
    for r in instances:
        cells_compact.append(
            [
                r["cell_id"],
                type_to_idx[r["cell_type"]],
                r["x"],
                r["y"],
                r["width"],
                r["height"],
                r["orientation"],
                1 if r["cell_id"] in state_ids else 0,
                round(float(r["metal_ncc"]), 3),
                round(float(r["etched_ncc"]), 3),
                r.get("notes", ""),
            ]
        )

    # 3. Pads
    pads_compact = [
        {
            "kind": r["kind"],
            "pin": r["pin"],
            "label": " ".join(r["label"].split()),
            "x": int(r["x"]),
            "y": int(r["y"]),
        }
        for r in pads
    ]

    # 4. Memories
    ram_xs = [int(r["x"]) for r in memories["ram_sites"]]
    ram_ys = [int(r["y"]) for r in memories["ram_sites"]]
    ram_bounds = {
        "name": "SRAM (32×32)",
        "x1": min(ram_xs) - 180,
        "y1": min(ram_ys) - 180,
        "x2": max(ram_xs) + 180,
        "y2": max(ram_ys) + 180,
    }
    memories_compact = {
        "romBounds": memories["rom_bounds"],
        "ramBounds": ram_bounds,
        "ramSites": [[int(r["x"]), int(r["y"]), 1 if r["matched"] else 0] for r in memories["ram_sites"]],
        "romSites": [[int(r["x"]), int(r["y"]), 1 if r["weak"] else 0] for r in memories["rom_sites"]],
        "matrixGrid": [[int(r["x"]), int(r["y"])] for r in memories["matrix_grid"]],
        "processorMatrix": [[int(r["x"]), int(r["y"]), int(r["w"]), int(r["h"])] for r in memories["processor_matrix"]],
    }

    # Subsystems / landmarks for quick navigation
    regions = [
        {"id": "rcp-si", "name": "RCP Serial Interface", "x1": 14500, "y1": 18500, "x2": 20800, "y2": 25500, "desc": "230+ cells: serial shift, counter, decode, response"},
        {"id": "joybus-gen", "name": "Joybus / Polling Generation", "x1": 19300, "y1": 9000, "x2": 29500, "y2": 18500, "desc": "518 cells: controllers 1–4, cartridge, bit-timing & registers"},
        {"id": "polling-read", "name": "Polling Read / SM5 Bus", "x1": 14500, "y1": 9000, "x2": 19300, "y2": 18500, "desc": "315 cells: MD0–MD10 read array, PV/PU receivers"},
        {"id": "boot-rom", "name": "Boot ROM (2 KB)", "x1": 9540, "y1": 21350, "x2": 14130, "y2": 25200, "desc": "Decoded N64 IPL1/IPL2 boot ROM + row/column decoders"},
        {"id": "sm5-rom", "name": "SM5 Program ROM", "x1": 5880, "y1": 20910, "x2": 8160, "y2": 24720, "desc": "Decoded Sharp SM5 4-bit microcontroller program ROM"},
        {"id": "sram", "name": "Shared SRAM (1,024 bits)", "x1": ram_bounds["x1"], "y1": ram_bounds["y1"], "x2": ram_bounds["x2"], "y2": ram_bounds["y2"], "desc": "32×32 static RAM shared between RCP SI and SM5"},
        {"id": "cic-compare", "name": "CIC / Northeast Registers", "x1": 21000, "y1": 4000, "x2": 30000, "y2": 9000, "desc": "Northeast timing, reset, CIC comparison & east-of-RAM lanes"},
        {"id": "sm5-core", "name": "SM5 Core & Matrix", "x1": 4000, "y1": 7500, "x2": 14500, "y2": 20500, "desc": "Sharp SM5 processor core, ALU matrix, and perimeter taps"},
    ]

    # Count driver-load pairs
    internal_pairs = {
        (r["from_cell"], r["from_port"], r["to_cell"], r["to_port"])
        for r in connections
        if r["interpretation"] == "internal proposal"
    }

    counts = {
        "cells": len(instances),
        "logicCells": len(instances) - len(state_ids),
        "stateCells": len(state_ids),
        "cellTypes": len(catalog),
        "devices": len(devices),
        "ports": len(ports),
        "connections": len(connections),
        "driverLoadPairs": len(internal_pairs),
        "routes": len(routes),
        "pads": len(pads),
        "ramBits": len(memories["ram_sites"]),
        "romSites": len(memories["rom_sites"]),
        "matrixSamples": len(memories["matrix_grid"]),
    }

    map_core = {
        "meta": {
            "width": DIE_W,
            "height": DIE_H,
            "tileSize": TILE_SIZE,
            "worldScale": 256,  # 2^8 = 256 native px per L.CRS.Simple unit
            "maxNativeZoom": {"metal": 8, "metal20": 7, "etched": 7},
            "counts": counts,
        },
        "cellTypes": cell_types,
        "cells": cells_compact,
        "pads": pads_compact,
        "memories": memories_compact,
        "regions": regions,
    }
    core_path.write_text(json.dumps(map_core, separators=(",", ":")))

    # 5. Routes grouped by net
    layer_names = ["metal", "underpass", "poly"]
    layer_idx = {k: i for i, k in enumerate(layer_names)}
    routes_by_net: dict[str, list] = defaultdict(list)
    for r in routes:
        net = r["net"]
        l_code = layer_idx.get(r["layer"], 0)
        inferred = 1 if (r["dashed"] == "1" or r["status"] != "traced") else 0
        routes_by_net[net].append(
            [int(r["x1"]), int(r["y1"]), int(r["x2"]), int(r["y2"]), l_code, inferred]
        )

    map_routes = {
        "layers": layer_names,
        "nets": dict(routes_by_net),
    }
    routes_path.write_text(json.dumps(map_routes, separators=(",", ":")))

    # 6. Netlist (ports by cell + drivers/loads/ports by net)
    dir_map = {"in": 0, "out": 1, "inout": 2}
    by_cell: dict[str, list] = defaultdict(list)
    by_net_ports: dict[str, list] = defaultdict(list)

    for p in ports:
        dcode = dir_map.get(p["direction"], 3)
        px = int(p["x"]) if p["x"] else 0
        py = int(p["y"]) if p["y"] else 0
        by_cell[p["cell"]].append([p["port"], dcode, p["net"], p["raw"], px, py, p["status"]])
        if p["net"]:
            by_net_ports[p["net"]].append([p["cell"], p["port"], dcode, px, py])

    by_net_drivers: dict[str, list] = defaultdict(list)
    by_net_loads: dict[str, list] = defaultdict(list)
    seen_drv: dict[str, set] = defaultdict(set)
    seen_load: dict[str, set] = defaultdict(set)

    for c in connections:
        net = c["net"]
        if not net:
            continue
        if c["from_cell"]:
            dkey = (c["from_cell"], c["from_port"])
            if dkey not in seen_drv[net]:
                seen_drv[net].add(dkey)
                fx = int(c["from_x"]) if c["from_x"] else 0
                fy = int(c["from_y"]) if c["from_y"] else 0
                by_net_drivers[net].append([c["from_cell"], c["from_port"], fx, fy])
        if c["to_cell"]:
            lkey = (c["to_cell"], c["to_port"], c["interpretation"])
            if lkey not in seen_load[net]:
                seen_load[net].add(lkey)
                tx = int(c["to_x"]) if c["to_x"] else 0
                ty = int(c["to_y"]) if c["to_y"] else 0
                by_net_loads[net].append([c["to_cell"], c["to_port"], tx, ty, c["interpretation"]])

    all_nets = sorted(set(by_net_ports) | set(by_net_drivers) | set(by_net_loads))
    by_net = {}
    for net in all_nets:
        by_net[net] = {
            "d": by_net_drivers.get(net, []),
            "l": by_net_loads.get(net, []),
            "p": by_net_ports.get(net, []),
        }

    map_nets = {
        "dirs": ["in", "out", "inout", "unknown"],
        "byCell": dict(by_cell),
        "byNet": by_net,
    }
    nets_path.write_text(json.dumps(map_nets, separators=(",", ":")))

    # 7. Site-wide stats for Astro build-time pages
    cat_counts = Counter(row["category"] for row in catalog)
    cat_instances = Counter()
    for row in catalog:
        cat_instances[row["category"]] += int(row["instances"])

    stats_payload = {
        "die": {"width": DIE_W, "height": DIE_H},
        "counts": counts,
        "uniqueNets": len(all_nets),
        "routeNets": len([k for k in routes_by_net if k]),
        "categories": [
            {
                "name": cat,
                "types": cat_counts[cat],
                "instances": cat_instances[cat],
            }
            for cat in cell_reference.categories
        ],
        "regions": regions,
        "pads": pads_compact,
    }
    stats_path.write_text(json.dumps(stats_payload, indent=2) + "\n")

    manifest["data"] = sig
    save_manifest(manifest)
    sizes = [
        f"{p.name}={p.stat().st_size / 1024:.0f}KB"
        for p in (core_path, routes_path, nets_path)
    ]
    print(f"  [data] Built bundles ({', '.join(sizes)}) in {time.time() - t0:.1f}s")


def main() -> None:
    parser = argparse.ArgumentParser(description="Generate static assets for PIF-NUS Astro site.")
    parser.add_argument("--force", action="store_true", help="Rebuild all requested targets regardless of cache.")
    parser.add_argument(
        "--only",
        choices=("all", "tiles", "cells", "data"),
        default="all",
        help="Build only a specific target group.",
    )
    args = parser.parse_args()

    manifest = load_manifest()
    gray_scans_cache = None

    t_start = time.time()
    if args.only in ("all", "tiles"):
        gray_scans_cache = generate_tiles(manifest, args.force, gray_scans_cache)
    if args.only in ("all", "cells"):
        gray_scans_cache = generate_cells(manifest, args.force, gray_scans_cache)
    if args.only in ("all", "data"):
        generate_data(manifest, args.force)

    print(f"[generate_assets] Done in {time.time() - t_start:.1f}s.")


if __name__ == "__main__":
    main()
