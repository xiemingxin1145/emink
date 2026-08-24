#!/usr/bin/env python3
"""Create a visual overview of the standalone 2.5D game layout."""
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont


root = Path(__file__).resolve().parents[1]
w, h, tile = 1600, 980, 43
camera_x, camera_z = -1.8, 0.8
y, x = np.mgrid[:h, :w]
top, bottom = np.array([123, 150, 148]), np.array([51, 77, 70])
gradient = (top[None, None, :] * (1 - y[:, :, None] / h) + bottom[None, None, :] * (y[:, :, None] / h)).astype("uint8")
canvas = Image.fromarray(gradient, "RGB").convert("RGBA")
draw = ImageDraw.Draw(canvas, "RGBA")
font_file = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
small, medium, large = (ImageFont.truetype(font_file, n) for n in (16, 19, 25))


def iso(px, pz, py=0):
    return (w * 0.49 + (px - pz - camera_x + camera_z) * tile, h * 0.51 + (px + pz - camera_x - camera_z) * tile * 0.48 - py * tile)


def polygon(points, color):
    draw.polygon(points, fill=color)


def diamond(px, pz, width, depth, color, height=0):
    polygon([iso(px-width/2,pz-depth/2,height),iso(px+width/2,pz-depth/2,height),iso(px+width/2,pz+depth/2,height),iso(px-width/2,pz+depth/2,height)],color)


def block(px,pz,width,depth,height,top_color,left,right,altitude=0):
    a,b,c,d=[iso(px-width/2,pz-depth/2,altitude),iso(px+width/2,pz-depth/2,altitude),iso(px+width/2,pz+depth/2,altitude),iso(px-width/2,pz+depth/2,altitude)]
    aa,bb,cc,dd=[iso(px-width/2,pz-depth/2,altitude+height),iso(px+width/2,pz-depth/2,altitude+height),iso(px+width/2,pz+depth/2,altitude+height),iso(px-width/2,pz+depth/2,altitude+height)]
    polygon([d,c,cc,dd],left);polygon([b,c,cc,bb],right);polygon([aa,bb,cc,dd],top_color)


def circle(position,rx,ry,color):
    px,pz=position
    draw.ellipse((px-rx,pz-ry,px+rx,pz+ry), fill=color)


def house(px,pz,scale=1,sect=False):
    block(px,pz,2.5*scale,1.9*scale,1.48*scale,"#e5dfcf","#c5b9a7","#afa58f")
    block(px,pz+scale,.55*scale,.055*scale,.88*scale,"#80624c","#694d3d","#755540")
    altitude=1.52*scale
    ridge,left,right,near,far=iso(px,pz,altitude+.66*scale),iso(px-1.57*scale,pz-.05*scale,altitude),iso(px+1.57*scale,pz-.05*scale,altitude),iso(px,pz+1.29*scale,altitude),iso(px,pz-1.29*scale,altitude)
    polygon([left,ridge,far],"#506479" if sect else "#46505b")
    polygon([left,near,ridge],"#394c62" if sect else "#35404a")
    polygon([ridge,near,right],"#566b80" if sect else "#4f5862")
    polygon([far,ridge,right],"#65798c" if sect else "#626b72")


def tree(px,pz,blossom=True):
    circle(iso(px,pz),tile*.4,tile*.16,(26,39,30,90))
    block(px,pz,.14,.14,1.42,"#836149","#554032","#694d3b")
    tx,tz=iso(px,pz,1.71)
    palette=("#e6a5b0","#f1bbc1","#cc899b") if blossom else ("#527661","#69886b","#435e4b")
    circle((tx-tile*.35,tz+tile*.1),tile*.58,tile*.41,palette[2])
    circle((tx+tile*.35,tz+tile*.05),tile*.62,tile*.44,palette[0])
    circle((tx,tz-tile*.24),tile*.70,tile*.50,palette[1])


def lantern(px,pz):
    block(px,pz,.22,.22,.65,"#aaa494","#918879","#9d9687")
    block(px,pz,.29,.29,.28,"#f2d49b","#d9ba82","#ebca91",.65)
    block(px,pz,.43,.43,.08,"#54616a","#404b53","#4b555c",.95)


portrait_cache={}


def character(px,pz,name,label):
    point=iso(px,pz)
    circle(point,tile*.37,tile*.14,(32,45,35,105))
    if name not in portrait_cache:
        image=Image.open(root/"assets"/"portraits"/(name+".webp")).convert("RGBA")
        image.thumbnail((96,145),Image.Resampling.LANCZOS)
        portrait_cache[name]=image
    image=portrait_cache[name]
    canvas.alpha_composite(image,(round(point[0]-image.width/2),round(point[1]-image.height)))
    box=draw.textbbox((0,0),label,font=small)
    draw.text((point[0]-(box[2]-box[0])/2,point[1]-image.height-20),label,font=small,fill="#f7ead1",stroke_width=2,stroke_fill="#34413b")


diamond(0,0,47,37,"#67846b")
diamond(15,9,12,16,"#62919d")
for i in range(15):diamond(-14+i*1.75,-1.2+math.sin(i*.35)*.3,1.56,1.25,"#c4b8a1")
for i in range(11):diamond(3.5+math.sin(i*.43)*.35,-5+i*1.55,1.3,1.38,"#beb49f")
for i in range(8):diamond(2.8+i*1.32,-5.7-i*.55,1.12,1.07,"#cabda9")
for i in range(6):block(11.5,5.6+i*.78,2.7,.68,.1,"#a17b5b","#74543e","#866245")

items=[]
for px,pz,b in [(-18,-8,1),(-14,-9,1),(-7,-8,0),(-5,-4,1),(0,-8,1),(5,-12,0),(16,-13,1),(-18,6,1),(-14,8,0),(-6,5,1),(1,11,1),(5,15,1),(15,15,0),(18,1,1)]:items.append((px+pz,lambda xx=px,zz=pz,bb=b:tree(xx,zz,bool(bb))))
for px,pz,s,k in [(-14,-5,1,0),(-10,-6.2,.88,0),(-16,2.2,.82,0),(-11.5,3.3,.7,0),(8.7,-11.5,1.22,1),(14,-9.6,1.04,1),(6,12.8,.74,0),(10.2,13.6,.66,0)]:items.append((px+pz,lambda xx=px,zz=pz,ss=s,kk=k:house(xx,zz,ss,bool(kk))))
for px,pz in [(-8,-1),(-3,-1),(1,-4),(5,-6),(9,-8),(3,4),(6,8)]:items.append((px+pz,lambda xx=px,zz=pz:lantern(xx,zz)))
for px,pz,name,label in [(-7.5,-.8,"shen-jinghong","SHEN JINGHONG"),(-1.8,-4.4,"xie-yunzhao","YUNZHAO"),(7.5,9.4,"su-wange","A-TANG"),(10,-8.2,"jue-ming","MASTER"),(-10,8.2,"yan-wuxie","YAN WUXIE")]:items.append((px+pz,lambda xx=px,zz=pz,nn=name,ll=label:character(xx,zz,nn,ll)))
for _,function in sorted(items,key=lambda item:item[0]):function()

draw.rounded_rectangle((24,20,330,157),radius=12,fill=(15,25,31,224),outline=(196,172,122,200),width=2)
draw.text((42,34),"SHEN JINGHONG  |  LV.1",font=medium,fill="#eee4d0")
for index,(label,value,color) in enumerate((("HEALTH",.88,"#d47775"),("SOUL",1,"#7dbbc9"),("CORRUPTION",.12,"#a582bf"))):
    py=75+index*23
    draw.text((43,py-2),label,font=small,fill="#eadfcf")
    draw.rounded_rectangle((153,py+3,302,py+13),radius=5,fill="#26353a")
    draw.rounded_rectangle((153,py+3,153+149*value,py+13),radius=5,fill=color)

draw.rounded_rectangle((w-392,20,w-24,121),radius=12,fill=(15,25,31,224),outline=(196,172,122,190),width=2)
draw.text((w-370,36),"MAIN QUEST / CHAPTER ONE",font=small,fill="#e1c692")
draw.text((w-370,67),"Find A-Tang at the fishing village",font=small,fill="#eee8dc")

draw.ellipse((30,h-162,156,h-36),fill=(15,27,31,150),outline=(214,188,133,190),width=2)
draw.ellipse((73,h-119,113,h-79),fill=(120,199,188,205),outline=(211,242,227,225),width=2)
for index,(label,fill) in enumerate((("TALK","#354941"),("ATTACK","#60483e"),("RESONANCE","#38566b"))):
    xx=w-310+index*100
    draw.rounded_rectangle((xx,h-116,xx+90,h-52),radius=18,fill=fill,outline="#c6ad81",width=1)
    bbox=draw.textbbox((0,0),label,font=small)
    draw.text((xx+(90-bbox[2])/2,h-93),label,font=small,fill="#f0e8db")

draw.text((w//2-232,24),"JIAN XIAN ZHUAN  ·  2.5D GAME STUDIO",font=large,fill="#f5ebd8",stroke_width=2,stroke_fill="#3c4c46")
output=root/"游戏画面预览.png"
canvas.convert("RGB").save(output,optimize=True)
print(output)
