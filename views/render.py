from pathlib import Path
base=Path(__file__).resolve().parent
from PIL import Image,ImageDraw,ImageFont,ImageEnhance
import numpy as np
W=2800
bg='#10171E'; white='#F5F5EF'; muted='#B3C0C9'; cyan='#45E8FF'; gold='#FFCA53'; pink='#FF87BE'
im=Image.new('RGB',(W,3440),bg)
d=ImageDraw.Draw(im)
def text(x,y,s,size=46,c=white,bold=False,anchor='lm'):
 f=ImageFont.truetype('/System/Library/Fonts/Supplemental/Arial'+(' Bold' if bold else '')+'.ttf',size)
 d.text((x,y),s,c,font=f,anchor=anchor)
def photo(name,brightness,sat):
 return ImageEnhance.Brightness(ImageEnhance.Color(Image.open(base/name)).enhance(sat)).enhance(brightness)
text(100,105,'Nintendo 64   /   PIF-NUS',76,white,True)
text(2700,108,'ROM coverage',56,muted,False,'rm')
die=photo('die.jpg',.82,.74)
die=die.resize((1590,round(die.height*1590/2400)),Image.Resampling.LANCZOS)
im.paste(die,(100,205))
for x,y,w,h,c,tag in [(415,1496,161,264,cyan,'A'),(676,1524,321,268,gold,'B')]:
 X,Y=100+round(x*.6625),205+round(y*.6625)
 R,B=X+round(w*.6625),Y+round(h*.6625)
 d.rectangle((X-4,Y-4,R+4,B+4),outline=bg,width=12)
 d.rectangle((X,Y,R,B),outline=c,width=6)
 mid=(X+R)//2
 d.line((mid,Y,mid,Y-58),c,6)
 d.ellipse((mid-39,Y-123,mid+39,Y-45),fill=c,outline=bg,width=4)
 text(mid,Y-82,tag,46,bg,True,'mm')
text(1780,293,'20×   /   Etched die',50,muted,True)
for y,tag,c,title,n,addr,chip in [(482,'A',cyan,'SM5 firmware','1,024 bytes','0x000 – 0x3FF','PIF microcontroller'),(956,'B',gold,'Boot ROM','1,984 bytes','0x000 – 0x7BF','VR4300 processor')]:
 d.ellipse((1780,y-43,1866,y+43),fill=c)
 text(1823,y+1,tag,48,bg,True,'mm')
 text(1900,y,title,65,c,True)
 text(1780,y+115,n,60,white,True)
 text(1780,y+209,addr,53,white)
 text(1780,y+297,chip,47,muted)
d.line((1780,1370,2700,1370),'#3A4956',3)
text(1780,1460,'Offsets start at zero in each file.',47,muted)
text(1780,1540,'Outlines show the storage arrays.',47,muted)
text(100,1745,'100×   /   Physical bit locations',60,white,True)
text(2700,1745,'Each dot marks one sampled bit.',46,muted,False,'rm')
rom=photo('rom.jpg',.56,.60)
im.paste(rom,(100,1825))
for boot in [False,True]:
 n=128 if boot else 64
 raw=(base.parent/'rom'/('pif.boot.bin' if boot else 'pif.sm5.ntsc.rom')).read_bytes()
 bits=np.unpackbits(np.frombuffer(raw+b'\xff'*(n*16-len(raw)),dtype='uint8')).reshape(8,n//32,2,32,8).transpose(0,2,1,3,4).reshape(16,n,8)
 bits=bits[::-1,:,::-1] if boot else bits[:,::-1,:]
 bits=bits.transpose(2,0,1).reshape(128,n)
 for j,row in enumerate(bits):
  for i,val in enumerate(row):
   x0,y0,dx,dy,slope=(7011,1036,127.56,52.12,.11) if boot else (303,248,127.4,52.13,.061)
   X=round(100+(x0+((i+1)//2)*dx+(-15 if i%2 else 15)-j*.06)*2600/15258)
   Y=round(1825+(y0+j*dy+i*slope)*2600/15258)
   unused=boot and j%16<2 and i>=96
   color=pink if unused else ((gold if boot else cyan) if val else ('#BA8426' if boot else '#1496AD'))
   d.ellipse((X-2,Y-2,X+2,Y+2),fill=color)
for x,txt,c in [(100,'A   8,192 bits',cyan),(1070,'B   15,872 bits',gold),(2700,'512 unused bits',pink)]:
 text(x,3250,txt,55,c,True,'rm' if x==2700 else 'lm')
text(100,3360,'Bright dots are 1s, dim dots are 0s. Pink marks 64 bytes outside the boot ROM file.',43,muted)
text(2700,3360,'Photos by John McMaster',37,muted,False,'rm')
im.save(base/'PIF-ROM-map.png')

