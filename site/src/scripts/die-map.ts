import L from 'leaflet';

const BASE = import.meta.env.BASE_URL.replace(/\/$/, '');
const withBase = (p: string) => (p === '/' ? (BASE ? `${BASE}/` : '/') : `${BASE}${p}`);

// ---------- Types matching site/scripts/generate_assets.py ----------

interface CellTypeMeta {
  t: string;
  c: string;
  f: string;
  w: number;
  h: number;
  n: number;
  r: string;
}

type CompactCell = [string, number, number, number, number, number, string, number, number, number, string];

interface PadEntry {
  kind: string;
  pin: string;
  label: string;
  x: number;
  y: number;
}

interface RegionEntry {
  id: string;
  name: string;
  x1: number;
  y1: number;
  x2: number;
  y2: number;
  desc: string;
}

interface MapCoreData {
  meta: {
    width: number;
    height: number;
    tileSize: number;
    worldScale: number;
    maxNativeZoom: Record<string, number>;
    counts: Record<string, number>;
  };
  cellTypes: CellTypeMeta[];
  cells: CompactCell[];
  pads: PadEntry[];
  memories: {
    romBounds: Array<{ name: string; x1: number; y1: number; x2: number; y2: number }>;
    ramBounds: { name: string; x1: number; y1: number; x2: number; y2: number };
    ramSites: Array<[number, number, number]>;
    romSites: Array<[number, number, number]>;
    matrixGrid: Array<[number, number]>;
    processorMatrix: Array<[number, number, number, number]>;
  };
  regions: RegionEntry[];
}

type RouteSeg = [number, number, number, number, number, number];

interface MapRoutesData {
  layers: string[];
  nets: Record<string, RouteSeg[]>;
}

type CompactPort = [string, number, string, string, number, number, string];

interface NetRecord {
  d: Array<[string, string, number, number]>;
  l: Array<[string, string, number, number, string]>;
  p: Array<[string, string, number, number, number]>;
}

interface MapNetsData {
  dirs: string[];
  byCell: Record<string, CompactPort[]>;
  byNet: Record<string, NetRecord>;
}

interface CellObj {
  id: string;
  typeIdx: number;
  type: string;
  x: number;
  y: number;
  w: number;
  h: number;
  orient: string;
  isState: boolean;
  metalNcc: number;
  etchNcc: number;
  notes: string;
}

interface FlatRoute {
  x1: number;
  y1: number;
  x2: number;
  y2: number;
  layer: number;
  inferred: boolean;
  net: string;
}

type BaseLayerKey = 'metal' | 'metal20' | 'etched' | 'none';

const DIE_W = 33863;
const DIE_H = 29943;
const WORLD_SCALE = 256; // 2^8 native 50x px per Leaflet CRS.Simple unit
const BUCKET = 512;
const EMPTY_TILE_URI =
  'data:image/gif;base64,R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7';

function pxToLatLng(x: number, y: number): L.LatLng {
  return L.latLng(-y / WORLD_SCALE, x / WORLD_SCALE);
}

function latLngToPx(ll: L.LatLng): { x: number; y: number } {
  return { x: ll.lng * WORLD_SCALE, y: -ll.lat * WORLD_SCALE };
}

function esc(s: string): string {
  return s
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

function pointToSegDistSq(px: number, py: number, x1: number, y1: number, x2: number, y2: number): number {
  const dx = x2 - x1;
  const dy = y2 - y1;
  const lenSq = dx * dx + dy * dy;
  if (lenSq === 0) return (px - x1) * (px - x1) + (py - y1) * (py - y1);
  let t = ((px - x1) * dx + (py - y1) * dy) / lenSq;
  if (t < 0) t = 0;
  else if (t > 1) t = 1;
  const cx = x1 + t * dx;
  const cy = y1 + t * dy;
  return (px - cx) * (px - cx) + (py - cy) * (py - cy);
}

function niceRound(num: number): number {
  if (num <= 0) return 1;
  const pow10 = Math.pow(10, Math.floor(Math.log10(num)));
  const d = num / pow10;
  const step = d >= 5 ? 5 : d >= 2 ? 2 : 1;
  return pow10 * step;
}

// ---------- Main Map ----------

async function initDieMap() {
  const mapEl = document.getElementById('map');
  if (!mapEl) return;

  const dieBounds = L.latLngBounds(pxToLatLng(0, DIE_H), pxToLatLng(DIE_W, 0));

  const map = L.map(mapEl, {
    crs: L.CRS.Simple,
    minZoom: 1,
    maxZoom: 10,
    zoomSnap: 1,
    zoomDelta: 1,
    maxBounds: L.latLngBounds(pxToLatLng(-6000, DIE_H + 6000), pxToLatLng(DIE_W + 6000, -6000)),
  });

  // Base tile layers (matching dmg-map.html)
  const makeBaseTile = (name: 'metal' | 'metal20' | 'etched', maxNativeZoom: number) =>
    L.tileLayer(withBase(`/tiles/${name}/{z}/{y}/{x}.webp`), {
      attribution: 'CC-BY-4.0 mcmaster/<a href="https://siliconpr0n.org/map/nintendo/pif/">siliconpr0n.org</a>',
      tileSize: 256,
      maxNativeZoom,
      maxZoom: 10,
      minZoom: 0,
      noWrap: true,
      bounds: dieBounds,
      errorTileUrl: EMPTY_TILE_URI,
    });

  const tlMetal = makeBaseTile('metal', 8);
  const tlMetal20 = makeBaseTile('metal20', 7);
  const tlEtched = makeBaseTile('etched', 7);
  const tlNone = L.layerGroup();

  const baseMaps: Record<string, L.Layer> = {
    'PIF-NUS: 50× Metal': tlMetal,
    'PIF-NUS: 20× Metal': tlMetal20,
    'PIF-NUS: 20× Etched': tlEtched,
    '- none -': tlNone,
  };

  const nameToKey: Record<string, BaseLayerKey> = {
    'PIF-NUS: 50× Metal': 'metal',
    'PIF-NUS: 20× Metal': 'metal20',
    'PIF-NUS: 20× Etched': 'etched',
    '- none -': 'none',
  };

  let activeBase: BaseLayerKey = 'metal';

  // Data state
  let core: MapCoreData | null = null;
  let routesData: MapRoutesData | null = null;
  let netsData: MapNetsData | null = null;

  const cellsList: CellObj[] = [];
  const cellById = new Map<string, CellObj>();
  const cellsByType = new Map<string, CellObj[]>();
  const cellTypeByName = new Map<string, CellTypeMeta>();
  const flatRoutes: FlatRoute[] = [];
  const cellGrid = new Map<number, number[]>();
  const routeGrid = new Map<number, number[]>();

  // ---------- Tile-Based Canvas Overlay Layers (100% Zoom-Locked with Base Tiles!) ----------
  // Using L.GridLayer guarantees Leaflet applies the EXACT same CSS zoomanim transform
  // to vector tiles and die photograph tiles simultaneously — zero zoom drift!

  function createCanvasGridLayer(
    zIndex: number,
    drawTile: (
      ctx: CanvasRenderingContext2D,
      tileX0: number,
      tileY0: number,
      tileX1: number,
      tileY1: number,
      scale: number,
      z: number,
      toX: (px: number) => number,
      toY: (py: number) => number
    ) => void
  ): L.GridLayer {
    const LayerClass = L.GridLayer.extend({
      createTile(coords: L.Coords) {
        const tile = document.createElement('canvas');
        const dpr = Math.min(window.devicePixelRatio || 1, 2);
        tile.width = Math.round(256 * dpr);
        tile.height = Math.round(256 * dpr);
        tile.style.width = '256px';
        tile.style.height = '256px';

        if (!core) return tile;

        const z = coords.z;
        const scale = Math.pow(2, z - 8); // tile px per native 50x px
        const tileNativeSize = 256 / scale;
        const tileX0 = coords.x * tileNativeSize;
        const tileY0 = coords.y * tileNativeSize;
        const tileX1 = tileX0 + tileNativeSize;
        const tileY1 = tileY0 + tileNativeSize;

        if (tileX1 < -1500 || tileX0 > DIE_W + 1500 || tileY1 < -1500 || tileY0 > DIE_H + 1500) {
          return tile;
        }

        const ctx = tile.getContext('2d')!;
        ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
        const toX = (px: number) => px * scale - coords.x * 256;
        const toY = (py: number) => py * scale - coords.y * 256;

        drawTile(ctx, tileX0, tileY0, tileX1, tileY1, scale, z, toX, toY);
        return tile;
      },
    });
    return new (LayerClass as unknown as new (opts?: L.GridLayerOptions) => L.GridLayer)({
      tileSize: 256,
      zIndex,
      noWrap: true,
      bounds: L.latLngBounds(pxToLatLng(-1800, DIE_H + 1800), pxToLatLng(DIE_W + 1800, -1800)),
    });
  }

  // 1. Memories overlay (ROM bounds, SRAM sites, ROM sites, SM5 matrix)
  const ovMemories = createCanvasGridLayer(201, (ctx, x0, y0, x1, y1, scale, z, toX, toY) => {
    if (!core) return;
    const mem = core.memories;

    // Processor matrix
    ctx.strokeStyle = 'rgba(183, 185, 255, 0.7)';
    ctx.lineWidth = Math.max(1, 3 * scale);
    for (const [mx, my, mw, mh] of mem.processorMatrix) {
      if (mx + mw < x0 || mx > x1 || my + mh < y0 || my > y1) continue;
      ctx.strokeRect(toX(mx), toY(my), mw * scale, mh * scale);
    }

    if (z >= 3) {
      ctx.fillStyle = 'rgba(183, 185, 255, 0.75)';
      const r = Math.max(1, Math.min(3, 10 * scale));
      for (const [gx, gy] of mem.matrixGrid) {
        if (gx < x0 - 30 || gx > x1 + 30 || gy < y0 - 30 || gy > y1 + 30) continue;
        ctx.fillRect(toX(gx) - r, toY(gy) - r * 0.6, r * 2, r * 1.2);
      }
    }

    // SRAM region & sites
    const rb = mem.ramBounds;
    if (!(rb.x2 < x0 || rb.x1 > x1 || rb.y2 < y0 || rb.y1 > y1)) {
      ctx.fillStyle = 'rgba(183, 185, 255, 0.12)';
      ctx.strokeStyle = '#b7b9ff';
      ctx.lineWidth = 1.5;
      ctx.fillRect(toX(rb.x1), toY(rb.y1), (rb.x2 - rb.x1) * scale, (rb.y2 - rb.y1) * scale);
      ctx.strokeRect(toX(rb.x1), toY(rb.y1), (rb.x2 - rb.x1) * scale, (rb.y2 - rb.y1) * scale);

      if (z >= 3) {
        const sr = Math.max(1.2, Math.min(4.5, 16 * scale));
        for (const [rx, ry, matched] of mem.ramSites) {
          if (rx < x0 - 40 || rx > x1 + 40 || ry < y0 - 40 || ry > y1 + 40) continue;
          const sx = toX(rx);
          const sy = toY(ry);
          if (matched) {
            ctx.fillStyle = 'rgba(183, 185, 255, 0.8)';
            ctx.fillRect(sx - sr, sy - sr, sr * 2, sr * 2);
          } else {
            ctx.strokeStyle = '#ff7bc5';
            ctx.lineWidth = 1.4;
            ctx.strokeRect(sx - sr, sy - sr, sr * 2, sr * 2);
          }
        }
      }
    }

    // ROM bounds
    for (const b of mem.romBounds) {
      if (b.x2 < x0 || b.x1 > x1 || b.y2 < y0 || b.y1 > y1) continue;
      const rx = toX(b.x1);
      const ry = toY(b.y1);
      const rw = (b.x2 - b.x1) * scale;
      const rh = (b.y2 - b.y1) * scale;
      ctx.fillStyle = 'rgba(65, 236, 163, 0.22)';
      ctx.strokeStyle = '#66efad';
      ctx.lineWidth = 2;
      ctx.fillRect(rx, ry, rw, rh);
      ctx.strokeRect(rx, ry, rw, rh);

      ctx.fillStyle = '#66efad';
      const romFs = Math.max(8, Math.min(24, rw / 5.6));
      ctx.font = `700 ${romFs}px system-ui, sans-serif`;
      ctx.textAlign = 'center';
      ctx.textBaseline = 'middle';
      ctx.fillText(`${b.name} ROM`, rx + rw / 2, ry + rh / 2);
    }

    // ROM sites
    if (z >= 4) {
      const rw = Math.max(1, Math.min(3, 8 * scale));
      const rh = Math.max(1.5, Math.min(5, 16 * scale));
      for (const [rx, ry, weak] of mem.romSites) {
        if (rx < x0 - 30 || rx > x1 + 30 || ry < y0 - 30 || ry > y1 + 30) continue;
        ctx.fillStyle = weak ? '#fb923c' : 'rgba(102, 239, 173, 0.75)';
        ctx.fillRect(toX(rx) - rw, toY(ry) - rh, rw * 2, rh * 2);
      }
    }
  });

  // 2. Wires / Traced Routes overlay
  const ovWires = createCanvasGridLayer(202, (ctx, x0, y0, x1, y1, scale, _z, toX, toY) => {
    if (flatRoutes.length === 0) return;
    const margin = 40 / scale;
    const bx0 = Math.max(0, Math.floor((x0 - margin) / BUCKET));
    const by0 = Math.max(0, Math.floor((y0 - margin) / BUCKET));
    const bx1 = Math.floor((x1 + margin) / BUCKET);
    const by1 = Math.floor((y1 + margin) / BUCKET);

    const seen = new Set<number>();
    const byLayer: number[][] = [[], [], [], []];
    for (let by = by0; by <= by1; by++) {
      for (let bx = bx0; bx <= bx1; bx++) {
        const bucket = routeGrid.get((bx << 16) | by);
        if (!bucket) continue;
        for (let i = 0; i < bucket.length; i++) {
          const idx = bucket[i];
          if (seen.has(idx)) continue;
          seen.add(idx);
          const r = flatRoutes[idx];
          if (r.inferred) byLayer[3].push(idx);
          else byLayer[r.layer].push(idx);
        }
      }
    }

    ctx.lineWidth = Math.max(1, Math.min(3, 7 * scale));
    ctx.lineCap = 'round';
    const colors = ['rgba(68, 232, 255, 0.85)', 'rgba(251, 146, 60, 0.85)', 'rgba(192, 132, 252, 0.85)'];

    for (let l = 0; l < 3; l++) {
      const idxs = byLayer[l];
      if (!idxs.length) continue;
      ctx.beginPath();
      ctx.strokeStyle = colors[l];
      ctx.setLineDash([]);
      for (let i = 0; i < idxs.length; i++) {
        const r = flatRoutes[idxs[i]];
        ctx.moveTo(toX(r.x1), toY(r.y1));
        ctx.lineTo(toX(r.x2), toY(r.y2));
      }
      ctx.stroke();
    }

    if (byLayer[3].length) {
      ctx.beginPath();
      ctx.strokeStyle = '#fde047';
      ctx.setLineDash([5, 4]);
      for (const idx of byLayer[3]) {
        const r = flatRoutes[idx];
        ctx.moveTo(toX(r.x1), toY(r.y1));
        ctx.lineTo(toX(r.x2), toY(r.y2));
      }
      ctx.stroke();
      ctx.setLineDash([]);
    }
  });

  // 3. Cells overlay
  const ovCells = createCanvasGridLayer(203, (ctx, x0, y0, x1, y1, scale, z, toX, toY) => {
    if (cellsList.length === 0) return;
    const margin = 60 / scale;
    const bx0 = Math.max(0, Math.floor((x0 - margin) / BUCKET));
    const by0 = Math.max(0, Math.floor((y0 - margin) / BUCKET));
    const bx1 = Math.floor((x1 + margin) / BUCKET);
    const by1 = Math.floor((y1 + margin) / BUCKET);

    const seen = new Set<number>();
    const lw = Math.max(0.9, Math.min(2, 4 * scale));
    const showLabels = z >= 6;

    for (let by = by0; by <= by1; by++) {
      for (let bx = bx0; bx <= bx1; bx++) {
        const bucket = cellGrid.get((bx << 16) | by);
        if (!bucket) continue;
        for (let i = 0; i < bucket.length; i++) {
          const idx = bucket[i];
          if (seen.has(idx)) continue;
          seen.add(idx);
          const c = cellsList[idx];
          if (c.x + c.w < x0 - margin || c.x > x1 + margin || c.y + c.h < y0 - margin || c.y > y1 + margin) {
            continue;
          }
          const sx = toX(c.x);
          const sy = toY(c.y);
          const sw = c.w * scale;
          const sh = c.h * scale;

          ctx.fillStyle = c.isState ? 'rgba(255, 123, 197, 0.30)' : 'rgba(255, 191, 72, 0.25)';
          ctx.strokeStyle = c.isState ? '#ff7bc5' : '#ffbf48';
          ctx.lineWidth = lw;
          ctx.fillRect(sx, sy, sw, sh);
          ctx.strokeRect(sx, sy, sw, sh);

          if (showLabels && sw >= 26 && sh >= 12) {
            const fs = Math.max(9, Math.min(12, Math.floor(sh * 0.55)));
            ctx.font = `700 ${fs}px ui-monospace, monospace`;
            const tw = ctx.measureText(c.id).width;
            if (tw + 6 <= sw) {
              ctx.fillStyle = 'rgba(11, 19, 30, 0.78)';
              ctx.fillRect(sx + 2, sy + 2, tw + 4, fs + 3);
              ctx.fillStyle = c.isState ? '#ffd6ee' : '#fff0b8';
              ctx.textAlign = 'left';
              ctx.textBaseline = 'top';
              ctx.fillText(c.id, sx + 4, sy + 3);
            }
          }
        }
      }
    }
  });

  // 4. Pads & Labels overlay
  const ovPads = createCanvasGridLayer(204, (ctx, x0, y0, x1, y1, scale, z, toX, toY) => {
    if (!core) return;
    const margin = 1800;
    const fs = Math.max(10, Math.min(15, 9 + z * 1.1));
    ctx.font = `700 ${fs}px ui-monospace, monospace`;
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';

    for (const p of core.pads) {
      if (p.x < x0 - margin || p.x > x1 + margin || p.y < y0 - margin || p.y > y1 + margin) continue;
      let lx = p.x;
      let ly = p.y;

      if (p.kind === 'controller_window') {
        const topEdge = p.y < 4500;
        ctx.strokeStyle = '#b7b9ff';
        ctx.lineWidth = 1.6;
        for (const t of [700, 1300]) {
          const rx1 = topEdge ? p.x - 850 : p.x + t;
          const ry1 = topEdge ? p.y - (t + 550) : p.y - 850;
          const rx2 = topEdge ? p.x + 850 : p.x + t + 550;
          const ry2 = topEdge ? p.y - t : p.y + 850;
          ctx.strokeRect(toX(rx1), toY(ry1), (rx2 - rx1) * scale, (ry2 - ry1) * scale);
        }
        lx = topEdge ? p.x : p.x + 1275;
        ly = topEdge ? p.y - 1275 : p.y;
      }

      const sx = toX(lx);
      const sy = toY(ly);
      const tw = ctx.measureText(p.label).width;
      const bw = tw + 10;
      const bh = fs + 6;
      ctx.fillStyle = 'rgba(11, 19, 30, 0.88)';
      ctx.strokeStyle = '#b7b9ff';
      ctx.lineWidth = 1.4;
      ctx.fillRect(sx - bw / 2, sy - bh / 2, bw, bh);
      ctx.strokeRect(sx - bw / 2, sy - bh / 2, bw, bh);
      ctx.fillStyle = '#e0e7ff';
      ctx.fillText(p.label, sx, sy + 0.5);
    }
  });

  const overlayMaps: Record<string, L.Layer> = {
    Memories: ovMemories,
    Wires: ovWires,
    Cells: ovCells,
    Pads: ovPads,
  };

  // Add default layers
  const params = new URLSearchParams(window.location.search);
  const initLayer = (params.get('layer') as BaseLayerKey | null) || 'metal';
  if (initLayer === 'metal20') {
    activeBase = 'metal20';
    tlMetal20.addTo(map);
  } else if (initLayer === 'etched') {
    activeBase = 'etched';
    tlEtched.addTo(map);
  } else if (initLayer === 'none') {
    activeBase = 'none';
    tlNone.addTo(map);
  } else {
    activeBase = 'metal';
    tlMetal.addTo(map);
  }

  if (params.get('memories') !== '0') ovMemories.addTo(map);
  if (params.get('wires') !== '0') ovWires.addTo(map);
  if (params.get('cells') !== '0') ovCells.addTo(map);
  if (params.get('pads') !== '0') ovPads.addTo(map);

  map.fitBounds(dieBounds, { padding: [10, 10] });

  L.control.layers(baseMaps, overlayMaps, { position: 'topright' }).addTo(map);

  // ---------- Native Leaflet Selection Highlight Layer (Zoom-Locked!) ----------
  const highlightGroup = L.layerGroup().addTo(map);
  let activeHighlightData:
    | { kind: 'none' }
    | { kind: 'cell'; c: CellObj }
    | { kind: 'net'; net: string }
    | { kind: 'type'; type: string }
    | { kind: 'pad'; pad: PadEntry } = { kind: 'none' };

  function clearSelection() {
    highlightGroup.clearLayers();
    map.closePopup();
    activeHighlightData = { kind: 'none' };
    drawMiniMap();
    syncUrl();
  }

  function syncUrl() {
    const u = new URL(window.location.href);
    u.search = '';
    if (activeHighlightData.kind === 'cell') u.searchParams.set('cell', activeHighlightData.c.id);
    else if (activeHighlightData.kind === 'net') u.searchParams.set('net', activeHighlightData.net);
    else if (activeHighlightData.kind === 'type') u.searchParams.set('type', activeHighlightData.type);
    else if (activeHighlightData.kind === 'pad') u.searchParams.set('pad', activeHighlightData.pad.label);
    if (activeBase !== 'metal') u.searchParams.set('layer', activeBase);
    window.history.replaceState(null, '', u.pathname + u.search);
  }

  function fitNativeBox(x1: number, y1: number, x2: number, y2: number, maxZoom = 7) {
    const padX = Math.max(300, (x2 - x1) * 0.35);
    const padY = Math.max(300, (y2 - y1) * 0.35);
    map.fitBounds(L.latLngBounds(pxToLatLng(x1 - padX, y2 + padY), pxToLatLng(x2 + padX, y1 - padY)), {
      maxZoom,
    });
  }

  function bindPopupActions(container: HTMLElement) {
    container.querySelectorAll<HTMLElement>('[data-jump-cell]').forEach((el) => {
      el.addEventListener('click', (e) => {
        e.preventDefault();
        const cid = el.dataset.jumpCell!;
        if (cellById.has(cid)) selectCell(cid, true);
      });
    });
    container.querySelectorAll<HTMLElement>('[data-select-net]').forEach((el) => {
      el.addEventListener('click', (e) => {
        e.preventDefault();
        selectNet(el.dataset.selectNet!, true);
      });
    });
    container.querySelectorAll<HTMLElement>('[data-select-type]').forEach((el) => {
      el.addEventListener('click', (e) => {
        e.preventDefault();
        selectType(el.dataset.selectType!, true);
      });
    });
  }

  function selectCell(cellId: string, pan: boolean, clickLatLng?: L.LatLng) {
    const c = cellById.get(cellId);
    if (!c || !core) return;
    highlightGroup.clearLayers();
    activeHighlightData = { kind: 'cell', c };

    // Highlight attached nets softly
    const ports = netsData?.byCell[c.id] || [];
    const seenNets = new Set<string>();
    for (const p of ports) {
      const net = p[2];
      if (!net || seenNets.has(net)) continue;
      seenNets.add(net);
      const segs = routesData?.nets[net];
      if (segs && segs.length) {
        const lines = segs.map(([x1, y1, x2, y2]) => [pxToLatLng(x1, y1), pxToLatLng(x2, y2)]);
        L.polyline(lines, { color: '#ffea00', weight: 3, opacity: 0.75, interactive: false }).addTo(highlightGroup);
      }
    }

    // Highlight cell box in DMG cyan
    const box = L.rectangle(L.latLngBounds(pxToLatLng(c.x, c.y + c.h), pxToLatLng(c.x + c.w, c.y)), {
      color: 'cyan',
      weight: 3,
      fillColor: 'cyan',
      fillOpacity: 0.16,
      interactive: false,
    }).addTo(highlightGroup);

    const tm = core.cellTypes[c.typeIdx];
    const dirs = netsData?.dirs || ['in', 'out', 'inout', 'unknown'];

    const portsHtml = ports.length
      ? `<table class="pif-pop-table"><thead><tr><th>Port</th><th>Dir</th><th>Net</th><th>Peers</th></tr></thead><tbody>${ports
          .map(([pname, dcode, netName]) => {
            const dirStr = dirs[dcode] || '?';
            const nrec = netName ? netsData?.byNet[netName] : undefined;
            let peers = '—';
            if (nrec) {
              const items =
                dirStr === 'in'
                  ? nrec.d
                      .filter(([id]) => id !== c.id)
                      .map(([id, p]) => `<a href="#" data-jump-cell="${esc(id)}">${esc(id)}.${esc(p)}</a>`)
                  : nrec.l
                      .filter(([id]) => id !== c.id)
                      .slice(0, 6)
                      .map(([id, p, , , interp]) =>
                        cellById.has(id)
                          ? `<a href="#" data-jump-cell="${esc(id)}">${esc(id)}.${esc(p)}</a>`
                          : `<span>${esc(id || interp)}</span>`
                      );
              if (dirStr !== 'in' && nrec.l.length > 6) items.push(`+${nrec.l.length - 6}`);
              if (items.length) peers = items.join(', ');
            }
            const netLink = netName
              ? `<a href="#" data-select-net="${esc(netName)}">${esc(netName)}</a>`
              : '—';
            return `<tr><td class="mono"><b>${esc(pname)}</b></td><td>${dirStr}</td><td class="mono">${netLink}</td><td class="mono">${peers}</td></tr>`;
          })
          .join('')}</tbody></table>`
      : '<p class="pif-pop-muted">No ports recorded.</p>';

    const html = `
      <div class="pif-popup">
        <h3>Cell — <b>${esc(c.id)}</b></h3>
        <p>Type <b><a href="${withBase(`/cells/${encodeURIComponent(c.type)}`)}">${esc(c.type)}</a></b> (${esc(tm.c)}) · ${c.w}×${c.h} px · ${c.orient}</p>
        <p>${esc(tm.f)}</p>
        <p class="pif-pop-muted mono">Origin (${c.x}, ${c.y}) · Metal NCC ${c.metalNcc.toFixed(3)} · Etch NCC ${c.etchNcc.toFixed(3)}</p>
        <div class="pif-pop-plate"><a href="${withBase(`/cells/${encodeURIComponent(c.type)}`)}"><img src="${withBase(`/cells/${encodeURIComponent(c.type)}_metal.png`)}" alt="${esc(c.type)} plate"></a></div>
        ${portsHtml}
        <p class="pif-pop-links">
          <a href="${withBase(`/cells/${encodeURIComponent(c.type)}`)}">Go to cell reference</a> ·
          <a href="#" data-select-type="${esc(c.type)}">Show all ${tm.n}× ${esc(c.type)}</a>
        </p>
      </div>
    `;

    const popup = L.popup({ maxWidth: 460, autoPan: true })
      .setLatLng(clickLatLng || box.getBounds().getCenter())
      .setContent(html)
      .openOn(map);

    const el = popup.getElement();
    if (el) bindPopupActions(el);

    if (pan) fitNativeBox(c.x, c.y, c.x + c.w, c.y + c.h, 7);
    drawMiniMap();
    syncUrl();
  }

  function selectNet(net: string, pan: boolean, clickLatLng?: L.LatLng) {
    highlightGroup.clearLayers();
    activeHighlightData = { kind: 'net', net };

    const segs = routesData?.nets[net] || [];
    const rec = netsData?.byNet[net];
    let minX = Infinity, minY = Infinity, maxX = -Infinity, maxY = -Infinity;

    if (segs.length) {
      const lines = segs.map(([x1, y1, x2, y2]) => {
        minX = Math.min(minX, x1, x2);
        maxX = Math.max(maxX, x1, x2);
        minY = Math.min(minY, y1, y2);
        maxY = Math.max(maxY, y1, y2);
        return [pxToLatLng(x1, y1), pxToLatLng(x2, y2)];
      });
      L.polyline(lines, { color: 'cyan', weight: 4, opacity: 0.95, interactive: false }).addTo(highlightGroup);
    }

    if (rec) {
      const cells = new Set<string>();
      for (const [cid] of [...rec.d, ...rec.l, ...rec.p]) cells.add(cid);
      for (const cid of cells) {
        const c = cellById.get(cid);
        if (!c) continue;
        minX = Math.min(minX, c.x);
        maxX = Math.max(maxX, c.x + c.w);
        minY = Math.min(minY, c.y);
        maxY = Math.max(maxY, c.y + c.h);
        L.rectangle(L.latLngBounds(pxToLatLng(c.x, c.y + c.h), pxToLatLng(c.x + c.w, c.y)), {
          color: 'cyan',
          weight: 2,
          fillOpacity: 0.15,
          interactive: false,
        }).addTo(highlightGroup);
      }
      for (const [, , x, y] of rec.d) {
        if (x || y) {
          L.circleMarker(pxToLatLng(x, y), {
            radius: 5,
            color: '#111',
            weight: 1.5,
            fillColor: '#ffbf48',
            fillOpacity: 1,
            interactive: false,
          }).addTo(highlightGroup);
        }
      }
      for (const [, , x, y] of rec.l) {
        if (x || y) {
          L.circleMarker(pxToLatLng(x, y), {
            radius: 4,
            color: '#111',
            weight: 1.5,
            fillColor: 'cyan',
            fillOpacity: 1,
            interactive: false,
          }).addTo(highlightGroup);
        }
      }
    }

    const drvs =
      rec && rec.d.length
        ? rec.d
            .map(([cid, p]) =>
              cellById.has(cid)
                ? `<a href="#" data-jump-cell="${esc(cid)}">${esc(cid)}.${esc(p)}</a>`
                : esc(`${cid}.${p}`)
            )
            .join(', ')
        : 'External / pad / SM5';

    const loads =
      rec && rec.l.length
        ? rec.l
            .map(([cid, p, , , interp]) =>
              cellById.has(cid)
                ? `<a href="#" data-jump-cell="${esc(cid)}">${esc(cid)}.${esc(p)}</a>`
                : esc(cid ? `${cid}.${p} (${interp})` : interp)
            )
            .join(', ')
        : 'None';

    const anchor =
      clickLatLng ||
      (Number.isFinite(minX) ? pxToLatLng((minX + maxX) / 2, (minY + maxY) / 2) : map.getCenter());

    const html = `
      <div class="pif-popup">
        <h3>Wire / Net — <b>${esc(net)}</b></h3>
        <p class="pif-pop-muted">${segs.length} traced wire segment${segs.length === 1 ? '' : 's'}</p>
        <p><b>Drivers:</b> <span class="mono">${drvs}</span></p>
        <p><b>Loads:</b> <span class="mono">${loads}</span></p>
      </div>
    `;

    const popup = L.popup({ maxWidth: 460, autoPan: true }).setLatLng(anchor).setContent(html).openOn(map);
    const el = popup.getElement();
    if (el) bindPopupActions(el);

    if (pan && Number.isFinite(minX)) fitNativeBox(minX, minY, maxX, maxY, 7);
    drawMiniMap();
    syncUrl();
  }

  function selectType(cellType: string, pan: boolean) {
    const list = cellsByType.get(cellType) || [];
    const tm = cellTypeByName.get(cellType);
    if (!list.length || !tm) return;

    highlightGroup.clearLayers();
    activeHighlightData = { kind: 'type', type: cellType };

    let minX = Infinity, minY = Infinity, maxX = -Infinity, maxY = -Infinity;
    for (const c of list) {
      minX = Math.min(minX, c.x);
      maxX = Math.max(maxX, c.x + c.w);
      minY = Math.min(minY, c.y);
      maxY = Math.max(maxY, c.y + c.h);
      L.rectangle(L.latLngBounds(pxToLatLng(c.x, c.y + c.h), pxToLatLng(c.x + c.w, c.y)), {
        color: 'cyan',
        weight: 2.5,
        fillColor: 'cyan',
        fillOpacity: 0.2,
        interactive: false,
      }).addTo(highlightGroup);
    }

    const sampleLinks = list
      .slice(0, 40)
      .map((c) => `<a href="#" data-jump-cell="${esc(c.id)}">${esc(c.id)}</a>`)
      .join(' ');

    const html = `
      <div class="pif-popup">
        <h3>Cell Type — <b>${esc(cellType)}</b> (${list.length}×)</h3>
        <p>${esc(tm.f)}</p>
        <p class="pif-pop-links"><a href="${withBase(`/cells/${encodeURIComponent(cellType)}`)}">Open full cell reference</a></p>
        <p class="mono pif-pop-list">${sampleLinks}${list.length > 40 ? ` … (+${list.length - 40} more)` : ''}</p>
      </div>
    `;

    const popup = L.popup({ maxWidth: 460, autoPan: true })
      .setLatLng(pxToLatLng((minX + maxX) / 2, (minY + maxY) / 2))
      .setContent(html)
      .openOn(map);
    const el = popup.getElement();
    if (el) bindPopupActions(el);

    if (pan) fitNativeBox(minX, minY, maxX, maxY, 6);
    drawMiniMap();
    syncUrl();
  }

  function selectPad(pad: PadEntry, pan: boolean) {
    highlightGroup.clearLayers();
    activeHighlightData = { kind: 'pad', pad };

    const marker = L.circleMarker(pxToLatLng(pad.x, pad.y), {
      radius: 12,
      color: 'cyan',
      weight: 3,
      fillOpacity: 0.15,
      interactive: false,
    }).addTo(highlightGroup);

    const nearby = cellsList
      .map((c) => ({ c, d: Math.hypot(c.x + c.w / 2 - pad.x, c.y + c.h / 2 - pad.y) }))
      .filter((x) => x.d <= 2000)
      .sort((a, b) => a.d - b.d)
      .slice(0, 10)
      .map(({ c }) => `<a href="#" data-jump-cell="${esc(c.id)}">${esc(c.id)}</a>`)
      .join(' ');

    const html = `
      <div class="pif-popup">
        <h3>Pad — <b>${esc(pad.label)}</b></h3>
        <p class="pif-pop-muted mono">${esc(pad.kind.replace('_', ' '))}${pad.pin ? ` · Pin ${esc(pad.pin)}` : ''} · (${pad.x}, ${pad.y})</p>
        ${nearby ? `<p><b>Nearby cells:</b> <span class="mono">${nearby}</span></p>` : ''}
      </div>
    `;

    const popup = L.popup({ maxWidth: 400 }).setLatLng(marker.getLatLng()).setContent(html).openOn(map);
    const el = popup.getElement();
    if (el) bindPopupActions(el);

    if (pan) fitNativeBox(pad.x - 800, pad.y - 800, pad.x + 800, pad.y + 800, 6);
    drawMiniMap();
    syncUrl();
  }

  // ---------- Classic DMG-Style Bottom-Left Search + Nav + Coords + Nanoscale ----------

  interface SearchHit {
    kind: 'cell' | 'type' | 'net' | 'pad' | 'region';
    label: string;
    sub: string;
    score: number;
    run: (pan: boolean) => void;
  }

  function searchItems(raw: string): SearchHit[] {
    if (!core) return [];
    const q = raw.trim().toLowerCase();
    if (!q) return [];
    const out: SearchHit[] = [];

    for (const p of core.pads) {
      const l = p.label.toLowerCase();
      if (l.includes(q) || (p.pin && `pin ${p.pin}` === q)) {
        out.push({
          kind: 'pad',
          label: p.label,
          sub: `pad (${p.x}, ${p.y})`,
          score: l === q ? 100 : l.startsWith(q) ? 85 : 55,
          run: (pan) => selectPad(p, pan),
        });
      }
    }
    for (const r of core.regions) {
      if (r.name.toLowerCase().includes(q) || r.id.includes(q)) {
        out.push({
          kind: 'region',
          label: r.name,
          sub: 'region',
          score: r.name.toLowerCase().startsWith(q) ? 82 : 50,
          run: () => fitNativeBox(r.x1, r.y1, r.x2, r.y2, 5),
        });
      }
    }
    for (const ct of core.cellTypes) {
      const t = ct.t.toLowerCase();
      if (t.includes(q)) {
        out.push({
          kind: 'type',
          label: ct.t,
          sub: `${ct.n}× ${ct.c}`,
          score: t === q ? 98 : t.startsWith(q) ? 80 : 48,
          run: (pan) => selectType(ct.t, pan),
        });
      }
    }
    let ch = 0;
    for (const c of cellsList) {
      const idl = c.id.toLowerCase();
      if (idl.includes(q)) {
        out.push({
          kind: 'cell',
          label: c.id,
          sub: c.type,
          score: idl === q ? 105 : idl.startsWith(q) ? 88 : 50,
          run: (pan) => selectCell(c.id, pan),
        });
        if (++ch >= 30 && idl !== q) continue;
      }
    }
    if (netsData) {
      let nh = 0;
      for (const net of Object.keys(netsData.byNet)) {
        const nl = net.toLowerCase();
        if (nl.includes(q)) {
          const short = nl.split('/').pop() || nl;
          out.push({
            kind: 'net',
            label: net,
            sub: `${routesData?.nets[net]?.length || 0} segs`,
            score: nl === q || short === q ? 102 : short.startsWith(q) || nl.startsWith(q) ? 78 : 42,
            run: (pan) => selectNet(net, pan),
          });
          if (++nh >= 30 && nl !== q && short !== q) continue;
        }
      }
    }
    out.sort((a, b) => b.score - a.score || a.label.localeCompare(b.label));
    return out.slice(0, 14);
  }

  // Search Control (bottom-left, DMG style)
  let searchInputEl!: HTMLInputElement;
  let searchDropEl!: HTMLDivElement;
  let hits: SearchHit[] = [];
  let hitIdx = 0;

  const searchCtrl = new L.Control({ position: 'bottomleft' });
  searchCtrl.onAdd = () => {
    const div = L.DomUtil.create('div', 'leaflet-control-attribution pif-ctrl-box');
    L.DomEvent.disableClickPropagation(div);
    L.DomEvent.disableScrollPropagation(div);

    div.innerHTML = `
      <div class="pif-search-head">
        <b>PIF-NUS Die Map</b> ·
        <a href="${withBase('/cells')}">Cells Reference (109)</a>
      </div>
      <div class="pif-search-wrap">
        <input id="pif-search" type="text" placeholder="Search cell, type, net, or pad..." autocomplete="off" />
        <div id="pif-search-drop" class="pif-search-drop" hidden></div>
      </div>
      <div class="pif-search-hint">Click any cell or wire · Keys 1–4 switch scan layer</div>
    `;

    searchInputEl = div.querySelector('#pif-search') as HTMLInputElement;
    searchDropEl = div.querySelector('#pif-search-drop') as HTMLDivElement;

    const renderDrop = () => {
      if (!hits.length) {
        searchDropEl.hidden = true;
        return;
      }
      searchDropEl.hidden = false;
      searchDropEl.innerHTML = hits
        .map(
          (h, i) =>
            `<button type="button" class="pif-sr ${i === hitIdx ? 'active' : ''}" data-i="${i}"><span><b>${esc(h.label)}</b> <small>${esc(h.sub)}</small></span><em>${h.kind}</em></button>`
        )
        .join('');
      searchDropEl.querySelectorAll<HTMLButtonElement>('.pif-sr').forEach((btn) => {
        btn.addEventListener('click', () => {
          const h = hits[Number(btn.dataset.i)];
          searchDropEl.hidden = true;
          searchInputEl.value = h.label;
          h.run(true);
        });
      });
    };

    searchInputEl.addEventListener('input', () => {
      hits = searchItems(searchInputEl.value);
      hitIdx = 0;
      renderDrop();
    });

    searchInputEl.addEventListener('keydown', (e) => {
      if (e.key === 'ArrowDown' && hits.length) {
        e.preventDefault();
        hitIdx = (hitIdx + 1) % hits.length;
        renderDrop();
      } else if (e.key === 'ArrowUp' && hits.length) {
        e.preventDefault();
        hitIdx = (hitIdx - 1 + hits.length) % hits.length;
        renderDrop();
      } else if (e.key === 'Enter' && hits.length) {
        e.preventDefault();
        searchDropEl.hidden = true;
        hits[hitIdx].run(true);
      } else if (e.key === 'Escape') {
        searchDropEl.hidden = true;
        searchInputEl.blur();
      }
    });

    return div;
  };
  searchCtrl.addTo(map);

  // Coordinate Readout Control (bottom-left, matching DMG)
  let coordDiv!: HTMLDivElement;
  const coordCtrl = new L.Control({ position: 'bottomleft' });
  coordCtrl.onAdd = () => {
    coordDiv = L.DomUtil.create('div', 'leaflet-control-attribution pif-ctrl-box mono');
    L.DomEvent.disableClickPropagation(coordDiv);
    coordDiv.textContent = '0, 0 px';
    return coordDiv;
  };
  coordCtrl.addTo(map);

  // Nanoscale Bar Control (bottom-left, matching Control.Nanoscale.js)
  let umPerPx: number | null = null;
  let scaleBarEl!: HTMLDivElement;
  const scaleCtrl = new L.Control({ position: 'bottomleft' });
  scaleCtrl.onAdd = () => {
    const wrap = L.DomUtil.create('div', 'leaflet-control-scale pif-scale-wrap');
    L.DomEvent.disableClickPropagation(wrap);
    scaleBarEl = L.DomUtil.create('div', 'leaflet-control-scale-line', wrap);
    scaleBarEl.title = 'Click to set optional µm/px calibration';
    scaleBarEl.style.cursor = 'pointer';
    scaleBarEl.addEventListener('click', () => {
      if (umPerPx === null) {
        const val = window.prompt('Optional µm per native 50× pixel (blank = stay in px):', '0.12');
        if (val && !Number.isNaN(Number(val)) && Number(val) > 0) umPerPx = Number(val);
      } else {
        umPerPx = null;
      }
      updateScale();
      redrawMeasure();
    });
    return wrap;
  };
  scaleCtrl.addTo(map);

  function formatDist(px: number): string {
    if (umPerPx !== null) {
      const um = px * umPerPx;
      return um >= 1000 ? `${(um / 1000).toFixed(2)} mm` : `${um.toFixed(1)} µm`;
    }
    return px >= 10000 ? `${(px / 1000).toFixed(2)} kpx` : `${Math.round(px)} px`;
  }

  function updateScale() {
    const scale = Math.pow(2, map.getZoom() - 8);
    const maxW = 160;
    const maxPx = maxW / scale;
    if (umPerPx !== null) {
      const maxUm = maxPx * umPerPx;
      const nice = niceRound(maxUm);
      scaleBarEl.style.width = `${Math.max(40, Math.round((nice / maxUm) * maxW))}px`;
      scaleBarEl.textContent = nice >= 1000 ? `${nice / 1000} mm` : `${nice} µm`;
    } else {
      const nice = niceRound(maxPx);
      scaleBarEl.style.width = `${Math.max(40, Math.round((nice / maxPx) * maxW))}px`;
      scaleBarEl.textContent = nice >= 1000 ? `${nice / 1000} kpx` : `${nice} px`;
    }
  }

  // ---------- Polyline Measure Control (top-left, matching Leaflet.PolylineMeasure) ----------
  const measureGroup = L.layerGroup().addTo(map);
  let measuring = false;
  let measurePts: Array<{ x: number; y: number }> = [];
  let previewLine: L.Polyline | null = null;
  let measureBtn!: HTMLAnchorElement;
  let clearBtn!: HTMLAnchorElement;

  const measureCtrl = new L.Control({ position: 'topleft' });
  measureCtrl.onAdd = () => {
    const bar = L.DomUtil.create('div', 'leaflet-bar leaflet-control');
    L.DomEvent.disableClickPropagation(bar);

    measureBtn = L.DomUtil.create('a', 'pif-measure-btn', bar);
    measureBtn.href = '#';
    measureBtn.title = 'Polyline Measure (M) — click points, double-click or Esc to finish';
    measureBtn.textContent = '📏';
    measureBtn.addEventListener('click', (e) => {
      e.preventDefault();
      setMeasure(!measuring);
    });

    clearBtn = L.DomUtil.create('a', 'pif-measure-btn', bar);
    clearBtn.href = '#';
    clearBtn.title = 'Clear measurements';
    clearBtn.textContent = '×';
    clearBtn.hidden = true;
    clearBtn.addEventListener('click', (e) => {
      e.preventDefault();
      measurePts = [];
      measureGroup.clearLayers();
      if (previewLine) {
        previewLine.remove();
        previewLine = null;
      }
      clearBtn.hidden = true;
    });

    return bar;
  };
  measureCtrl.addTo(map);

  function setMeasure(on: boolean) {
    measuring = on;
    measureBtn.classList.toggle('active', on);
    if (!on && previewLine) {
      previewLine.remove();
      previewLine = null;
    }
  }

  function redrawMeasure() {
    measureGroup.clearLayers();
    if (!measurePts.length) return;
    clearBtn.hidden = false;

    const lls = measurePts.map((p) => pxToLatLng(p.x, p.y));
    if (lls.length >= 2) {
      L.polyline(lls, { color: '#0066ff', weight: 2.5 }).addTo(measureGroup);
    }

    let total = 0;
    for (let i = 0; i < measurePts.length; i++) {
      L.circleMarker(lls[i], {
        radius: 4,
        color: '#000',
        weight: 1.5,
        fillColor: i === 0 ? '#00cc44' : '#ffffff',
        fillOpacity: 1,
      }).addTo(measureGroup);

      if (i > 0) {
        const prev = measurePts[i - 1];
        const seg = Math.hypot(measurePts[i].x - prev.x, measurePts[i].y - prev.y);
        total += seg;
        L.marker(lls[i], {
          interactive: false,
          icon: L.divIcon({
            className: 'pif-measure-tip',
            html: i === 1 ? formatDist(seg) : `+${formatDist(seg)} (${formatDist(total)})`,
            iconSize: undefined,
            iconAnchor: [-6, 12],
          }),
        }).addTo(measureGroup);
      }
    }
  }

  // ---------- Classic DMG-Style MiniMap Control (bottom-right) ----------
  let miniCanvas!: HTMLCanvasElement;
  let miniCtx!: CanvasRenderingContext2D;
  const miniImgs: Record<BaseLayerKey, [HTMLImageElement | null, HTMLImageElement | null]> = {
    metal: [null, null],
    metal20: [null, null],
    etched: [null, null],
    none: [null, null],
  };

  for (const layer of ['metal', 'metal20', 'etched'] as const) {
    for (const tx of [0, 1] as const) {
      const img = new Image();
      img.src = withBase(`/tiles/${layer}/1/0/${tx}.webp`);
      img.onload = () => {
        miniImgs[layer][tx] = img;
        drawMiniMap();
      };
    }
  }

  const miniCtrl = new L.Control({ position: 'bottomright' });
  miniCtrl.onAdd = () => {
    const box = L.DomUtil.create('div', 'leaflet-control-minimap pif-minimap');
    L.DomEvent.disableClickPropagation(box);
    L.DomEvent.disableScrollPropagation(box);

    miniCanvas = L.DomUtil.create('canvas', '', box);
    miniCanvas.width = 220;
    miniCanvas.height = 195;
    miniCtx = miniCanvas.getContext('2d')!;

    const toggle = L.DomUtil.create('a', 'pif-mini-toggle', box);
    toggle.href = '#';
    toggle.title = 'Hide / Show MiniMap';
    toggle.textContent = '↘';
    toggle.addEventListener('click', (e) => {
      e.preventDefault();
      const collapsed = box.classList.toggle('collapsed');
      toggle.textContent = collapsed ? '↖' : '↘';
    });

    if (L.Browser.mobile) {
      box.classList.add('collapsed');
      toggle.textContent = '↖';
    }

    let dragging = false;
    const panMini = (e: MouseEvent) => {
      const r = miniCanvas.getBoundingClientRect();
      const x = ((e.clientX - r.left) / r.width) * DIE_W;
      const y = ((e.clientY - r.top) / r.height) * DIE_H;
      map.panTo(pxToLatLng(x, y), { animate: false });
    };
    miniCanvas.addEventListener('mousedown', (e) => {
      dragging = true;
      panMini(e);
    });
    window.addEventListener('mousemove', (e) => {
      if (dragging) panMini(e);
    });
    window.addEventListener('mouseup', () => {
      dragging = false;
    });

    return box;
  };
  miniCtrl.addTo(map);

  function drawMiniMap() {
    if (!miniCtx) return;
    const mw = miniCanvas.width;
    const mh = miniCanvas.height;
    miniCtx.fillStyle = '#444';
    miniCtx.fillRect(0, 0, mw, mh);

    const [im0, im1] = miniImgs[activeBase];
    if (im0) {
      const tw = (32768 / DIE_W) * mw;
      const th = (32768 / DIE_H) * mh;
      miniCtx.drawImage(im0, 0, 0, tw, th);
      if (im1) miniCtx.drawImage(im1, tw, 0, tw, th);
    } else if (activeBase === 'none') {
      miniCtx.fillStyle = '#ffbf48';
      for (const c of cellsList) {
        miniCtx.fillRect((c.x / DIE_W) * mw, (c.y / DIE_H) * mh, 1.5, 1.5);
      }
    }

    // Active highlight on MiniMap (just like dmg-map.html)
    if (activeHighlightData.kind === 'cell') {
      const c = activeHighlightData.c;
      miniCtx.strokeStyle = 'cyan';
      miniCtx.lineWidth = 2;
      miniCtx.strokeRect((c.x / DIE_W) * mw - 3, (c.y / DIE_H) * mh - 3, Math.max(6, (c.w / DIE_W) * mw + 6), Math.max(6, (c.h / DIE_H) * mh + 6));
    } else if (activeHighlightData.kind === 'net' && routesData?.nets[activeHighlightData.net]) {
      miniCtx.strokeStyle = 'cyan';
      miniCtx.lineWidth = 1.6;
      miniCtx.beginPath();
      for (const [x1, y1, x2, y2] of routesData.nets[activeHighlightData.net]) {
        miniCtx.moveTo((x1 / DIE_W) * mw, (y1 / DIE_H) * mh);
        miniCtx.lineTo((x2 / DIE_W) * mw, (y2 / DIE_H) * mh);
      }
      miniCtx.stroke();
    } else if (activeHighlightData.kind === 'type') {
      miniCtx.fillStyle = 'cyan';
      for (const c of cellsByType.get(activeHighlightData.type) || []) {
        miniCtx.fillRect((c.x / DIE_W) * mw - 1, (c.y / DIE_H) * mh - 1, 3, 3);
      }
    }

    // Viewport rect
    const b = map.getBounds();
    const nw = latLngToPx(b.getNorthWest());
    const se = latLngToPx(b.getSouthEast());
    miniCtx.strokeStyle = '#ff7800';
    miniCtx.fillStyle = 'rgba(255, 120, 0, 0.12)';
    miniCtx.lineWidth = 1.5;
    const rx = (nw.x / DIE_W) * mw;
    const ry = (nw.y / DIE_H) * mh;
    const rw = ((se.x - nw.x) / DIE_W) * mw;
    const rh = ((se.y - nw.y) / DIE_H) * mh;
    miniCtx.fillRect(rx, ry, rw, rh);
    miniCtx.strokeRect(rx, ry, rw, rh);
  }

  map.on('baselayerchange', (e: L.LayersControlEvent) => {
    activeBase = nameToKey[e.name] || 'metal';
    drawMiniMap();
    syncUrl();
  });

  map.on('move zoomend resize', () => {
    updateScale();
    drawMiniMap();
  });
  updateScale();

  // ---------- Hit-Testing & Click Interaction ----------

  function hitTest(px: number, py: number) {
    if (!core) return null;
    const bx = Math.floor(px / BUCKET);
    const by = Math.floor(py / BUCKET);

    if (map.hasLayer(ovCells)) {
      const bucket = cellGrid.get((bx << 16) | by);
      if (bucket) {
        for (const idx of bucket) {
          const c = cellsList[idx];
          if (px >= c.x && px <= c.x + c.w && py >= c.y && py <= c.y + c.h) {
            return { kind: 'cell' as const, c };
          }
        }
      }
    }

    if (map.hasLayer(ovWires) && flatRoutes.length) {
      const scale = Math.pow(2, map.getZoom() - 8);
      const tol = Math.max(18, 9 / scale);
      let best = tol * tol;
      let bestNet: string | null = null;
      for (let dy = -1; dy <= 1; dy++) {
        for (let dx = -1; dx <= 1; dx++) {
          const bucket = routeGrid.get(((bx + dx) << 16) | (by + dy));
          if (!bucket) continue;
          for (const idx of bucket) {
            const r = flatRoutes[idx];
            if (!r.net) continue;
            const d2 = pointToSegDistSq(px, py, r.x1, r.y1, r.x2, r.y2);
            if (d2 < best) {
              best = d2;
              bestNet = r.net;
            }
          }
        }
      }
      if (bestNet) return { kind: 'net' as const, net: bestNet };
    }

    if (map.hasLayer(ovPads)) {
      const scale = Math.pow(2, map.getZoom() - 8);
      const padTol = Math.max(250, 26 / scale);
      for (const p of core.pads) {
        const lx = p.kind === 'controller_window' && p.y >= 4500 ? p.x + 1275 : p.x;
        const ly = p.kind === 'controller_window' && p.y < 4500 ? p.y - 1275 : p.y;
        if (Math.hypot(px - lx, py - ly) <= padTol || Math.hypot(px - p.x, py - p.y) <= padTol) {
          return { kind: 'pad' as const, pad: p };
        }
      }
    }

    return null;
  }

  map.on('mousemove', (e: L.LeafletMouseEvent) => {
    const p = latLngToPx(e.latlng);
    if (measuring && measurePts.length) {
      const last = measurePts[measurePts.length - 1];
      const pts = [pxToLatLng(last.x, last.y), e.latlng];
      if (!previewLine) previewLine = L.polyline(pts, { color: '#ff7800', weight: 1.8, dashArray: '4 4' }).addTo(map);
      else previewLine.setLatLngs(pts);
      const seg = Math.hypot(p.x - last.x, p.y - last.y);
      coordDiv.textContent = `${Math.round(p.x)}, ${Math.round(p.y)} px · Δ ${formatDist(seg)}`;
      return;
    }
    const hit = hitTest(p.x, p.y);
    const suffix =
      hit?.kind === 'cell'
        ? ` · ${hit.c.id} (${hit.c.type})`
        : hit?.kind === 'net'
          ? ` · ${hit.net}`
          : hit?.kind === 'pad'
            ? ` · ${hit.pad.label}`
            : '';
    coordDiv.textContent = `${Math.round(p.x)}, ${Math.round(p.y)} px${suffix}`;
  });

  map.on('click', (e: L.LeafletMouseEvent) => {
    const p = latLngToPx(e.latlng);
    if (measuring) {
      measurePts.push({ x: p.x, y: p.y });
      redrawMeasure();
      return;
    }
    const hit = hitTest(p.x, p.y);
    if (!hit) clearSelection();
    else if (hit.kind === 'cell') selectCell(hit.c.id, false, e.latlng);
    else if (hit.kind === 'net') selectNet(hit.net, false, e.latlng);
    else if (hit.kind === 'pad') selectPad(hit.pad, false);
  });

  map.on('dblclick', () => {
    if (measuring) setMeasure(false);
  });

  // Keyboard shortcuts (1-4 switch scan layer, / search, M measure, Esc clear)
  document.addEventListener('keydown', (e) => {
    const tag = (e.target as HTMLElement)?.tagName;
    if (tag === 'INPUT' || tag === 'TEXTAREA') return;

    const switchBase = (target: L.Layer, key: BaseLayerKey) => {
      for (const l of [tlMetal, tlMetal20, tlEtched, tlNone]) {
        if (map.hasLayer(l)) map.removeLayer(l);
      }
      target.addTo(map);
      activeBase = key;
      drawMiniMap();
      syncUrl();
    };

    if (e.key === '/') {
      e.preventDefault();
      searchInputEl.focus();
      searchInputEl.select();
    } else if (e.key === '1') switchBase(tlMetal, 'metal');
    else if (e.key === '2') switchBase(tlMetal20, 'metal20');
    else if (e.key === '3') switchBase(tlEtched, 'etched');
    else if (e.key === '4') switchBase(tlNone, 'none');
    else if (e.key === 'm' || e.key === 'M') setMeasure(!measuring);
    else if (e.key === 'Escape') {
      if (measuring) setMeasure(false);
      else clearSelection();
    }
  });

  // ---------- Load Data Bundles ----------
  const [coreRes, routesRes, netsRes] = await Promise.all([
    fetch(withBase('/data/map-core.json')),
    fetch(withBase('/data/map-routes.json')),
    fetch(withBase('/data/map-nets.json')),
  ]);

  core = (await coreRes.json()) as MapCoreData;
  routesData = (await routesRes.json()) as MapRoutesData;
  netsData = (await netsRes.json()) as MapNetsData;

  for (const ct of core.cellTypes) cellTypeByName.set(ct.t, ct);

  for (let i = 0; i < core.cells.length; i++) {
    const [id, typeIdx, x, y, w, h, orient, isState, metalNcc, etchNcc, notes] = core.cells[i];
    const type = core.cellTypes[typeIdx].t;
    const c: CellObj = { id, typeIdx, type, x, y, w, h, orient, isState: isState === 1, metalNcc, etchNcc, notes };
    cellsList.push(c);
    cellById.set(id, c);
    let arr = cellsByType.get(type);
    if (!arr) {
      arr = [];
      cellsByType.set(type, arr);
    }
    arr.push(c);

    const bx0 = Math.floor(x / BUCKET);
    const by0 = Math.floor(y / BUCKET);
    const bx1 = Math.floor((x + w) / BUCKET);
    const by1 = Math.floor((y + h) / BUCKET);
    for (let by = by0; by <= by1; by++) {
      for (let bx = bx0; bx <= bx1; bx++) {
        const k = (bx << 16) | by;
        let b = cellGrid.get(k);
        if (!b) {
          b = [];
          cellGrid.set(k, b);
        }
        b.push(i);
      }
    }
  }

  for (const [net, segs] of Object.entries(routesData.nets)) {
    for (const [x1, y1, x2, y2, layer, inferred] of segs) {
      const idx = flatRoutes.length;
      flatRoutes.push({ x1, y1, x2, y2, layer, inferred: inferred === 1, net });
      const bx0 = Math.floor(Math.min(x1, x2) / BUCKET);
      const by0 = Math.floor(Math.min(y1, y2) / BUCKET);
      const bx1 = Math.floor(Math.max(x1, x2) / BUCKET);
      const by1 = Math.floor(Math.max(y1, y2) / BUCKET);
      for (let by = by0; by <= by1; by++) {
        for (let bx = bx0; bx <= bx1; bx++) {
          const k = (bx << 16) | by;
          let b = routeGrid.get(k);
          if (!b) {
            b = [];
            routeGrid.set(k, b);
          }
          b.push(idx);
        }
      }
    }
  }

  // Redraw tile overlays now that data is loaded
  ovMemories.redraw();
  ovWires.redraw();
  ovCells.redraw();
  ovPads.redraw();
  drawMiniMap();

  // Apply URL deep-link parameters
  const pCell = params.get('cell');
  const pNet = params.get('net');
  const pType = params.get('type');
  const pPad = params.get('pad');
  const pX = params.get('x');
  const pY = params.get('y');
  const pZ = params.get('z');

  if (pCell && cellById.has(pCell)) {
    selectCell(pCell, true);
  } else if (pNet && (netsData.byNet[pNet] || routesData.nets[pNet])) {
    selectNet(pNet, true);
  } else if (pType && cellsByType.has(pType)) {
    selectType(pType, true);
  } else if (pPad) {
    const found = core.pads.find((p) => p.label.toLowerCase() === pPad.toLowerCase() || p.pin === pPad);
    if (found) selectPad(found, true);
  } else if (pX !== null && pY !== null) {
    const x = Number(pX);
    const y = Number(pY);
    const z = pZ !== null ? Number(pZ) : 5;
    if (!Number.isNaN(x) && !Number.isNaN(y)) {
      map.setView(pxToLatLng(x, y), Number.isNaN(z) ? 5 : z, { animate: false });
    }
  }
}

initDieMap();
