#!/usr/bin/env python3
"""Generate FluxDev GRUB splash PNG (stdlib only, no PIL in build container)."""
import struct, zlib, pathlib
W,H=1024,768
FONT={"F":["11111","10000","11110","10000","10000","10000","10000"],"L":["10000","10000","10000","10000","10000","10000","11111"],"U":["10001","10001","10001","10001","10001","10001","01110"],"X":["10001","01010","00100","00100","00100","01010","10001"],"D":["11110","10001","10001","10001","10001","10001","11110"],"E":["11111","10000","11110","10000","10000","10000","11111"],"V":["10001","10001","10001","10001","10001","01010","00100"],"O":["01110","10001","10001","10001","10001","10001","01110"],"S":["01111","10000","10000","01110","00001","00001","11110"]," ":["00000"]*7}
text="FLUXDEV OS"; scale=14; tw=len(text)*6*scale; x0=(W-tw)//2; y0=300
rows=[]
for y in range(H):
 row=bytearray()
 for x in range(W):
  t=(x/W*0.6+y/H*0.4); r=int(28+t*90); g=int(11+t*20); b=int(38+t*130)
  cx,cy=(x-x0)//scale,(y-y0)//scale
  if 0<=cy<7 and 0<=cx<len(text)*6:
   ch=text[cx//6]; col=cx%6
   if col<5 and FONT[ch][cy][col]=="1": r,g,b=255,77,255
  row+=bytes((r,g,b))
 rows.append(b"\x00"+bytes(row))
def chunk(t,d): return struct.pack(">I",len(d))+t+d+struct.pack(">I",zlib.crc32(t+d)&0xffffffff)
png=b"\x89PNG\r\n\x1a\n"+chunk(b"IHDR",struct.pack(">IIBBBBB",W,H,8,2,0,0,0))+chunk(b"IDAT",zlib.compress(b"".join(rows)))+chunk(b"IEND",b"")
out=pathlib.Path("config/includes.binary/boot/grub/splash.png"); out.parent.mkdir(parents=True,exist_ok=True); out.write_bytes(png)
out2=pathlib.Path("config/includes.binary/isolinux/splash.png"); out2.parent.mkdir(parents=True,exist_ok=True); out2.write_bytes(png)
print("grub splash",len(png))
