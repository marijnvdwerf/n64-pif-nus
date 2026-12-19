from pathlib import Path
import base64,csv,subprocess,json,html
from collections import Counter
base=Path(__file__).resolve().parent
root=base.parent
def read(p):
 with open(root/p) as f:return list(csv.DictReader(f))
rows=[]
def add(col,key,kind,x,y,end,grade,reason):
 rows.append(dict(column=col,id=key,cell=kind,x=int(x),y=int(y),width=248,end=int(end),confidence=grade,evidence=reason))
for r in read('inputs/bands.csv'):
 reg=r['kind']=='STATE'
 add('01',r['id'],'REG' if reg else r['kind'],24256,r['start_y'],r['end_y_exclusive'],'M',r['evidence'])
logic={r['cell']:r['gate'] for r in read('inputs/logic.csv')}
def grade(r):
 return 'H' if float(r['metal'])>=.90 and float(r['etched'])>=.65 else 'M'
def scores(r):return f"Metal NCC {r['metal']} · etched NCC {r['etched']}"
for r in read('inputs/templates.csv'):
 weak=r['kind'] in ('X3','X4')
 add('02',r['id'],logic[r['id']],r['x'],r['start'],r['end'],'L' if weak else grade(r),'Provisional gate topology' if weak else scores(r))
gates={r['id']:r for r in read('inputs/gates.csv')}
for r in read('inputs/inventory.csv'):
 k=r['id'];t=r['kind'];reason=r['note']
 if k in gates:g=grade(gates[k]);reason=scores(gates[k])
 elif t=='REG':g='H'
 elif t=='M':t='AOI222';g='M'
 elif t=='unknown':t='?';g='?'
 else:g='L'
 add(k[:2],k[2:],t,r['x'],r['y'],r['end'],g,reason)
assert len(rows)==len(set((r['column'],r['id']) for r in rows))==177
with open(base/'cell-map.csv','w') as f:
 w=csv.DictWriter(f,rows[0]);w.writeheader();w.writerows(rows)
counts=Counter(r['confidence'] for r in rows)
print(counts)
colors={'H':'#58ffe1','M':'#ffda56','L':'#ff88be','?':'#d0c3ff'}
scan=root/'inputs'/json.loads((root/'inputs/annotations.json').read_text())['scans']['metal']['file']
detail=subprocess.check_output(['jpegtran','-crop','2816x7168+21888+9344',str(scan)])
parts=['''<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="0 -1710 33863 31653" width="2160" height="2019" style="background:#0b1521">
<title>PIF-NUS · Cell identification · Columns 01–04</title>
<rect x="0" y="-1710" width="33863" height="1710" fill="#0b1521"/>
<view id="mapped" viewBox="21400 8950 3390 7620"/>
<style>text{font-family:Arial,sans-serif;fill:#fff;font-weight:600} .tag{font-family:Menlo,monospace;font-size:34px;font-weight:bold}</style>''']
def image(data,x,y,w,h):
 parts.append(f'<image x="{x}" y="{y}" width="{w}" height="{h}" preserveAspectRatio="none" xlink:href="data:image/jpeg;base64,{base64.b64encode(data).decode()}"/>')
image(subprocess.check_output(['magick',root/'inputs/full.jpg','-resize','3200x','-strip','-quality','80','jpeg:-']),0,0,33863,29943)
for offset in (0,3584):
 tile=subprocess.check_output(['jpegtran','-crop',f'2816x3584+0+{offset}'],input=detail)
 image(tile,21888,9344+offset,2816,3584)
parts.append('<rect width="33863" height="29943" fill="#08101e" opacity=".23"/>')
def text(x,y,size,val,c='#fff',anchor='start'):
 parts.append(f'<text x="{x}" y="{y}" font-size="{size}" text-anchor="{anchor}" style="fill:{c}">{html.escape(val)}</text>')
text(440,-935,638,'PIF-NUS   /   01–04')
text(460,-320,382,'175 cells  ·  2 unresolved  ·  50× metal')
for j,(g,label) in enumerate(zip(colors,['High','Medium','Low','Unknown'])):
 x=11250+5400*j
 parts.append(f'<rect x="{x}" y="-1320" width="640" height="640" rx="100" fill="{colors[g]}"/>')
 text(x+320,-835,455,g,'#071323','middle')
 text(x+845,-830,490,f'{label}  {counts[g]}')
text(11250,-295,337,'Confidence in cell identity   /   Unmarked areas have not been classified','#c1ccdc')
for col,x in [('04',22150),('03',23095),('02',23430),('01',24256)]:
 side=-1 if col in ('04','03') else 1
 labelX=x-218 if side<0 else x+466
 parts.append(f'<g id="col{col}"><rect x="{labelX-187}" y="9125" width="374" height="275" rx="40" fill="#091723"/>')
 text(labelX,9338,210,col,'#fff','middle')
 for r in rows:
  if r['column']!=col:continue
  X=r['x'];y=r['y'];h=r['end']-y;cy=y+h/2;g=r['confidence'];c=colors[g]
  a=X if side<0 else X+248;b=labelX-side*175
  title=html.escape(f"{col} {r['id']} · {r['cell']} · {g} · {r['evidence']}")
  parts.append(f'''<g id="c{col}-{r['id']}"><title>{title}</title>
  <rect x="{X}" y="{y+1}" width="248" height="{h-2}" fill="{c}" fill-opacity=".19" stroke="{c}" stroke-width="4"/>
  <path d="M {a} {cy} H {b}" stroke="{c}" stroke-width="4"/>
  <rect x="{labelX-176}" y="{cy-20}" width="352" height="40" rx="5" fill="#071521" fill-opacity=".95"/>
  <text class="tag" x="{labelX-162}" y="{cy+12}">{r['id']}</text>
  <text class="tag" x="{labelX-71}" y="{cy+12}" style="fill:{c}">{r['cell']}</text>
  <text class="tag" x="{labelX+137}" y="{cy+12}" style="fill:{c}">{g}</text></g>''')
 parts.append('</g>')
parts.append('</svg>')
(base/'PIF-cells.svg').write_text('\n'.join(parts))
