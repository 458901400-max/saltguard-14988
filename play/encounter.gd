extends RefCounted
## Cosmetic-only layer. It receives a snapshot after a committed action.
## Sampling a frame never advances combat or reads a source of randomness.
var elapsed := 100.0
var room := ""
var shielded := false
var hp_change := 0
var energy_change := 0
var gold_change := 0
var change_floor := false
var defeated := false

func clear():
    elapsed = 100.0
    room = ""
    shielded = false
    defeated = false
    change_floor = false

func capture(before,after,n: int,used: bool) -> String:
    elapsed=0.0
    room=before.grid[before.col][n]
    shielded=used
    hp_change=after.hp-before.hp
    energy_change=after.power-before.power
    gold_change=after.gems-before.gems
    change_floor=room=="gate" and after.status=="run"
    defeated=after.status=="lost"
    if after.status!="run": return after.status
    if change_floor: return "gate"
    if shielded: return "shield"
    if room in ["fang","claw"]: return "strike"
    return room

static func mote(g,p: Vector2,size: float,c: Color):
    g.draw_rect(Rect2((p-Vector2.ONE*size*.5).round(),Vector2.ONE*size),c)

static func flare(g,p: Vector2,scale: float,c: Color):
    var r := maxf(1,roundf(3*scale))
    g.draw_rect(Rect2((p-Vector2(r*2,r*.5)).round(),Vector2(4*r,r)),c)
    g.draw_rect(Rect2((p-Vector2(r*.5,r*2)).round(),Vector2(r,4*r)),c)

static func pulse(g,p: Vector2,r: float,c: Color,t: float):
    if t<0 or t>=1: return
    var radius := r*(1.0-pow(1.0-t,3))
    g.draw_arc(p,maxf(1.0,radius),0,TAU,24,Color(c,(1-t)*.85),4.0)
    g.draw_arc(p,maxf(1.0,radius*.72),-.4,1.55,12,Color(c,(1-t)*.52),3.0)

static func shield(g,p: Vector2,t: float,amount: float):
    var col: Color = g.ICE
    var r := 54+roundi(2.2*sin(t*4))
    g.draw_circle(p,r,Color(col,.115*amount))
    g.draw_arc(p,r,0,TAU,24,Color(col,.65*amount),3.0)
    for j in range(5):
        var angle := j*TAU/5+t*.35
        g.draw_arc(p,r+5,angle,angle+.38,7,Color(col,.85*amount),2.5)
        mote(g,p+Vector2.from_angle(angle)*(r+5),4,Color("#dffaff",amount))

func guard(g,a,d: int,t: float,step: int):
    if a.status=="won": return
    var x := 1098 if step<4 else 1024
    var y := 216+roundi(sin(t*2.25)*2)
    var accent: Color = [g.JADE,g.IRIS,g.GOLD][d]
    g.draw_rect(Rect2(x-44,272,88,6),Color("#0b1221"))
    for i in range(7):
        var u := fposmod(.55*t+i*.177,1.0)
        var side := -1 if i%2==0 else 1
        var p := Vector2(x+side*(32+6*sin(i*4+t)),265-84*u)
        mote(g,p,3,Color(accent,sin(u*PI)*.70))
    g.icon("sentinel"+str(d),x,y,3)
    if step==4:
        flare(g,Vector2(x-5,y-23),.95+sin(t*4)*.19,accent)

func preview(g,a,d: int,hero: Vector2,t: float):
    if a.status!="run" or g.review>=0 or g.tips or g.lesson!=null: return
    var n: int = g.pointed_lane()
    if n<0 or not a.valid(n,g.ward): return
    var tag: String = a.grid[a.col][n]
    var at := hero+Vector2(142,-14+roundi(sin(3*t)*4))
    if tag=="gate":
        at=Vector2(1024,156)
    else:
        g.draw_rect(Rect2(at.x-29,271,58,5),Color("#0c1926"))
        g.draw_circle(at,34,Color("#07131fd9"))
        g.draw_arc(at,34,0,TAU,16,Color(g.TINTS[tag],.77),2.0)
        g.icon(tag,at.x,at.y,3)
    var p := at-Vector2(0,41 if tag!="gate" else 19)
    for j in range(4):
        g.draw_rect(Rect2(p.x-9+2*j,p.y+3*j,18-j*4,3),g.GOLD)

func impact(g,hero: Vector2):
    var u := elapsed
    if u>=.84 or room=="": return
    var c: Color = g.ICE if shielded else g.TINTS.get(room,g.GOLD)
    var origin := hero+Vector2(44,-1)
    var hostile := room in ["claw","fang"]
    if change_floor:
        pulse(g,hero,88,g.GOLD,u/.6)
        for j in range(16):
            var k := fposmod(j*.078+u,1.0)
            var pt := hero+Vector2(sin(13.8*j)*68,45-138*k)
            mote(g,pt,3+j%3,Color(g.GOLD,(1-u)*sin(k*PI)))
        return
    if u<.48:
        var t := u/.48
        if hostile:
            var dx := 85-48*sin(t*PI)+t*t*26
            var target := hero+Vector2(dx,-8-12*sin(t*PI))
            g.icon(room,target.x,target.y,3,clampf((1-t)*2.4,0,1))
            for i in range(3):
                var start := origin+Vector2(-19+i*12,-52+float(i)*4)
                var v := Vector2(-42,82)
                var p1 := start+v*clampf(t*2.6-.6,0,1)
                var p2 := start+v*clampf(t*2.6,0,1)
                if p1.distance_to(p2)>1:
                    g.draw_line(p1,p2,Color(g.RED,(1-t)*.8),5)
                    g.draw_line(p1,p2,Color(g.PAPER,1-t),2)
        else:
            var p := hero+Vector2(83*(1.0-t),-13-28*sin(t*PI))
            g.icon(room,p.x,p.y,3,clampf((1-t)*2.5,0,1))
    if shielded:
        shield(g,hero,u*2,clampf(1-u*1.65,0,1))
        pulse(g,origin,59,c,u*1.8)
    elif hostile:
        pulse(g,origin,42,g.RED,u*2.7)
    else:
        pulse(g,hero,63,c,u*2)
    var age := u/.84
    for i in range(14):
        var angle := i*2.4+.7
        var v := Vector2.from_angle(angle)*float(39+i%5*9)
        var p := origin+v*(1-pow(1-age,2))+Vector2(0,41*age*age-19*age)
        var tone := Color(c if i%3 else g.PAPER,1.0-age)
        if i%4==0: flare(g,p,.95*(1-age),tone)
        else: mote(g,p,2+i%4,tone)
    var title := ""
    if shielded: title = g.lang("格挡","Blocked")
    elif hp_change!=0: title = "%+d HP"%hp_change
    elif energy_change>0: title = "%+d MP"%energy_change
    elif gold_change>0: title = g.lang("+%d 矿","+%d ore")%gold_change
    elif gold_change<0: title = g.lang("%d 矿","%d ore")%gold_change
    if not title.is_empty():
        var p := Vector2(hero.x-56,hero.y-61-21*age)
        var alpha := clampf((1-age)*3,0,1)
        g.draw_rect(Rect2(p.x,p.y-23,112,34),Color("#081425",.85*alpha))
        g.mid(title,p.x,p.y+1,112,19,Color(c,alpha),true)

func draw(g,a,d: int,hero: Vector2,step: int):
    var t: float = g.clock_time if g.motion else 0.0
    guard(g,a,d,t,step)
    if g.ward and g.review<0: shield(g,hero,t,1.0)
    g.icon("hero",hero.x,hero.y,3)
    if g.review>=0 or g.lesson!=null or g.tips: return
    if g.motion and elapsed<.84:
        impact(g,hero)
        if elapsed>.48: preview(g,a,d,hero,t)
    else:
        preview(g,a,d,hero,t)

func celebration(g):
    if not g.motion or elapsed>1.6: return
    for i in range(36):
        var t := elapsed*1.03-i%8*.043
        if t<=0 or t>1.32: continue
        var sign_x := 1 if i%2 else -1
        var x := 720+sign_x*(396+sin(i*2.1)*9+(18+i%9*32)*t)
        var y := 543-((486+i%6*62)*t)+493*t*t
        var c: Color = [g.GOLD,g.ICE,g.JADE,g.IRIS][i%4]
        var strength := clampf((1.32-t)*2.3,0,1)
        if i%5==0: flare(g,Vector2(x,y),1.1,Color(c,strength))
        else: mote(g,Vector2(x,y),4+i%4,Color(c,strength))
