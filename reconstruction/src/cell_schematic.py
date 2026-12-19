"""Draw the switch graph of each reference, preserving device identities."""

from collections import defaultdict
from cell_plates import Drawing, numbered


def aliases(pins, devices):
    nets = {}
    for label, _, raw, p in pins:
        if p:
            nets.setdefault(raw, label)
    for label, _, raw, p in pins:
        if p:
            nets.setdefault(p["net"].split("/")[-1], label)
    for d, k in numbered(devices):
        for label, direction, raw, p in pins:
            if (
                p
                and direction == "in"
                and label.startswith("IN")
                and d["device"] + "@" in p["device_centers"]
            ):
                nets.setdefault(d["gate"], label)
    return nets


def clusters(active):
    # Removing the common rails separates inverter stages. A transmission
    # pair shares two terminals and has no path to either supply.
    for ch in ("p", "n", "pass"):
        rail = {"p": "vdd", "n": "vss", "pass": ""}[ch]
        bank = [(d, k) for d, k in active if d["channel"] == ch]
        while bank:
            block = [bank.pop(0)]
            nodes = set()
            for d, _ in block:
                nodes.update((d["a"], d["b"]))
                nodes.discard(rail)
                for other in bank[:]:
                    if nodes.intersection([other[0]["a"], other[0]["b"]]):
                        block.append(other)
                        bank.remove(other)
            yield ch, rail, nodes, block


def reduce_network(block, start, end):
    """Series / parallel reduction with the original transistor at each leaf."""
    edges = [(d["a"], d["b"], ("device", d, k)) for d, k in block]

    def reverse(t):
        op, *children = t
        if op == "device":
            return t
        if op == "series":
            children.reverse()
        return (op, *(reverse(c) for c in children))

    def combine(op, children):
        return (
            op,
            *(leaf for t in children for leaf in (t[1:] if t[0] == op else [t])),
        )

    while len(edges) > 1:
        parallel = defaultdict(list)
        incident = defaultdict(list)
        for e in edges:
            a, b, t = e
            parallel[frozenset((a, b))].append(e)
            incident[a].append(e)
            incident[b].append(e)
        group = next((v for v in parallel.values() if len(v) > 1), None)
        if group:
            u, v, _ = group[0]
            merged = combine(
                "parallel", [t if a == u else reverse(t) for a, b, t in group]
            )
        else:
            c = next(
                (
                    n
                    for n, es in incident.items()
                    if n not in (start, end) and len(es) == 2
                ),
                None,
            )
            if c is None:
                raise ValueError((start, end, block))
            group = incident[c]
            (a, b, t), (d, e, z) = group
            u, v = (a if b == c else b), (e if d == c else d)
            merged = combine(
                "series", [t if b == c else reverse(t), z if d == c else reverse(z)]
            )
        edges = [e for e in edges if e not in group] + [(u, v, merged)]
    a, b, t = edges[0]
    assert {start, end} == {a, b}
    return t if a == start else reverse(t)


def networks(devices):
    active = [(d,k) for d,k in numbered(devices) if d["channel"] in ("n","p","pass")]
    if active and active[0][0]["cell"] in ("RC4W", "RC4E"):
        d = active[0][0]
        a, b = d["a"], d["b"]
        if d["channel"] == "p":
            a, b = b, a
        yield "arm", a, reduce_network(active, a, b), b
        return
    for p, k in active[:]:
        if p["channel"] != "p":
            continue
        for n, i in active:
            if n["channel"] == "n" and {n["a"], n["b"]} == {p["a"], p["b"]}:
                yield "pass", p["b"], (
                    "parallel",
                    ("device", p, k),
                    ("device", n, i),
                ), p["a"]
                active.remove((p, k))
                active.remove((n, i))
                break
    # A switched arm can share its node with a CMOS stack or another pass.
    for d, k in active:
        if d["channel"] == "pass" or (d["cell"].startswith("BPL") and d["device"].endswith("_pre")):
            yield "pass", d["a"], ("device", d, k), d["b"]
    groups = list(clusters([(d,k) for d,k in active if d["channel"] != "pass" and not (d["cell"].startswith("BPL") and d["device"].endswith("_pre"))]))
    for ch, rail, nodes, block in groups:
        if ch != "p":
            continue
        matches = [e for e in groups if e[0] == "n" and e[2] & nodes]
        if not matches and len(block) == 1 and rail not in (block[0][0]["a"], block[0][0]["b"]):
            yield "pass", block[0][0]["a"], ("device", *block[0]), block[0][0]["b"]
            continue
        (other,) = matches
        cross = nodes & other[2]
        if len(cross) == 1:
            (y,) = cross
            yield "cmos", y, reduce_network(block, "vdd", y), reduce_network(
                other[3], y, "vss"
            )
        else:
            assert len(cross) == 2 and len(block) == len(other[3]) == 1
            yield "pass", block[0][0]["b"], (
                "parallel",
                ("device", *block[0]),
                ("device", *other[3][0]),
            ), block[0][0]["a"]
    for ch, rail, nodes, block in groups:
        if ch == "n" and block[0][0]["cell"].startswith("RWDL") and len(block) == 5:
            start = block[-1][0]["b"]
            yield "read", start, reduce_network(block, start, rail), rail
        if ch == "n" and block[0][0]["cell"].startswith("RS") and len(block) == 2:
            # The precharge P and the two discharge devices share a line.
            assert any(q[0] == "p" and q[2] & nodes for q in groups)
    if not any(k == "p" for k, *_ in groups):
        for ch, rail, nodes, block in groups:
            if ch == "n":
                for d, k in block:
                    if d["b"] == "MD_return":
                        continue
                    (other,) = [(v, i) for v, i in block if v["a"] == d["b"]]
                    yield "read", d["a"], (
                        "series",
                        ("device", d, k),
                        ("device", *other),
                    ), other[0]["b"]


def measure(t):
    if t[0] == "device":
        return 134, 74
    sizes = [measure(c) for c in t[1:]]
    w, h = zip(*sizes)
    if t[0] == "series":
        return max(w), sum(h)
    return sum(w), max(h) + 20


def tag(s, x, y, t, right=False):
    w = max(28, len(t) * 8 + 13)
    a = x if right else x - w
    s.path(f"M{a} {y-10}h{w-6}l6 10-6 10h{-w+6}Z", 'fill="white"')
    s.label(a + w / 2 - 2, y, t, 12)


def mos(s, x, y, d, k, nets, show_input=True):
    # Vertical source/drain axis, insulated gate on the left.
    s.add(f'<g transform="translate({x} {y})">')
    if d["channel"] == "pass":
        s.wire((0, -37), (0, -14), (13, 12))
        s.wire((0, 14), (0, 37))
        s.circle(0, -14, 2, "white")
        s.circle(0, 14, 2, "white")
        s.path("M-25 0H2", 'stroke-dasharray="3 3"')
    else:
        s.circle(0, 0, 19, "white")
        s.wire((0, -37), (0, -12), (-4, -12), (-4, 12), (0, 12), (0, 37))
        s.wire((-9, -14), (-9, 14))
        s.wire((-26, 0), (-9, 0))
        if d["channel"] == "p":
            s.circle(-13, 0, 3.8, "white")
    s.label(23, 0, k, 12, "start")
    if show_input:
        s.label(-29, 0, nets[d["gate"]], 12, "end")
    s.add("</g>")


def branch(s, x, y, t, nets):
    w, h = measure(t)
    if t[0] == "device":
        mos(s, x, y + 37, *t[1:], nets)
    elif t[0] == "series":
        for c in t[1:]:
            branch(s, x, y, c, nets)
            y += measure(c)[1]
    else:
        offset = x - w / 2
        for c in t[1:]:
            u, v = measure(c)
            a = offset + u / 2
            b = y + (h - v) / 2
            s.wire((x, y), (x, y + 10), (a, y + 10), (a, b))
            s.wire((x, y + h), (x, y + h - 10), (a, y + h - 10), (a, b + v))
            branch(s, a, b, c, nets)
            offset += u
        s.circle(x, y + 10, 2)
        s.circle(x, y + h - 10, 2)


def switch_stage(s, x, y, item, nets):
    kind, a, t, z = item
    w, h = measure(t)
    if kind == "cmos":
        v, l = measure(z)
        span = max(w, v)
        x += span / 2 + 45
        y += 35
        s.label(x, y - 26, "VDD")
        s.wire((x - 5, y - 9), (x, y - 17), (x + 5, y - 9))
        s.wire((x, y - 17), (x, y))
        common = t[0] == z[0] == "device" and t[1]["gate"] == z[1]["gate"]
        if common:
            mos(s, x, y + 37, *t[1:], nets, False)
            mos(s, x, y + h + 26 + 37, *z[1:], nets, False)
            s.wire(
                (x - 26, y + 37),
                (x - 38, y + 37),
                (x - 38, y + h + 63),
                (x - 26, y + h + 63),
            )
            s.wire((x - 58, y + h + 13), (x - 38, y + h + 13))
            tag(s, x - 58, y + h + 13, nets[t[1]["gate"]])
            s.circle(x - 38, y + h + 13, 2.4)
        else:
            branch(s, x, y, t, nets)
        y += h
        s.wire((x, y), (x, y + 26))
        s.circle(x, y + 13, 2.4)
        s.wire((x, y + 13), (x + span / 2 - 18, y + 13))
        tag(s, x + span / 2 - 18, y + 13, nets[a], True)
        y += 26
        if not common:
            branch(s, x, y, z, nets)
        y += l
        s.wire((x, y), (x, y + 9))
        s.path(f"M{x-8} {y+9}h16l-8 9Z")
        s.label(x, y + 30, "VSS")
        return span + 110, h + l + 104
    x += w / 2 + 12
    y += 32
    s.label(x, y - 21, nets[a])
    s.wire((x, y - 12), (x, y))
    branch(s, x, y, t, nets)
    s.wire((x, y + h), (x, y + h + 12))
    s.label(x, y + h + 21, nets[z])
    return w + 30, h + 64


def logic(s, n, pins):
    ins = [k for k, d, *_ in pins if d == "in"]
    outs = [k for k, d, *_ in pins if d == "out"]
    if n in ("PAD_BIDIR","PAD_RC","PAD_RESET","PAD_DIO","PAD_TX_FINGERS","PAD_TX_CONTROL"):
        return 0, 0
    if n.startswith("RAM_PASS"):
        return 0, 0
    if n.startswith("PAD_"):
        n = {"PAD_RX_A": "NOR2", "PAD_RX_B": "NAND2"}.get(n, "INV")
    inv = n.startswith("INV")
    simple = n.startswith(("INV", "NAND", "NOR", "XOR", "XNOR"))
    if simple:
        h = max(54, (len(ins) - 1) * 30 + 22)
        y = h / 2 + 16
        x = 90
        or_gate = n.startswith(("NOR", "XOR", "XNOR"))
        if inv:
            s.path(f"M{x} {y-27}l54 27-54 27Z")
        elif or_gate:
            s.path(
                f"M{x-6} 16 Q{x+36} 16 {x+54} {y} Q{x+36} {y+h/2} {x-6} {y+h/2} Q{x+14} {y} {x-6} 16Z"
            )
            if "X" in n:
                s.path(f"M{x-13} 16Q{x+7} {y} {x-13} {y+h/2}")
        else:
            s.path(f"M{x} 16h20a34 {h/2} 0 0 1 0 {h}h-20Z")
        for i, k in enumerate(ins):
            b = y + 30 * (i - (len(ins) - 1) / 2)
            tag(s, 63, b, k)
            end = x - 6 + 10 * (1 - ((b - y) / (h / 2)) ** 2) if or_gate else x
            s.wire((63, b), (end, b))
        if n != "XOR2":
            s.circle(149, y, 4.7, "white")
        s.wire((144 if n == "XOR2" else 154, y), (181, y))
        tag(s, 181, y, "Y", True)
        return 226, h + 36
    if n.startswith("MD_READ"):
        return 0, 0
    # Compound gates use one stage per product or sum, with an inverted output.
    if n.startswith(("AOI", "OAI")):
        sizes = "12" if n in ("AOI21", "OAI21") else n.split("_")[0][3:]
        a = 0
        lines = []
        for size in map(int, sizes):
            y = 26 + 30 * (a + (size - 1) / 2)
            for i in range(size):
                b = 26 + 30 * (i + a)
                tag(s, 54, b, ins[i + a])
                s.wire((54, b), (86, b))
            a += size
            h = size * 30 - 6
            if size > 1:
                if n.startswith("AOI"):
                    s.path(f"M86 {y-h/2}h14a28 {h/2} 0 0 1 0 {h}h-14Z")
                else:
                    s.path(
                        f"M80 {y-h/2}Q112 {y-h/2} 128 {y}Q112 {y+h/2} 80 {y+h/2}Q96 {y} 80 {y-h/2}Z",
                        'fill="white"',
                    )
            lines.append((128 if size > 1 else 86, y))
        y = (lines[0][1] + lines[-1][1]) / 2
        h = lines[-1][1] - lines[0][1] + 24
        for x, b in lines:
            s.wire((x, b), (162, b))
        if n.startswith("AOI"):
            s.path(
                f"M151 {y-h/2}Q188 {y-h/2} 209 {y}Q188 {y+h/2} 151 {y+h/2}Q171 {y} 151 {y-h/2}Z",
                'fill="white"',
            )
        else:
            s.path(f"M162 {y-h/2}h14a33 {h/2} 0 0 1 0 {h}h-14Z")
        s.circle(214, y, 4.7, "white")
        s.wire((219, y), (242, y))
        tag(s, 242, y, "Y", True)
        return 286, 30 * a + 32
    h = 28 * max(len(ins), len(outs)) + 16
    s.path(f"M125 14h90v{h}h-90Z")
    s.label(170, 14 + h / 2, n.split("_")[0] if n != "TG_MUX" else "MUX", 14)
    for i, k in enumerate(ins):
        b = 36 + 28 * i
        tag(s, 101, b, k)
        s.wire((101, b), (125, b))
    for i, k in enumerate(outs):
        b = 36 + 28 * i
        tag(s, 239, b, k, True)
        s.wire((215, b), (239, b))
    return 370, h + 28


def schematic(ref, pins, devices):
    n = ref["cell_type"]
    s = Drawing()
    if n in ("RC4PAD", "RIB5CORE"):
        s.wire((20,31),(104,31))
        s.circle(104,31)
        s.label(122,31,"Pad electrode" if n == "RC4PAD" else "SM5 contact",align="start")
        return s.svg(n,300,65)
    if n in ("PAD_PROTECT_8","PAD_PROTECT_9","PAD_PROTECT_27"):
        # Analog banks are deliberately unsized. No diode polarity or
        # switching threshold can be read from a top-metal image.
        s.label(20,105,"PAD",align="start")
        s.wire((51,105),(128,105),(134,96),(144,114),(154,96),(164,114),(174,96),(180,105),(320,105))
        s.label(154,82,"R1")
        s.label(330,105,"Y",align="start")
        for y,dy,label,rail in [(105,-1,"E1–4","VDD"),(105,1,"E5","VSS")]:
            s.wire((87,y),(87,y+dy*19))
            s.path(f"M56 {y+dy*19}h62v{dy*25}h-62Z")
            s.label(87,y+dy*31,label,12)
            s.wire((87,y+dy*44),(87,y+dy*61))
            s.label(87,y+dy*73,rail)
        s.circle(87,105)
        s.circle(270,105)
        s.wire((270,105),(270,98))
        s.label(270,13,"VDD")
        mos(s,270,61,devices[0],"P1",{devices[0]["gate"]:"IN1"})
        s.label(222,160,"E = clamp bank",12)
        return s.svg(n,360,195)
    nets = aliases(pins, devices)
    for d, k in numbered(devices):
        for v in ("a", "b", "gate"):
            net = d[v]
            nets.setdefault(net, net.split("_", 1)[-1].upper())
    # Long local names are keyed to the actual model nodes below the drawing.
    key = []
    for net, label in list(nets.items()):
        if len(label) > 7:
            short = "L" + str(len(key) + 1)
            key.append(f"{short} = {label}")
            nets[net] = short
    symbol = Drawing()
    sw, sh = logic(symbol, n, pins)
    stages = []
    if any(d["channel"] == "resistor" for d in devices):
        fold = Drawing()
        fold.label(18,36,"PAD",align="start")
        fold.wire((52,36),(78,36),(85,27),(95,45),(105,27),(115,45),(125,27),(132,36),(174,36))
        fold.label(105,15,"R1")
        fold.label(183,36,"Y",align="start")
        stages.append((fold,220,70))
    for item in networks(devices):
        stage = Drawing()
        w, h = switch_stage(stage, 0, 0, item, nets)
        stages.append((stage, w, h))
    if not stages and not sw:
        return None
    if sw:
        stages.insert(0, (symbol, sw, sh))
    rows = [[]]
    for stage in stages:
        if sum(t[1] for t in rows[-1]) + stage[1] > 975 and rows[-1]:
            rows.append([])
        rows[-1].append(stage)
    y, width = 6, 0
    for row in rows:
        height = max(t[2] for t in row)
        x = 8
        for stage, w, h in row:
            s.add(
                f'<g transform="translate({x} {y+(height-h)/2})">'
                + "".join(stage.body)
                + "</g>"
            )
            x += w
        y += height + 14
        width = max(x + 8, width)
    body = "".join(s.body)
    for line in key:
        if ">" + line.split()[0] + "<" not in body:
            continue
        s.label(12, y, line, 13, "start")
        y += 20
    return s.svg(n + " · proposed switch circuit", width, y + 4)
