"""Unified integrity validator for the single-store PIF-NUS reconstruction."""

from collections import Counter

from chip import read_csv, read_json, scan_path
from route_audit import audit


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
        f'{len(routes)} routes (0 dashed)'
    )


if __name__ == '__main__':
    main()
