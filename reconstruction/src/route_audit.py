"""Objective geometric & naming audit of reconstruction/routes.csv vs ports.csv."""

import json
import math
import sys
from collections import Counter, defaultdict

from chip import read_csv

ALLOWED_SPECIAL_PREFIXES = ('supply/', 'memory/')
ALLOWED_SPECIAL_NETS = {'pad_ring'}


def is_special_net(net):
    return net in ALLOWED_SPECIAL_NETS or net.startswith(ALLOWED_SPECIAL_PREFIXES)


def dist_pt_seg(px, py, x1, y1, x2, y2):
    dx, dy = x2 - x1, y2 - y1
    if dx == 0 and dy == 0:
        return math.hypot(px - x1, py - y1)
    t = max(0.0, min(1.0, ((px - x1) * dx + (py - y1) * dy) / (dx * dx + dy * dy)))
    return math.hypot(px - (x1 + t * dx), py - (y1 + t * dy))


def count_components(segs, tol=30):
    n = len(segs)
    if n <= 1:
        return n
    parent = list(range(n))

    def find(i):
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    for i in range(n):
        ax1, ay1, ax2, ay2 = segs[i]
        for j in range(i + 1, n):
            bx1, by1, bx2, by2 = segs[j]
            if max(ax1, ax2) + tol < min(bx1, bx2) or max(bx1, bx2) + tol < min(ax1, ax2):
                continue
            if max(ay1, ay2) + tol < min(by1, by2) or max(by1, by2) + tol < min(ay1, ay2):
                continue
            if (
                dist_pt_seg(ax1, ay1, bx1, by1, bx2, by2) <= tol
                or dist_pt_seg(ax2, ay2, bx1, by1, bx2, by2) <= tol
                or dist_pt_seg(bx1, by1, ax1, ay1, ax2, ay2) <= tol
                or dist_pt_seg(bx2, by2, ax1, ay1, ax2, ay2) <= tol
            ):
                ri, rj = find(i), find(j)
                if ri != rj:
                    parent[ri] = rj
    return len({find(i) for i in range(n)})


def audit():
    inst = {r['cell_id']: r for r in read_csv('cell-instances.csv')}
    ports = read_csv('ports.csv')
    routes = read_csv('routes.csv')

    ports_by_net = defaultdict(list)
    for p in ports:
        if p['net']:
            ports_by_net[p['net']].append(p)

    routes_by_net = defaultdict(list)
    unnamed = 0
    for r in routes:
        if r['net']:
            routes_by_net[r['net']].append(r)
        else:
            unnamed += 1

    route_only = sorted(
        n for n in routes_by_net
        if n not in ports_by_net and not is_special_net(n)
    )
    route_only_segs = sum(len(routes_by_net[n]) for n in route_only)

    ports_only = sorted(set(ports_by_net) - set(routes_by_net))
    long_missing = []
    for n in ports_only:
        pts = [(int(float(p['x'])), int(float(p['y']))) for p in ports_by_net[n] if p['x'] and p['y']]
        if len(pts) >= 2:
            span = max(math.hypot(a[0] - b[0], a[1] - b[1]) for a in pts for b in pts)
            if span > 60:
                long_missing.append(n)

    split_nets = []
    for n, rs in routes_by_net.items():
        if n not in ports_by_net:
            continue
        segs = [(int(r['x1']), int(r['y1']), int(r['x2']), int(r['y2'])) for r in rs]
        c = count_components(segs, tol=30)
        if c > 1:
            split_nets.append((n, c))

    # Spatial grid for port & cell touch checks
    grid = defaultdict(list)
    parsed = []
    for idx, r in enumerate(routes):
        x1, y1, x2, y2 = int(r['x1']), int(r['y1']), int(r['x2']), int(r['y2'])
        parsed.append((x1, y1, x2, y2, r['net']))
        for gx in range(min(x1, x2) // 200 - 1, max(x1, x2) // 200 + 2):
            for gy in range(min(y1, y2) // 200 - 1, max(y1, y2) // 200 + 2):
                grid[(gx, gy)].append(idx)

    unreached_any = 0
    unreached_same = 0
    for p in ports:
        if not p['x'] or not p['y']:
            continue
        px, py = int(float(p['x'])), int(float(p['y']))
        d_any = d_same = 1e9
        for idx in grid.get((px // 200, py // 200), ()):
            x1, y1, x2, y2, rnet = parsed[idx]
            d = dist_pt_seg(px, py, x1, y1, x2, y2)
            if d < d_any:
                d_any = d
            if rnet == p['net'] and d < d_same:
                d_same = d
        if d_any > 35:
            unreached_any += 1
        if d_same > 35:
            unreached_same += 1

    untouched_cells = 0
    for cid, c in inst.items():
        x1, y1 = int(c['x']) - 15, int(c['y']) - 15
        x2, y2 = int(c['x']) + int(c['width']) + 15, int(c['y']) + int(c['height']) + 15
        touched = False
        seen = set()
        for gx in range(x1 // 200, x2 // 200 + 1):
            for gy in range(y1 // 200, y2 // 200 + 1):
                for idx in grid.get((gx, gy), ()):
                    if idx in seen:
                        continue
                    seen.add(idx)
                    rx1, ry1, rx2, ry2, _ = parsed[idx]
                    if max(rx1, rx2) >= x1 and min(rx1, rx2) <= x2 and max(ry1, ry2) >= y1 and min(ry1, ry2) <= y2:
                        for t in (0.0, 0.25, 0.5, 0.75, 1.0):
                            mx = rx1 + (rx2 - rx1) * t
                            my = ry1 + (ry2 - ry1) * t
                            if x1 <= mx <= x2 and y1 <= my <= y2:
                                touched = True
                                break
                        if touched:
                            break
                if touched:
                    break
            if touched:
                break
        if not touched:
            untouched_cells += 1

    return {
        'total_routes': len(routes),
        'route_only_nets': len(route_only),
        'route_only_segs': route_only_segs,
        'unnamed_segs': unnamed,
        'long_missing_nets': len(long_missing),
        'split_nets': len(split_nets),
        'unreached_ports_any': unreached_any,
        'unreached_ports_same_net': unreached_same,
        'untouched_cells': untouched_cells,
        'route_only_list': route_only,
    }


def main():
    res = audit()
    if '--json' in sys.argv:
        print(json.dumps(res, indent=2))
        return
    print(
        f"ROUTE AUDIT · total={res['total_routes']} · "
        f"route_only_nets={res['route_only_nets']} ({res['route_only_segs']} segs) · "
        f"unnamed={res['unnamed_segs']} · "
        f"long_missing_nets={res['long_missing_nets']} · "
        f"split_nets={res['split_nets']} · "
        f"unreached_ports={res['unreached_ports_any']} (same_net={res['unreached_ports_same_net']}) · "
        f"untouched_cells={res['untouched_cells']}"
    )


if __name__ == '__main__':
    main()
