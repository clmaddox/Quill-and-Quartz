"""Build small pen illustrations for the Script edition, snapped to the 945 LTE palette."""
from ctypes import CDLL,c_int,c_double,c_void_p,c_ubyte,POINTER
import math,json,zlib,struct
lib=CDLL('/usr/local/lib/libcairo.dylib')
def api(name,ret,*args):
    f=getattr(lib,'cairo_'+name);f.restype=ret;f.argtypes=args
    return f
P=c_void_p
D=c_double
def call(name,n):
    return api(name,None,P,*([D]*n))
move,line,curve,arc=[call(k,n) for k,n in [('move_to',2),('line_to',2),('curve_to',6),('arc',5)]]
def chunk(tag,data):
    return struct.pack('>I',len(data))+tag+data+struct.pack('>I',zlib.crc32(tag+data))

def build(work,night):
    w,h=176,298
    surf=api('image_surface_create',P,c_int,c_int,c_int)(0,w,h)
    ctx=api('create',P,P)(surf)
    for k in ('line_cap','line_join'):api('set_'+k,None,P,c_int)(ctx,1)
    def color(col):
        call('set_source_rgb',3)(ctx,*[x/255 for x in bytes.fromhex(col)])
    def paint(col,weight):
        color(col)
        if weight:call('set_line_width',1)(ctx,weight)
        call('stroke' if weight else 'fill',0)(ctx)
    def pen(col,weight,start,*parts):
        move(ctx,*start)
        for part in parts:
            (line if len(part)==2 else curve)(ctx,*part)
        paint(col,weight)
    def dot(x,y,r,col,weight=0):
        arc(ctx,x,y,r,0,math.tau)
        paint(col,weight)
    def slot(i):
        call('reset_clip',0)(ctx)
        call('identity_matrix',0)(ctx)
        call('translate',2)(ctx,22*(i%8),144+22*(i//8))
        call('rectangle',4)(ctx,0,0,22,22)
        call('clip',0)(ctx)
        if i<18 or i>=48:
            lean=.255
            if i==2:lean=.12
            if i in (6,7):lean=.04
            if i in (10,11,13):lean=.165
            matrix=(c_double*6)(1,0,-lean,1,11*lean,0)
            api('transform',None,P,POINTER(c_double))(ctx,matrix)
    ink='ffffff' if night else '000055'
    paper='000000' if night else 'ffffff'
    blue='55aaff' if night else '0055aa'
    green='55ffaa' if night else '00aa55'
    red='ff5555' if night else 'ff0055'
    gold='ffaa00'
    # Three identical curves, clipped by the sun's local rise and set minutes.
    for j,col in enumerate(['5555ff' if night else blue,gold,'aaaaaa']):
        edge=[]
        for sign in (1,-1):
            for k in range(361):
                u=(k if sign==1 else 360-k)/360
                theta=1.8*u-.9
                radius=109+sign*(.56+2.05*math.sin(math.pi*u)**.72)
                edge.append((88+radius*math.sin(theta),113+48*j-radius*math.cos(theta)))
        pen(col,0,*edge)
    for up in range(2):
        slot(up)
        pen(gold,0,(5,15),(5,7,17,7,17,15))
        pen(ink,1.4,(2,16),(7,14,14,17,20,14))
        pen(ink,1,(7,19),(10,18,12,20,15,18))
        y,dy=(2,1) if up else (8,-1)
        pen(ink,1.4,(8,y+3*dy),(11,y),(14,y+3*dy))
        pen(ink,1.3,(11,y),(11,8 if up else 2))
    slot(2)
    pen(red,1.7,(9,18),(7,15,0,10,4,5),(6,2,11,4,11,9),(14,1,22,3,19,9),(17,14,11,14,9,18))
    pen(red,1,(10,17),(12,15,16,15,19,12))
    for i in range(3):
        slot(3+i)
        dot(11,11,8,'ffff55');dot(11,11,8,'000055',1.1)
        for x in (8,14):pen('000055',1.6,(x,8),(x-.3,9))
        y=12+i*1.5
        pen('000055',1.3,(7,y),(9,16-i*2.5,13,16-i*2.5,15,y))
    for i in range(2):
        slot(6+i)
        gray="aaaaaa" if night else "555555"
        pen(gray if i else blue,1.4,(7,7),(15,14),(9,18),(12,4),(16,8),(6,15))
        if i:
            pen(paper,3.3,(4,4),(18,18))
            pen(gray,1.7,(4,4),(18,18))
    for i in range(10):
        slot(8+i)
        if i in (0,1,2,3):
            x,y=(11,11) if i<2 else (8,7)
            if i%2:
                pen(gold,0,(x+2,y-7),(x-8,y-6,x-9,y+9,x+3,y+7),(x+6,y+6),(x-1,y+7,x-4,y-3,x+2,y-7))
                pen(ink,1,(x+4,y-4),(x+8,y-4));pen(ink,1,(x+6,y-6),(x+6,y-2))
            else:
                dot(x,y,5,gold);dot(x,y,5,ink,1)
                for a in range(8):
                    t=a*math.pi/4
                    pen(gold,1.3,(x+6.6*math.cos(t),y+6.6*math.sin(t)),(x+9*math.cos(t+.10),y+9*math.sin(t+.10)))
            if i<2:continue
        if i==9:
            pen(blue,1.5,(2,9),(7,7,19,11,17,5),(16,3,13,4,13,6))
            pen(blue,1.2,(1,13),(8,11,23,11,19,17),(18,19,15,18,15,16))
            pen(blue,1,(4,16),(11,16));continue
        cloud=[(6,14),(0,14,1,7,6,8),(7,1,16,2,16,8),(21,6,22,14,16,14),(13,14,10,13,6,14)]
        if i in (2,3):
            cloud=[tuple(v+3 if k%2 else v+1 for k,v in enumerate(part)) for part in cloud]
        pen(paper,0,*cloud);pen(ink,1.4,*cloud)
        if i==5:
            for x in (6,11,16):pen(blue,1.5,(x,16),(x-.2,18,x-1,19,x-2,20))
        if i==6:
            for x in (5,11,17):
                for sign in (1,-1):pen(blue,1.2,(x-1.4,18+sign*1.4),(x+1.4,18-sign*1.4))
        if i==7:pen(gold,1.8,(12,12),(8,16),(13,16),(9,20))
        if i==8:
            for y in (17,20):pen(blue,1,(5,y),(16,y))
    for i in range(13):
        slot(18+i)
        def box(x,y):return (x-.255*(y-11),y)
        def bez(*p):return sum((box(*p[k:k+2]) for k in range(0,6,2)),())
        outline=[box(7,4),bez(4,4,4,5,4,8),box(4,15),bez(4,18,5,18,8,18),box(15,18),bez(18,18,18,17,18,14),box(18,7),bez(18,4,17,4,14,4),box(7,4)]
        if i:
            pen(green,0,box(7,5),box(5+i,5),box(5+i,17),box(7,17),bez(5,17,5,16,5,14),box(5,8),bez(5,6,5,5,7,5))
        pen(ink,1.25,*outline)
        pen(ink,1.7,box(4,7),box(4,15))
    slot(31)
    dot(11,11,4.4,ink);dot(11,11,2.3,paper)
    for i in range(9):
        slot(32+i)
        pen(ink,1.2,(6,7),(16,7),(18,7,18,8,17,10),(16,14),(16,15,15,15,14,15),(5,15),(3,15,3,14,4,12),(5,8),(5,7,5,7,6,7))
        pen(ink,1.4,(19,10),(18.5,12))
        if i:pen(red if i==1 else green,0,(6,8.5),(6+1.23*i,8.5),(5+1.23*i,13.5),(5,13.5))
    for k in range(2):
        slot(48+k)
        c=gold if k else ink
        pen(c,1.4,(6,15),(8,13,6,7,11,7),(16,7,14,13,16,15),(6,15))
        pen(c,1.5,(11,5),(11,7))
        pen(c,1.6,(10,17),(12,17))
        if k:
            pen(c,1.3,(3,10),(3,8,4,6,6,5))
            pen(c,1.3,(16,5),(18,6,19,8,19,10))
    slot(50)
    pen(red,1.65,(11,20),(3,20,2,11,8,7),(8,9,9,10,10,11),(12,8,13,6,11,2),(20,8,21,19,11,20))
    pen(gold,1.8,(9,17),(9,15,11,14,11,12),(12,14,14,15,13,17))
    slot(51)
    dot(11,12,7,ink,1.6)
    pen(ink,1.5,(9,2),(13,2))
    pen(ink,1.5,(11,2),(11,5))
    slot(52)
    pen(blue,1.6,(5,16),(14,16),(19,16,19,11,14,11),(8,11),(3,11,3,6,8,6),(16,6))
    dot(5,16,2,blue);dot(16,6,2,blue)
    slot(53)
    pen(ink,1.6,(9,3),(13,3))
    pen(ink,1.5,(8,5),(14,5),(16,5,16,6,16,7),(16,16),(16,18,16,18,14,18),(8,18),(6,18,6,18,6,16),(6,7),(6,5,6,5,8,5))
    pen(ink,1.7,(12,8),(9,12),(13,12),(10,15))
    # Render both date lengths with subpixel coverage in unused atlas space.
    call('reset_clip',0)(ctx)
    call('identity_matrix',0)(ctx)
    for y,length in [(254,72),(264,80)]:
        pen(ink if night else '000000',1.28,(25,y+5.65),
            (25+length*.32,y+5.1,25+length*.73,y+3.45,25+length,y+2.65))
    call('surface_flush',0)(surf)
    data=api('image_surface_get_data',POINTER(c_ubyte),P)(surf)
    rows=[]
    for y in range(h):
        row=[]
        for x in range(w):
            p=4*(w*y+x)
            alpha=data[p+3]
            if alpha<40:row.append(None);continue
            rgb=[data[p+j]+(0 if night else 255-alpha) for j in (2,1,0)]
            row.append(''.join('%02x'%(85*round(v/85)) for v in rgb))
        rows.append(row)
    call('destroy',0)(ctx);call('surface_destroy',0)(surf)
    name='PenNight' if night else 'PenDay'
    palette=sorted(set(c for row in rows for c in row if c))
    raw=b''.join(b'\0'+bytes(0 if not c else palette.index(c)+1 for c in row) for row in rows)
    png=bytes.fromhex('89504e470d0a1a0a')+chunk(b'IHDR',struct.pack('>IIBBBBB',w,h,8,3,0,0,0))+chunk(b'PLTE',bytes.fromhex('ff00ff'+''.join(palette)))+chunk(b'tRNS',bytes([0]))+chunk(b'IDAT',zlib.compress(raw))+chunk(b'IEND',b'')
    (work/'resources'/(name+'.png')).write_bytes(png)
    (work/'resources'/(name+'.json')).write_text(json.dumps(rows))

if __name__=='__main__':
    from pathlib import Path
    for night in (False,True):build(Path(__file__).parent,night)
