"""Static full-die overview rendered purely from the unified reconstruction store."""

import csv
import io
import json
import math
import subprocess
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont, ImageOps
from PIL.PngImagePlugin import PngInfo

base = Path(__file__).resolve().parent
root = base.parent
sys.path.insert(0, str(root / 'reconstruction' / 'src'))
from chip import read_csv, read_json, scan_path  # noqa: E402

photo = scan_path('metal')
raw = subprocess.check_output(['djpeg', '-scale', '1/8', str(photo)])
die = ImageOps.colorize(
    ImageOps.autocontrast(Image.open(io.BytesIO(raw)).convert('L'), cutoff=1),
    '#090f19',
    '#77818a',
)
w, h = die.size
bg = '#0b131e'
im = Image.new('RGB', (w, h + 505), bg)
im.paste(die, (0, 270))
d = ImageDraw.Draw(im, 'RGBA')

GOLD = '#ffbf48'
PINK = '#ff7bc5'
GREEN = '#66efad'
CYAN = '#44e8ff'
CYAN_RGBA = (68, 232, 255, 209)
CRIMSON = '#ff3b5c'
LAVENDER = '#b7b9ff'


def pt(x, y):
    return round(int(x) / 8), 270 + round(int(y) / 8)


def text(x, y, s, size, color='white', bold=False, anchor='lm'):
    font_name = 'Arial Bold.ttf' if bold else 'Arial.ttf'
    font = ImageFont.truetype(f'/System/Library/Fonts/Supplemental/{font_name}', size)
    d.text((x, y), s, color, font=font, anchor=anchor)


def outline(x, y, ww, hh):
    d.rectangle([pt(x, y), pt(x + ww, y + hh)], outline=LAVENDER, width=3)


def draw_segment(a, b, dashed, color, width):
    if not dashed:
        d.line([a, b], color, width)
        return
    dx, dy = b[0] - a[0], b[1] - a[1]
    span = math.hypot(dx, dy)
    if span == 0:
        return
    step = 0.0
    while step < span:
        end = min(step + 6.0, span)
        p = (round(a[0] + dx * step / span), round(a[1] + dy * step / span))
        q = (round(a[0] + dx * end / span), round(a[1] + dy * end / span))
        d.line([p, q], color, width)
        step += 12.0


# 1. Load unified tables
placements = read_csv('cell-instances.csv')
silicon = {r['cell_id']: r for r in placements}
devices = read_csv('devices.csv')
ports_rows = read_csv('ports.csv')
edges = read_csv('connections.csv')
route_rows = read_csv('routes.csv')
mem = read_json('memories.json')
pads = read_csv('pads.csv')

state_ids = set(mem['cell_roles']['state_ids'])
pad_site_ids = set(mem['cell_roles']['pad_site_ids'])
pad_input_ids = set(mem['cell_roles']['pad_input_ids'])

# 2. Draw background lavender layouts (processor matrix, survey cores, open outlines)
for r in mem['processor_matrix']:
    outline(r['x'], r['y'], r['w'], r['h'])
for r in mem['matrix_grid']:
    x, y = pt(r['x'], r['y'])
    d.ellipse((x - 2, y - 1, x + 2, y + 1), fill=LAVENDER)
for r in mem['repeated_cores_survey']:
    d.rectangle([pt(r['x'], r['y']), pt(r['x'] + r['w'], r['y'] + r['h'])], outline='#c3cafa', width=4)
for r in mem['open_outlines']:
    outline(r['x'], r['y'], r['w'], r['h'])

# 3. Draw all unified routes from reconstruction/routes.csv
routes_meta = {}
dashed_count = 0
for r in route_rows:
    x1, y1, x2, y2 = int(r['x1']), int(r['y1']), int(r['x2']), int(r['y2'])
    dashed = r.get('dashed') == '1' or r.get('status') == 'visually-blocked'
    if dashed:
        dashed_count += 1
    key = f'{x1},{y1},{x2},{y2},{int(dashed)}'
    a, b = pt(x1, y1), pt(x2, y2)
    routes_meta[key] = (a, b, dashed)
    draw_segment(a, b, dashed, CYAN_RGBA, 3)

# 4. Draw cells from reconstruction/cell-instances.csv + pad-site devices from devices.csv
custom_ids = set()
conditional_ends = set()


def cell_style(cid):
    site = silicon[cid]
    status = site['silicon_status']
    if status == 'unmodeled_custom':
        custom_ids.add(cid)
        return None if cid.startswith('IO') else bg, CRIMSON, 3
    color = PINK if cid in state_ids else GOLD
    if status == 'obstructed' or site['internal_wiring'] == 'unverified':
        conditional_ends.add(cid)
        return bg, color, 3
    return color, bg, 2


receiver_sites = {}
readout_sites = []
pad_site_types = {
    'PAD_DRIVE', 'PAD_PROTECT_8', 'PAD_PROTECT_9', 'PAD_PROTECT_27',
    'PAD_BIDIR', 'PAD_DIO', 'PAD_RC', 'PAD_RESET', 'PAD_TX_FINGERS',
    'PAD_TX_CONTROL', 'RC4W', 'RC4E', 'RC4L', 'RC4R',
}
for dev in devices:
    cid = dev['cell']
    if cid not in ('MD4Q1', 'MD4Q2') and silicon[cid]['cell_type'] in pad_site_types:
        receiver_sites.setdefault(cid, []).append(pt(dev['x'], dev['y']))
    if cid.startswith('MD') and (cid.endswith('F') or 'Q' in cid) and dev['channel'] == 'n':
        readout_sites.append((int(dev['x']), int(dev['y'])))
    if cid.startswith(('EIO', 'JBTX')) or cid in (
        'WIA', 'WIB', 'WIC', 'WID', 'WIS', 'WIP', 'WIQ', 'WIR', 'MKP', 'MKQ', 'MLUP', 'MLUD',
    ):
        receiver_sites.setdefault(cid, []).append(pt(dev['x'], dev['y']))

for cid in pad_input_ids:
    sites = receiver_sites.get(cid, [])
    if len(sites) == 4:
        receiver_sites[cid] = [
            tuple(round((a + b) / 2) for a, b in zip(sites[j], sites[j + 1]))
            for j in (0, 2)
        ]

gates = registers = 0
for r in placements:
    cid = r['cell_id']
    is_reg = cid in state_ids
    is_custom = r['silicon_status'] == 'unmodeled_custom'
    gates += int(not is_reg and not is_custom)
    registers += int(is_reg)
    if cid in pad_site_ids and cid in receiver_sites:
        cell_style(cid)
        continue
    x, y, ww, hh = int(r['x']), int(r['y']), int(r['width']), int(r['height'])
    box = (*pt(x, y), *pt(x + ww, y + hh))
    fill, outline_color, stroke = cell_style(cid)
    stroke = min(stroke, max(1, (min(box[2] - box[0], box[3] - box[1]) - 1) // 2))
    d.rectangle(box, fill=fill, outline=outline_color, width=stroke)

for x, y in readout_sites:
    d.rectangle([pt(x - 32, y - 10), pt(x + 32, y + 10)], outline=GOLD, width=1)

for cid, sites in receiver_sites.items():
    fill, edge, _ = cell_style(cid)
    r_sz = 4 if cid[-1] in 'AB' else 5
    for x, y in sites:
        d.rectangle((x - r_sz, y - r_sz, x + r_sz, y + r_sz), fill=fill, outline=edge, width=2)

# 5. Draw ROM bounds, ROM sites, RAM sites & columns from reconstruction/memories.json
for b in mem['rom_bounds']:
    d.rectangle([pt(b['x1'], b['y1']), pt(b['x2'], b['y2'])], fill=(65, 236, 163, 78), outline=GREEN, width=6)
    text(*pt((b['x1'] + b['x2']) // 2, (b['y1'] + b['y2']) // 2), b['name'], 59, GREEN, True, 'mm')

ram_matched = 0
ram_tentative = 0
for r in mem['ram_sites']:
    x, y = pt(r['x'], r['y'])
    if r['matched']:
        ram_matched += 1
        d.rectangle((x - 4, y - 4, x + 4, y + 4), fill=LAVENDER)
    else:
        ram_tentative += 1
        d.rectangle((x - 5, y - 5, x + 5, y + 5), fill=bg, outline=LAVENDER, width=2)

rom_weak = 0
for r in mem['rom_sites']:
    x, y = pt(r['x'], r['y'])
    if r['weak']:
        rom_weak += 1
        d.rectangle((x - 2, y - 4, x + 2, y + 4), fill=bg, outline=LAVENDER)
    else:
        d.rectangle((x - 2, y - 6, x + 2, y + 6), fill=bg)
        d.rectangle((x - 1, y - 4, x + 1, y + 4), fill=LAVENDER)

for r in mem['rom_gaps']:
    x, y = pt(r['x'], r['y'])
    d.rectangle((x - 2, y - 5, x + 2, y + 5), fill=bg, outline=LAVENDER)

for r in mem['ram_columns']:
    for sx, sy in ((r['left_x'], r['left_y']), (r['right_x'], r['right_y'])):
        x, y = pt(sx, sy)
        d.ellipse((x - 2, y - 2, x + 2, y + 2), fill=LAVENDER, outline=bg)

# 6. Draw pads from reconstruction/pads.csv
for r in pads:
    x, y = int(r['x']), int(r['y'])
    if r['kind'] == 'controller_window':
        def pad_pt(t, offset=0):
            return pt(x + offset, y - t) if y < 4500 else pt(x + t, y + offset)
        for t in (700, 1300):
            d.rectangle([pad_pt(t + 550 if y < 4500 else t, -850), pad_pt(t if y < 4500 else t + 550, 850)], outline=LAVENDER, width=3)
        u, v = pad_pt(1275)
        d.rounded_rectangle((u - 67, v - 25, u + 67, v + 25), 8, fill=bg)
        text(u, v, r['label'], 41, LAVENDER, True, 'mm')
    else:
        u, v = pt(x, y)
        d.rounded_rectangle((u - 119, v - 31, u + 119, v + 31), 9, fill=bg, outline=LAVENDER, width=2)
        text(u, v, r['label'], 39, LAVENDER, True, 'mm')

# 7. Compute live header counts from ports.csv & connections.csv
ports_map = {(r['cell'], r['port']): r for r in ports_rows}
inputs = {k: r for k, r in ports_map.items() if r['direction'] == 'in'}
external = {
    (r['to_cell'], r['to_port'])
    for r in edges
    if r['interpretation'] in ('SM5 tap', 'pad contact', 'local supply', 'ROM periphery') and r['to_cell']
}
external = {k for k in external if ports_map[k]['direction'] != 'inout'}
links = {
    f"{r['from_cell']},{r['from_port']},{r['to_cell']},{r['to_port']}"
    for r in edges
    if r['interpretation'] == 'internal proposal'
}
driven = {tuple(k.split(',')[2:]) for k in links}
undriven = inputs.keys() - driven - external


def count_kind(kind):
    return len({(r['to_cell'], r['to_port']) for r in edges if r['interpretation'] == kind} & undriven)


untraced = count_kind('source outside model or unknown')
blocked = count_kind('visually-blocked')
stubs = count_kind('physical stub')
assert untraced + blocked + stubs == len(undriven)

# 8. Header, legend & footer
text(85, 92, 'PIF-NUS    /    Reverse engineering coverage', 84, 'white', True)
text(w - 85, 65, f'{len(links):,} proposed driver–load pairs', 54, '#bbcad5', True, 'rm')
summary = (
    f'{len(inputs):,} inputs   /   {len(driven):,} cell-driven   /   '
    f'{len(external):,} core, pad or rail   /   {blocked} blocked   /   '
    f'{stubs} stub{"s" if stubs != 1 else ""}   /   {untraced} untraced'
)
text(w - 85, 126, summary, 40, '#bbcad5', False, 'rm')

legend = [
    (85, GOLD, f'{gates:,} logic / pass cells'),
    (960, PINK, f'{registers} state candidates'),
    (1810, CYAN, f'{len(routes_meta):,} traced segments'),
    (2550, GREEN, '2 decoded ROMs'),
    (3230, CRIMSON, f'{len(custom_ids)} unmodeled custom'),
]
for lx, col, label in legend:
    d.rounded_rectangle((lx, 175, lx + 54, 229), 8, fill=None if col == CRIMSON else col, outline=col, width=6)
    text(lx + 76, 202, label, 52)

footer = (
    f'Unified store    /    {len(placements):,} verified cells    /    '
    f'{len(routes_meta):,} route segments ({dashed_count} dashed)'
)
text(85, h + 350, footer, 49, 'white', True)
text(
    85,
    h + 435,
    f'Lavender layouts    /    {len(mem["matrix_grid"])} matrix samples    /    '
    f'ROM {len(mem["rom_sites"])} sites, {rom_weak} weak, {len(mem["rom_gaps"])} gap    /    '
    f'RAM {ram_matched:,} matches, {ram_tentative} tentative (hollow)',
    49,
    LAVENDER,
)

meta = PngInfo()
meta.add_text('cells', ' '.join(sorted(silicon)), zip=True)
meta.add_text('pairs', str(len(links)))
meta.add_text('inputs', str(len(inputs)))
meta.add_text('driven', str(len(driven)))
meta.add_text('external_inputs', str(len(external)))
meta.add_text('blocked_inputs', str(blocked))
meta.add_text('stub_inputs', str(stubs))
meta.add_text('untraced_inputs', str(untraced))
meta.add_text('obstructed_segments', str(dashed_count))
meta.add_text('routes', ' '.join(sorted(routes_meta)), zip=True)

out = base / 'PIF-coverage.png'
im.save(out, pnginfo=meta)
print(
    f'Full die · {gates} logic / pass cells, {registers} state candidates, '
    f'{len(links)} driver–load pairs, {len(routes_meta)} route segments ({dashed_count} dashed)'
)
