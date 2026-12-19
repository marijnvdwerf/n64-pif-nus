"""Generate the offline PIF-NUS silicon reference from audited placements."""

from collections import Counter, defaultdict
from html import escape
from statistics import median
from chip import base, by_cell, orientations, root, serialize
from cell_plates import colours, layout, plate
from cell_schematic import schematic, aliases

categories = (
    "Basic logic gates",
    "Compound logic gates",
    "Storage elements",
    "Pass / Mux / Readout cells",
    "I/O & Pad cells",
    "Memory / Custom",
)
layers = (
    ("metal", 0, "50× metal"),
    ("metal20", 1, "20× metal"),
    ("etched", 2, "20× etched"),
)


def category(n):
    if n.startswith(("INV_", "NAND", "NOR")):
        return 0
    if n.startswith(("AOI", "AO2", "OAI", "XOR", "XNOR")):
        return 1
    if n == "CORE_FOLDED":
        return 2
    if n.startswith(("DFF", "DLATCH", "CLOCK", "DETECTOR")):
        return 2
    if n.startswith(("TG_", "MD", "RAM_PASS")):
        return 3
    if n.startswith(("PAD", "RC4")):
        return 4
    return 5


def function(n, ref):
    if n == "INV_BOOT_A":
        return "Y = ¬IN1. The first drain drives the second gate and one column select."
    if n == "INV_BOOT_B":
        return "Y = ¬IN1. The second drain drives the opposite column select."
    if n == "NAND2_PARALLEL":
        return "Y = ¬(IN1 ∧ IN2). Two mirrored series n paths share the output strap."
    if n.startswith("INV_"):
        return "Y = ¬IN1"
    if n.startswith(("NAND", "NOR")):
        op = " ∧ " if n.startswith("NAND") else " ∨ "
        return (
            "Y = ¬("
            + op.join("IN" + str(i + 1) for i in range(int(n.split("_")[0][-1])))
            + ")"
        )
    if n == "AO22":
        return "Y = (IN1 ∧ IN2) ∨ (IN3 ∧ IN4)"
    if n == "AOI411":
        return "Proposed Y = ¬(IN1 ∨ IN6 ∨ (IN2 ∧ IN3 ∧ IN4 ∧ IN5))"
    if n.startswith("AOI"):
        groups = {"AOI21": "12", "AOI31": "13"}.get(n, n.split("_")[0][3:])
        j, terms = 1, []
        for size in map(int, groups):
            term = " ∧ ".join("IN" + str(i) for i in range(j, j + size))
            terms.append("(" + term + ")" if size > 1 else term)
            j += size
        return "Y = ¬(" + " ∨ ".join(terms) + ")"
    if n == "OAI21_RX":
        return "Y = ¬((IN1 ∨ IN2) ∧ IN3). The center drain return is separate from the n island."
    if n.startswith("OAI"):
        return (
            "Y = ¬(IN1 ∧ (IN2 ∨ IN3))" if n == "OAI21" else "Y = ¬((IN1 ∨ IN2) ∧ IN3)"
        )
    if n.startswith("MD_READ_BANK"):
        return (
            "Select and data jointly connect populated ME lines "
            + ", ".join(n.split("_")[-1])
            + " to the common return."
        )
    if n.startswith("RAM_PASS"):
        return (
            "Select "
            + n[-1]
            + " couples the two bit lines to the A and B collectors. Switch polarity is unresolved."
        )
    if n.startswith("DFF"):
        return {
            "DFF_STD": "Clocked data storage with control and complementary buffers.",
            "DFF_EXT": "Extended register with auxiliary control and local feedback. Return order is provisional.",
            "DFF_COMPACT": "Short clocked data path with complementary outputs.",
        }[n] + " Active edge unresolved."
    if n in ("PAD_PROTECT_8","PAD_PROTECT_9","PAD_PROTECT_27"):
        return "Folded series strip with a bias gate and two analog clamp banks. Bias polarity and impedance inferred."
    if n == "PAD_TX_CONTROL":
        return "Offset return to two control arms. Enable function provisional."
    if n == "PAD_TX_FINGERS":
        return "Two control leads to six switches on a common pad. Rail order inferred."
    if n.startswith("PAD_PROTECT"):
        return (
            "Protection bank at candidate pin "
            + n.split("_")[-1]
            + ". Internal ties unresolved."
        )
    if n.startswith("RAM_WORD"):
        return (
            "Two adjacent word-line restorers on the "
            + ("west" if n.endswith("L") else "east")
            + " side of the aisle. Shared five-literal discharge drawn once on the west. Channel polarity and reset phase unresolved."
        )
    if n.startswith("DETECTOR_"):
        return "Clocked input and keeper share a folded return to the output inverter. Phase and stack order inferred."
    if n.startswith("CORE_"):
        return {
            "CORE_TRACKS": "Parallel through tracks. No isolated inverter body on etch.",
            "CORE_COMB": "Four staggered gates and an end finger. Proposed Y = ¬(IN1 ∨ (IN2 ∧ IN3 ∧ IN4 ∧ IN5)).",
            "CORE_FOLDED": "Two cascaded five-stripe storage sections. IN2 is data. IN1/IN3 and IN4/IN5 are the two proposed phase pairs. Keeper order inferred.",
            "CORE_DOUBLE": "Two combs separated by a continuous central rail.",
            "CORE_DOUBLE_LONG": "Extended double comb at the SM5 perimeter.",
            "CORE_EF": "XNOR2 with split middle and separate restoring inverter.",
            "CORE_FB5077": "XNOR2 with local restoring inverter. Y = IN1 ⊕ IN2.",
            "CORE_E5374": "Cascaded folded storage on opposed phases. Common active-high clear inferred on IN4.",
            "CORE_END": "Single ring beside a clipped strap at the core perimeter.",
        }.get(n, ref["source_ref"].capitalize() + ".")
    return {
        "XOR2": "Y = IN1 ⊕ IN2. The NOR feedback controls the split p branch.",
        "XNOR2": "Y = ¬(IN1 ⊕ IN2) with separate middle nodes.",
        "TG_MUX": "Complementary pass pairs. SEL high selects IN2, low selects IN1 under the proposed polarity.",
        "DLATCH": "Level-sensitive storage with opposing enables, control and complementary outputs.",
        "CLOCK_FEEDBACK": "Clocked feedback with hold and toggle arms. D marks the tick input. Phase and keeper order inferred.",
        "MD_READ_PAIR": "Series select and data fingers connect the selected bus to the common return.",
        "MD10D": "Y = ¬(IN2 ∧ ¬(D ∧ IN1)). West feeds cross a stain.",
        "PAD_RX_A": "Y = ¬(IN1 ∨ IN2) at the split receiver input.",
        "PAD_RX_B": "Y = ¬(IN1 ∧ IN2) at the split auxiliary input.",
        "PAD_RX_X": "Y = ¬IN1 on the main receive arm.",
        "PAD_RX_Y": "Y = ¬IN1 on the auxiliary receive arm.",
        "PAD_TX": "First complementary Joybus transmit pair. Offset drain feeds the split control stage.",
        "PAD_PRE": "Output predriver with opposing fingers. Rail order conditional.",
        "PAD_FINAL": "Response driver with eight p and four n fingers. Upper supply inferred.",
        "PAD_DRIVE": "Four p and two n fingers on a common predriver fork. Rail assignments inferred.",
        "PAD_INPUT": "Input sense stage with separated complementary devices.",
        "PAD_RESTORE": "Restoring inverter after pad sensing.",
        "PAD_BIDIR": "Two p doublets on a guard strap and one n doublet on a control lead. Folded sense strip to receiver. Rail order inferred.",
        "PAD_DIO": "Split drive pair and two sense stages. Rail order inferred.",
        "PAD_RC": "Cold reset. Split drive pair and opposed sense stages. Bias inferred.",
        "PAD_RESET": "Button receiver. Two opposed sense stages, polarity inferred.",
        "RAM_EDGE": "Proposed NOR pair with the inset drain feeding the neighboring NOR input.",
        "RAM_RETURN": "Cascaded return inverters. The intermediate drain feeds the neighboring gate. Strobe phase inferred.",
        "RAM_SENSE": "IN9 enables access. IN3/4 and IN5/6 select core and SI writes. IN7/8 and IN10/11 select core and SI reads. Switch order inferred.",
        "RIB5CORE": "Passive tap at the fifth B line. Driver direction unresolved.",
        "ROM_BYTE": "RAM and restored ROM arms share an output inverter. S7 precharge and select polarity inferred.",
        "ROM_ROW": "Paired inverters drive opposite row rails. BRD0 has a short north lead. Rail polarity inferred.",
        "RC4PAD": "Candidate pin 4 electrode for RC timing.",
        "RC4W": "Two p doublets on the outer guard strap. Bias inferred.",
        "RC4E": "Controlled n doublet and the folded sense strip.",
        "RC4L": "Inner sense track leading toward PR2.",
        "RC4R": "Two-stage control track to the n arm.",
    }[n]


def pins_for(ref, ports):
    result = []
    for p in ports[ref["cell_id"]]:
        if p["raw"].endswith("_probe") or "survey anchor" in p["feature"]:
            continue
        label = {
            "clock": "CLK",
            "out": "Y",
            "hi": "Q",
            "lo": "QN",
            "control": "CTL",
            "enable": "EN",
            "enable_n": "EN_N",
        }.get(p["port"], p["port"].upper())
        result.append((label, p["direction"], p["raw"], p))
    if not result and ref["cell_type"].startswith("INV_"):
        return [("IN1", "in", "inferred", None), ("Y", "out", "inferred", None)]
    return result or [("PROBE", "unknown", "survey only", None)]


def description(name, label, direction, raw):
    if label == "PROBE":
        return "Survey window. No assigned electrical pin."
    if raw == "inferred":
        return "Proposed inverter " + ("input." if direction == "in" else "output.")
    roles = {
        "CLK": "Clock input",
        "D": "Data input",
        "Q": "True output",
        "QN": "Complementary output",
        "CTL": "Control input",
        "CTL_A": "First control tap",
        "CTL_B": "Second control tap",
        "SEL": "Select input",
        "SEL_N": "Complementary select",
        "RAIL": "Common return",
        "EN": "Enable",
        "EN_N": "Complementary enable",
        "PAD": "Pad electrode",
    }
    if label == "Y" and name.startswith(("INV", "NOR", "NAND", "AOI", "OAI")):
        role = "Inverted output"
    elif name.startswith("MD_READ") and label == "IN1":
        role = "Row select"
    elif name.startswith("MD_READ") and label.startswith("OUT"):
        role = "Read bus " + label[-1]
    elif name.startswith("MD_READ") and label.startswith("DATA"):
        role = "Data gate " + label[-1]
    elif name.startswith("RAM_PASS") and label == "IN1":
        role = "Column select"
    else:
        role = roles.get(
            label,
            {"in": "Input", "out": "Output", "inout": "Bidirectional line"}.get(
                direction, direction
            ),
        )
    return f"{role} ({raw})."


def outputs(records, bank):
    views = root / "views"
    ports = by_cell("ports")
    grouped = defaultdict(list)
    by_id = {}
    for r in records:
        grouped[r["cell_type"]].append(r)
        by_id[r["cell_id"]] = r
    devices = by_cell("devices")
    refs = {k: r for k, r in by_id.items() if k == r["template_id"]}
    images_rgb = colours(refs, bank, devices)
    catalog, files, cards = [], {}, []
    for name in sorted(
        grouped,
        key=lambda k: (
            category(k),
            {"INV_X1": 0, "INV_X2": 1, "INV_X2_B": 2, "INV_WIDE": 3}.get(k, 4),
            k,
        ),
    ):
        group = grouped[name]
        ref = by_id[group[0]["template_id"]]
        assert all(r["template_id"] == ref["cell_id"] for r in group)
        pins = pins_for(ref, ports)
        stats = Counter(r["silicon_status"] for r in group)
        w, h = ref["width"], ref["height"]
        if orientations.index(ref["orientation"]) & 4:
            w, h = h, w
        row = dict(
            cell_type=name,
            category=categories[category(name)],
            template_id=ref["cell_id"],
            width=w,
            height=h,
            instances=len(group),
            function=function(name, ref),
            pins=" ".join(k + "=" + d for k, d, _, _ in pins),
        )
        for status in ("verified", "obstructed", "unmodeled_custom"):
            row[status] = stats[status]
        images, scores = [], []
        ref_id = ref["cell_id"]
        photos = images_rgb[ref_id]
        devs = devices[ref_id]
        for key, index, label in layers:
            if key != "metal20":
                field = key + "_ncc"
                values = [float(r[field]) for r in group]
                row["median_" + field] = f"{median(values):.5f}"
                row["min_" + field] = f"{min(values):.5f}"
                scores.append((median(values), min(values)))
            path = views / "cells" / f"{name}_{key}.png"
            files[path], pw, ph = plate(photos[index], ref, pins, devs)
            row[key + "_png"] = str(path.relative_to(root))
            src = path.relative_to(views)
            images.append(
                f'<figure><figcaption>{label}</figcaption><a href="{src}"><img loading="lazy" src="{src}" width="{pw}" height="{ph}" alt="{name} · {label} · {ref["cell_id"]}"></a></figure>'
            )
        diagrams = []
        for key, drawing in [
            ("layout", layout(ref, devs, aliases(pins, devs))),
            (
                "schematic",
                None if stats["unmodeled_custom"] else schematic(ref, pins, devs),
            ),
        ]:
            row[key + "_svg"] = ""
            if not drawing:
                continue
            path = views / "cells" / f"{name}_{key}.svg"
            files[path], pw, ph = drawing
            row[key + "_svg"] = str(path.relative_to(root))
            src = path.relative_to(views)
            caption = (
                "Proposed device rows"
                if key == "layout"
                else "Proposed circuit" if len(devs) > 1 else "Proposed logic only"
            )
            diagrams.append(
                f'<figure class="drawing"><figcaption>{caption}</figcaption><a href="{src}"><img loading="lazy" src="{src}" width="{pw}" height="{ph}" alt="{name} · {caption}"></a></figure>'
            )
        catalog.append(row)
        pinrows = []
        for k, d, v, _ in pins:
            pinrows.append(
                f'<tr><th scope="row">{escape(k)}</th><td>{escape(description(name,k,d,v))}</td></tr>'
            )
        items = []
        for r in group:
            status = r["silicon_status"]
            title = (
                f"({r['x']}, {r['y']}) · {r['orientation']} · metal NCC {r['metal_ncc']} · "
                f"etch NCC {r['etched_ncc']} · {status} · wiring {r['internal_wiring']}"
            )
            if r["notes"]:
                title += " · " + r["notes"]
            key = escape(r["cell_id"])
            items.append(
                f'<span id="site-{key}" class="{status}" title="{escape(title)}">{key}</span>'
            )
        counts = ", ".join(
            f"{stats[k]} {label}"
            for k, label in [
                ("verified", "verified"),
                ("obstructed", "obstructed"),
                ("unmodeled_custom", "custom"),
            ]
            if stats[k]
        )
        (mm, mmin), (em, emin) = scores
        summary = (
            f"{len(group)} {'instance' if len(group)==1 else 'instances'} ({counts}) · "
            f"median NCC {mm:.3f} metal / {em:.3f} etch · min {mmin:.3f} / {emin:.3f}"
        )
        if len(group) == 1:
            summary += " · reference only"
        cards.append(f"""<article>
<h3 id="{name}">{name}</h3>
<p>{escape(row['function'])} &nbsp; {w} × {h} px · Reference {ref['cell_id']}</p>
<div class="plates"><div class="photos{' tall' if len(photos[0])>1.5*photos[0].shape[1] else ''}">{''.join(images)}</div>
<div class="data"><table><thead><tr><th>I/O</th><th>Description</th></tr></thead><tbody>{''.join(pinrows)}</tbody></table><p>{summary}</p></div></div>
{''.join(diagrams)}
<p class="instances"><b>Instances:</b> {' '.join(items)} ({len(group)} total)</p>
<a href="#index">Contents</a>
</article>""")
    toc, sections = [], []
    for i, category_name in enumerate(categories):
        entries = [r for r in catalog if r["category"] == category_name]
        links = "".join(
            f'<li><a href="#{r["cell_type"]}">{r["cell_type"]}</a> ({r["instances"]})</li>'
            for r in entries
        )
        toc.append(f"<li>{escape(category_name)}<ul>{links}</ul></li>")
        sections.append(f"<h2>{escape(category_name)}</h2>")
        sections.extend(
            card for card, r in zip(cards, catalog) if r["category"] == category_name
        )
    html = (views / "cells-template.html").read_text()
    for key, value in [
        ("COUNT", len(catalog)),
        ("SITES", f"{len(records):,}"),
        ("TOC", "".join(toc)),
        ("CARDS", "".join(sections)),
    ]:
        html = html.replace("{{" + key + "}}", str(value))
    files[views / "pif_cells.html"] = html.encode()
    files[base / "cell-catalog.csv"] = serialize(catalog)
    return files
