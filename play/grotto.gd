extends RefCounted
## Procedural tour of three mines, drawn at one-third of the game resolution.
## All primitives share a pixel grid. This never consumes the layout RNG.
const W = 480
const H = 80
const TONES = [
    ["#0d1629","#132a40","#185365","#269094","#5ad6c6","#b1fff1","#fff0b4","#ffb055","#ff6341"],
    ["#16172d","#292243","#563b65","#88609b","#c190dd","#eee0ff","#fff6ac","#f8a037","#ff5849"],
    ["#1a1422","#351c32","#692d3d","#b2443d","#ed7454","#ffe0a2","#fff5a2","#f9bf39","#fe672c"]
]
var art: Image
var rng := RandomNumberGenerator.new()
var t: Array = []

func block(x: int,y: int,w: int,h: int,c: Color):
    var area := Rect2i(x,y,w,h).intersection(Rect2i(0,0,W,H))
    if area.has_area(): art.fill_rect(area,c)

func tri(x1: int,y1: int,x2: int,y2: int,x3: int,y3: int,c: Color):
    # Filled triangle, with clipped integer scanlines.
    var p := [Vector2i(x1,y1),Vector2i(x2,y2),Vector2i(x3,y3)]
    for y in range(maxi(0,mini(y1,mini(y2,y3))),mini(H,maxi(y1,maxi(y2,y3))+1)):
        var lo: int = W + 1
        var hi: int = -1
        for k in range(3):
            var a: Vector2i = p[k]
            var b: Vector2i = p[(k+1)%3]
            if a.y == b.y or y < mini(a.y,b.y) or y > maxi(a.y,b.y): continue
            var x := roundi(a.x+(y-a.y)*float(b.x-a.x)/(b.y-a.y))
            lo = mini(lo,x)
            hi = maxi(hi,x)
        if lo <= hi: block(lo,y,hi-lo+1,1,c)

func glow(x0: int,y0: int,r: int,c: Color,factor: float):
    for y in range(maxi(0,y0-r),mini(H,y0+r+1)):
        for x in range(maxi(0,x0-r),mini(W,x0+r+1)):
            var w := maxf(0,1.0-Vector2(x-x0,y-y0).length()/r)
            if w>0: art.set_pixel(x,y,art.get_pixel(x,y).lerp(c,w*w*factor))

func shard(x: int,y: int,h: int,tilt: int,w: int):
    var pt := x+tilt
    var yy := y-h
    var tip := yy+int(h*.27)
    var mid := int(tilt*.68)
    var pivot := x+mid
    tri(pt,yy,pivot-w,tip,pivot+1,tip+2,t[5])
    tri(pt,yy,pivot+1,tip+2,pivot+w,tip,t[4])
    tri(pivot-w,tip,pivot+1,tip+2,x,y,t[4])
    tri(pivot-w,tip,x-w,y,x,y,t[3])
    tri(pivot+1,tip+2,x,y,x+w,y,t[3])
    tri(pivot+1,tip+2,pivot+w,tip,x+w,y,t[2])
    block(pt,yy,1,2,t[5])
    block(pivot-w,tip,2,1,t[5])

func cluster(x: int,y: int,h: int):
    glow(x,y-int(h*.48),int(h*1.5),t[4],.42)
    shard(x-3,y,int(h*.75),-int(h*.44),maxi(2,int(h*.17)))
    shard(x+3,y,int(h*.65),int(h*.47),maxi(2,int(h*.14)))
    shard(x,y,h,int(h*.15),maxi(2,int(h*.18)))
    for j in range(8):
        block(x+rng.randi_range(-8,8),y-rng.randi_range(0,3),rng.randi_range(1,4),2,t[rng.randi_range(1,3)])

func rock_face(x: int,y: int,w: int,shade: int):
    block(x,y,w,90,t[shade])
    block(x,y,w,1,t[shade+2])
    for i in range(0,w,4):
        var by := y+rng.randi_range(1,3)
        var hh := rng.randi_range(4,24)
        block(x+i,by,3,hh,t[shade+1])
        block(x+i+1,by+1,1,int(hh*.45),t[shade+2])
        block(x+i,by+hh-1,3,2,t[shade])
        if i%12==0: block(x+i+1,by,4,1,t[shade+2])

func pillar(x: int,y: int,h: int,w: int,shade: int):
    block(x-w,y-h,w*2+1,h,t[shade])
    block(x+w-1,y-h,2,h,t[shade+1])
    block(x-w,y-h,1,h,t[shade+1])
    for k in range(4,h,6):
        block(x-w,y-k,w*2+1,1,t[shade])
        if k<12: block(x+w-1,y-k,2,1,t[shade+2])
    for b in [y-3,y-h-1]:
        block(x-w-2,b,w*2+5,3,t[shade])
        block(x-w-1,b,w*2+3,1,t[shade+2])

func gateway(x: int,y: int):
    glow(x,y-16,46,t[7],.58)
    block(x-16,y-25,33,26,t[1])
    tri(x-18,y-20,x,y-38,x+18,y-20,t[1])
    for side in [-1,1]:
        pillar(x+side*14,y+1,26,3,0)
        pillar(x+side*20,y+1,17,1,1)
        block(x+side*14-1,y-30,3,5,t[0])
        block(x+side*14,y-31,1,5,t[4])
        for i in range(13):
            block(x+side*i,y-37+i,2,3,t[0])
            block(x+side*i,y-38+i,1,1,t[4])
            block(x+side*i,y-33+i,1,1,t[7])
        for j in range(3):
            block(x+side*14-1,y-20+5*j,2,2,t[7])
    for i in range(-8,9):
        var up := 26-absi(i)
        block(x+i,y-up,1,up+1,t[8] if abs(i)>5 else t[7])
        if abs(i)<=5: block(x+i,y-up+4,1,up-3,t[6])
        if abs(i)<=3: block(x+i,y-up+9,1,up-8,Color("#fff9df"))
    for k in range(-3,4):
        block(x+k,y-30+absi(k),1,7-2*absi(k),t[7])
    block(x-1,y-28,3,3,t[6])
    glow(x,y-11,25,t[7],.35)
    for k in range(6):
        block(x-10-k*2,y+2*k,21+4*k,2,t[1])
        block(x-10-k*2,y+2*k,21+4*k,1,t[3])
        block(x-5-k,y+2*k,11+2*k,1,t[7])

func pendulum(x: int,y: int,h: int):
    for j in range(1,y-1,4):
        block(x-1,j,3,3,t[1])
        block(x,j,1,4,t[3])
        block(x+1,j,1,1,t[4])
    block(x-3,y-2,7,3,t[1])
    block(x-2,y+1,5,1,t[5])
    glow(x,y+4,h,t[4],.46)
    tri(x-4,y+4,x,y,x,y+h,t[5])
    tri(x+4,y+4,x,y,x,y+h,t[3])
    tri(x-3,y+4,x+3,y+4,x,y+h-3,t[4])
    block(x,y+4,1,h-5,t[5])

func foundry():
    # Behind the foreground masonry. Each spill has a bright edge and a dark core.
    for f in [[161,19,6],[215,30,12],[281,13,8],[363,25,14],[393,9,6]]:
        var x: int = f[0]
        var y: int = f[1]
        var w: int = f[2]
        block(x-2,y-2,w+4,55,t[1])
        glow(x+int(w*.5),y+15,w+15,t[8],.58)
        block(x,y,w,59-y,t[8])
        block(x+1,y,w-2,59-y,t[7])
        block(x+2,y+5,1,51-y,t[6])
        for j in range(3,w-1,3):
            block(x+j,y+3+j,1,40-j,t[8])
        block(x-3,y-1,w+6,2,t[1])
        block(x-2,y-4,w+4,3,t[2])
        block(x-1,y,w+2,1,t[6])
        for j in range(3):
            block(x-1+j*2,y-7,1,3,t[1])
    for j in range(48):
        var x := 132+(j*41)%270
        var y := 14+(j*23)%38
        block(x,y,1,1,t[7] if j%3!=1 else t[6])

func floor_features(depth: int):
    if depth==1:
        for info in [[152,18,16],[201,8,11],[218,21,13],[264,11,18],[295,17,12],[355,7,17],[380,15,12]]:
            pendulum(info[0],info[1],info[2])
    if depth==2:
        for base in [135,235,368]:
            for x in range(base,base+55):
                var y := 4+roundi(9*sin(PI*(x-base)/55.0))
                block(x,y,1,2,t[0])
                if x%3==0: block(x,y,1,1,t[3])
        for p in [261,389]:
            tri(p-8,7,p+8,7,p,27,t[1])
            tri(p-5,7,p+5,7,p,24,t[8])
            block(p,9,1,10,t[6])
            block(p-2,14,5,1,t[7])

func render(depth: int) -> ImageTexture:
    art = Image.create(W,H,false,Image.FORMAT_RGBA8)
    rng.seed = 7861+depth*73
    for hex in TONES[depth]: t.append(Color(hex))
    for y in range(H):
        block(0,y,W,1,t[1].lerp(t[3],clampf(y*.018,0,1)))
    for x in [180,255,300,360]:
        glow(x,37,65,t[4],.7)
    for k in range(140):
        var x := rng.randi_range(0,W-1)
        var y := rng.randi_range(0,H-1)
        block(x,y,rng.randi_range(2,16),1,art.get_pixel(x,y).lightened(.038))
    for q in range(2):
        for i in range(22):
            var x := rng.randi_range(0,W-1)
            var y := rng.randi_range(14,53)+q*6
            var w := rng.randi_range(7,39)
            var c: Color = t[2-q].lerp(t[3-q],rng.randf_range(.1,.6))
            tri(x-w,75,x,y,x+w,75,c)
            tri(x,y,x+w,75,x-3,75,c.lightened(.047))
    if depth==2: foundry()
    # Distant aqueduct and shafts of light.
    for j in range(22):
        var x := 94+j*18
        block(x,44,5,34,t[1])
        block(x+3,44,2,34,t[2])
        tri(x,52,x,44,x+11,44,t[1])
        tri(x+4,52,x+4,44,x-6,44,t[1])
    block(85,42,410,3,t[1])
    block(85,42,410,1,t[3])
    for i in range(0,475,4):
        block(i,40,2,2,t[1])
    for x in [124,160,236,252,290,373,399]:
        var height := rng.randi_range(12,28)
        pillar(x,42,height,3,1)
        if x%4==0:tri(x-4,42-height,x,33-height,x+4,42-height,t[1])
    for n in range(5):
        var ox := 193+int(n*31)+rng.randi_range(-12,12)
        var w := rng.randi_range(2,15)
        for j in range(64):
            var x := ox-int(j*.62)
            var clr: Color = t[5]
            for k in range(w):
                art.set_pixel(x+k,j,art.get_pixel(x+k,j).lerp(clr,.1))
    for k in range(42):
        var x := rng.randi_range(20,458)
        var size := int(3+pow(absf(x-252)/240,2)*18)+rng.randi_range(0,7)
        tri(x-13,0,x+2,size,x+8,0,t[1])
        tri(x,0,x+2,size,x+9,0,t[2])
    for x in range(0,W,5):
        var y := int(3+pow(absf(x-239)/237,4)*33+sin(x*.1)*2)
        y = maxi(1,y + rng.randi_range(-2,3))
        block(x,0,5,y,t[0])
        if rng.randf()<.3:
            block(x+3,y,1,rng.randi_range(3,11),t[0])
    floor_features(depth)
    # Far ground and the beacon.
    for x in range(0,480,8):
        rock_face(x,rng.randi_range(56,68),9,1)
    rock_face(287,53,95,0)
    gateway(333,44)
    for x in [170,270,375]:
        pillar(x,65,26 if x!=170 else 49,3,0)
    for x in range(0,480,7):
        var z := int(sin(x*.09)*2.0)
        rock_face(x,64+z,7,0)
    # Foreground bridge and glowing seams.
    block(120,63,271,4,t[1])
    for j in range(30):
        block(120+j*9,63,8,1,t[4])
        block(120+j*9,64,8,1,t[2])
    for x in [160,248,282,381]:
        block(x-1,52,3,10,t[0])
        block(x-2,51,5,2,t[1])
        block(x,47,2,5,t[7])
        glow(x,50,8,t[7],.65)
        block(x,49,1,2,t[6])
    for side in [0,1]:
        for j in range(12):
            var x := j*8 if side==0 else W-8*(j+1)
            rock_face(x,7+int(j*4)+rng.randi_range(-2,8),9,0)
        for j in range(4):
            var x := 429+13*j if side==1 else 44+19*j
            var length := rng.randi_range(17,41)
            block(x,0,1,length,t[0])
            for k in range(2,length,5):
                block(x-1,k,3,2,t[0])
    for k in [[410,65,25],[432,70,40],[453,59,21],[118,70,28],[145,70,14],[391,71,16],[287,74,11],[234,75,6],[181,75,9],[368,58,11]]:
        cluster(k[0],k[1],k[2])
    for x in range(0,W,4):
        var u := rng.randi_range(72,80)
        block(x,u,6,80-u,t[0])
        if x<170:
            for y in range(H):
                for i in range(4):
                    art.set_pixel(x+i,y,art.get_pixel(x+i,y).lerp(Color("#07111c"),clampf(1.29-float(x)/141,.04,.91)))
    return ImageTexture.create_from_image(art)
