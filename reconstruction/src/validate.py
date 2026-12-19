"""Unified integrity validator for the single-store PIF-NUS reconstruction."""

from collections import Counter, defaultdict
from itertools import product

from chip import read_csv, read_json, scan_path
from route_audit import audit


# The catalog specifies logical order. Device numbers and physical order
# can both be reversed on a reflected instance.
FORMULAS = {
    'AOI21': ('Y = ¬(IN1 ∨ (IN2 ∧ IN3))', lambda a, b, c: not (a or (b and c))),
    'AOI21_BAR': ('Y = ¬((IN1 ∧ IN2) ∨ IN3)', lambda a, b, c: not ((a and b) or c)),
    'OAI21': ('Y = ¬(IN1 ∧ (IN2 ∨ IN3))', lambda a, b, c: not (a and (b or c))),
    'AO22': ('Y = (IN1 ∧ IN2) ∨ (IN3 ∧ IN4)', lambda a, b, c, d: (a and b) or (c and d)),
    'AOI22': ('Y = ¬((IN1 ∧ IN2) ∨ (IN3 ∧ IN4))', lambda a, b, c, d: not ((a and b) or (c and d))),
}
FORMULAS['AOI21_RX'] = FORMULAS['AOI21_BAR']


def check_logic(cell, kind, switches, pins):
    """Propagate both rails through conducting devices, including AO22's inverter."""
    count = 4 if kind in ('AO22', 'AOI22') else 3
    assert all(p['kind'] == kind for p in pins.values()), f'{cell} inconsistent port kind'
    inputs = [pins[f'in{i}']['raw'] for i in range(1, count + 1)]
    output = pins['out']['raw']
    formula = FORMULAS[kind][1]
    for bits in product((False, True), repeat=count):
        values = dict(zip(inputs, bits), vdd=True, vss=False)
        changed = True
        while changed:
            changed = False
            for d in switches:
                if values.get(d['gate']) != (d['channel'] == 'n'):
                    continue
                a, b = d['a'], d['b']
                if b in values:
                    a, b = b, a
                if a not in values:
                    continue
                if b in values:
                    assert values[a] == values[b], f'{cell} rail conflict at {bits}'
                else:
                    values[b] = values[a]
                    changed = True
        assert values.get(output) == formula(*bits), (
            f'{cell} {kind} catalog mismatch at {bits}: {values.get(output)} vs {formula(*bits)}'
        )


def check_input_paths(cell, rows, pins):
    """Walk backwards from observable terminals, stopping at ideal supplies.

    A channel passes data either way. Its gate can affect either terminal,
    but a terminal cannot drive the gate. This is structural reachability,
    independent of the phases required to sensitize a particular path.
    """
    sources = defaultdict(set)
    for d in rows:
        a, b = d['a'], d['b']
        sources[a].add(b)
        sources[b].add(a)
        if d['channel'] in ('p', 'n', 'pass'):
            sources[a].add(d['gate'])
            sources[b].add(d['gate'])
    live = set()
    todo = [p['raw'] for p in pins.values() if p['direction'] in ('out', 'inout')]
    while todo:
        node = todo.pop()
        if node in live:
            continue
        live.add(node)
        if node not in ('vdd', 'vss'):
            todo.extend(sources[node])
    for name, p in pins.items():
        if p['direction'] == 'in':
            assert p['raw'] in live, f"Dead input {cell}.{name}: {p['raw']}"


def check_devices(instances, catalog, devices, ports):
    by_cell = defaultdict(list)
    pins = defaultdict(dict)
    for d in devices:
        by_cell[d['cell']].append(d)
    for p in ports:
        pins[p['cell']][p['port']] = p

    for row in catalog:
        kind = row['cell_type']
        if kind in FORMULAS:
            assert row['function'] == FORMULAS[kind][0], f'Unexpected {kind} catalog formula'

    checked = 0
    for cell in sorted(set(instances) | set(by_cell)):
        kind = instances.get(cell, {}).get('cell_type')
        rows = by_cell[cell]
        if kind in FORMULAS:
            check_logic(cell, kind, rows, pins[cell])
            checked += 1
        if not rows:
            continue
        # Include pass switches and passive terminals (RAM write paths,
        # pad sense resistors and protection elements). Macro-only cells
        # have no device list. Raw names are local to the cell.
        terminals = Counter(n for d in rows for n in {d['a'], d['b']})
        raw = {p['raw'] for p in pins[cell].values()}
        gates = set()
        for d in rows:
            if d['channel'] not in ('p', 'n', 'pass'):
                continue
            g = d['gate']
            gates.add(g)
            other = terminals[g] - int(g in (d['a'], d['b']))
            assert g and (other or g in raw or g in ('vdd', 'vss')), (
                f"Floating gate {cell}.{d['device']}: {g}"
            )
        for name, p in pins[cell].items():
            assert p['raw'] in terminals or p['raw'] in gates, (
                f"Phantom port {cell}.{name}: {p['raw']}"
            )
        check_input_paths(cell, rows, pins[cell])
    return checked


def main():
    catalog = read_csv('cell-catalog.csv')
    instances = read_csv('cell-instances.csv')
    devices = read_csv('devices.csv')
    ports = read_csv('ports.csv')
    connections = read_csv('connections.csv')
    nets = read_json('nets.json')
    routes = read_csv('routes.csv')
    memories = read_json('memories.json')
    pads = read_csv('pads.csv')

    # 1. Scans exist
    for key in ('metal', 'metal20', 'etched'):
        p = scan_path(key)
        assert p.exists(), f'Missing scan: {p}'

    # 2. Cell catalog & instances consistency
    cat_types = {r['cell_type'] for r in catalog}
    inst_by_id = {}
    for r in instances:
        cid = r['cell_id']
        assert cid not in inst_by_id, f'Duplicate cell_id: {cid}'
        assert r['cell_type'] in cat_types, f'Unknown cell_type {r["cell_type"]} on {cid}'
        assert r['silicon_status'] == 'verified', f'Unverified cell {cid}: {r["silicon_status"]}'
        assert r['internal_wiring'] == 'modeled', f'Unmodeled wiring {cid}: {r["internal_wiring"]}'
        assert int(r['width']) > 0 and int(r['height']) > 0, f'Invalid dims on {cid}'
        inst_by_id[cid] = r

    type_counts = Counter(r['cell_type'] for r in instances)
    for r in catalog:
        assert int(r['instances']) == type_counts[r['cell_type']], (
            f'Catalog count mismatch for {r["cell_type"]}: {r["instances"]} vs {type_counts[r["cell_type"]]}'
        )

    valid_cells = set(inst_by_id) | {'MD4Q1', 'MD4Q2'}

    # 3. Devices belong to valid cells
    for d in devices:
        assert d['cell'] in valid_cells, f'Device on unknown cell {d["cell"]}'

    # 4. Ports & connections & nets.json consistency
    ports_map = {}
    for p in ports:
        assert p['cell'] in valid_cells, f'Port on unknown cell {p["cell"]}'
        key = (p['cell'], p['port'])
        assert key not in ports_map, f'Duplicate port {key}'
        ports_map[key] = p

    checked = check_devices(inst_by_id, catalog, devices, ports)
    indexed = {(p['cell'], p['port']): p for net, group in nets.items() for p in group if p['net'] == net}
    assert sum(map(len, nets.values())) == len(ports) and indexed == ports_map, 'Stale nets.json ports'
    for r in connections:
        for side in ('from', 'to'):
            key = (r[side + '_cell'], r[side + '_port'])
            if key[0]:
                assert key in ports_map, f'Unknown connection port {key}'
                assert ports_map[key]['net'] == r['net'], f'Connection net mismatch on {key}'

    inputs = {k for k, r in ports_map.items() if r['direction'] == 'in'}
    external = {
        (r['to_cell'], r['to_port'])
        for r in connections
        if r['interpretation'] in ('SM5 tap', 'pad contact', 'local supply', 'ROM periphery') and r['to_cell']
    }
    external = {k for k in external if ports_map[k]['direction'] != 'inout'}
    driven = {
        (r['to_cell'], r['to_port'])
        for r in connections
        if r['interpretation'] == 'internal proposal'
    }
    undriven = inputs - driven - external
    untraced = {(r['to_cell'], r['to_port']) for r in connections if r['interpretation'] == 'source outside model or unknown'} & undriven
    blocked = {(r['to_cell'], r['to_port']) for r in connections if r['interpretation'] == 'visually-blocked'} & undriven
    stubs = {(r['to_cell'], r['to_port']) for r in connections if r['interpretation'] == 'physical stub'} & undriven
    assert not untraced, f'Untraced inputs: {len(untraced)}'
    assert not blocked, f'Blocked inputs: {len(blocked)}'
    assert stubs == undriven, f'Unclassified undriven inputs: {undriven - stubs}'

    # Every port net appears in nets.json
    port_nets = {p['net'] for p in ports if p['net']}
    assert port_nets <= set(nets.keys()), f'Ports missing from nets.json: {len(port_nets - set(nets.keys()))}'

    # 5. Unified routes.csv checks
    dashed = 0
    for r in routes:
        x1, y1, x2, y2 = int(r['x1']), int(r['y1']), int(r['x2']), int(r['y2'])
        assert (x1, y1) != (x2, y2), f'Zero-length route: {r}'
        if r['dashed'] == '1':
            dashed += 1
    assert dashed == 0, f'Unexpected dashed routes: {dashed}'

    route_stats = audit()
    gap_counts = {
        key: route_stats[key]
        for key in (
            'route_only_nets', 'unnamed_segs', 'long_missing_nets', 'split_nets',
            'unreached_ports_any', 'unreached_ports_same_net', 'untouched_cells',
        )
        if route_stats[key]
    }
    if gap_counts:
        raise AssertionError(f'Route audit failed: {gap_counts}')

    # 6. Unified memories & pads checks
    assert len(memories['ram_sites']) == 1024
    assert len(memories['rom_sites']) == 786
    assert len(memories['matrix_grid']) == 513
    assert len(pads) == 24

    print(
        f'VALIDATE PASS · {len(instances)} cells ({len(catalog)} types) · '
        f'{len(devices)} devices · {len(ports)} ports ({len(driven)} driven, '
        f'{len(external)} external, {len(stubs)} stub, 0 blocked, 0 untraced) · '
        f'{len(routes)} routes (0 dashed) · 0 floating gates, 0 phantom ports, 0 dead inputs, '
        f'{checked} catalog truth tables (0 mismatches)'
    )


if __name__ == '__main__':
    main()
