extends Node2D
## One action path for mouse and keyboard. Only commit() advances the run.
const Mine = preload("res://mine.gd")
const Pixels = preload("res://pixels.gd")
const Grotto = preload("res://grotto.gd")
const Practice = preload("res://practice.gd")
const Feedback = preload("res://feedback.gd")
const Encounter = preload("res://encounter.gd")
const AUDIO = Rect2(1116,24,48,40)
const PRACTICE = Rect2(44,826,195,45)
const GUIDE_PRACTICE = Rect2(300,726,253,47)
const GUIDE_SOUND = Rect2(573,726,255,47)
const GUIDE_MOTION = Rect2(848,726,289,47)
const INK = Color("#08111d")
const PAPER = Color("#f0f4ff")
const LIGHT = Color("#b4c8dc")
const DIM = Color("#839ab4")
const LINE = Color("#283c52")
const GOLD = Color("#ffd77b")
const ICE = Color("#72ceff")
const JADE = Color("#72edcb")
const RED = Color("#ff8d85")
const IRIS = Color("#d3a5ff")
const NAMES = {"seal":"封印","claw":"利爪","fang":"狼牙","spring":"清泉",
               "shop":"商铺","cell":"法瓶","ore":"矿脉","gate":"守门人"}
const TINTS = {"seal":GOLD,"claw":RED,"fang":Color("#ffb279"),"spring":JADE,
               "shop":Color("#ffd3a3"),"cell":ICE,"ore":IRIS,"gate":RED}
const LANG = Rect2(1177,24,68,40)
const HELP = Rect2(1259,24,135,40)
const WARD = Rect2(44,696,288,91)
const RESET = Rect2(1130,698,119,86)
const NEXT = Rect2(1263,698,132,86)
const REPLAY = Rect2(1209,826,185,45)
const PREV = Rect2(44,703,158,65)
const FORWARD = Rect2(214,703,158,65)
const BACK = Rect2(1203,703,191,65)
const CLOSE_HELP = Rect2(1090,128,62,50)
const AGAIN = Rect2(383,592,210,60)
const REVIEW = Rect2(613,592,210,60)
const ROLL = Rect2(843,592,210,60)
const COL_X = 114
const COL_STRIDE = 263
const CARD_W = 226
const ROW_Y = 383
const ROW_STRIDE = 94
const CARD_H = 81

var s = Mine.new()
var ward := false
var trail: Array = []
var review := -1
var tips := false
var en := false
var pointer := Vector2(-100,-100)
var warning := ""
var warning_until := 0.0
var clock_time := 0.0
var jump_at := -100.0
var redraw_at := 0.0
var font := SystemFont.new()
var bold := SystemFont.new()
var pix
var caverns: Array = []
var sound=Feedback.new()
var encounter=Encounter.new()
var lesson=null
var motion:=true
var focus_lane: int=-1

func _ready():
    add_child(sound)
    texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
    trail = [s.fork()]
    var families := PackedStringArray(["Microsoft YaHei UI","Microsoft YaHei","PingFang SC",
        "Noto Sans CJK SC","Source Han Sans SC","WenQuanYi Micro Hei","Arial","DejaVu Sans"])
    font.font_names = families
    bold.font_names = families
    bold.font_weight = 700
    en = not font.has_char(0x76d0)
    pix = Pixels.new()
    for i in range(3):
        caverns.append(Grotto.new().render(i))

func _process(dt):
    clock_time += dt
    encounter.elapsed+=dt
    if not warning.is_empty() and clock_time>=warning_until:
        warning=""
        queue_redraw()
    if motion and clock_time>=redraw_at and not tips and lesson==null:
        redraw_at = clock_time + 1.0/24.0
        queue_redraw()

func lang(zh: String, english: String) -> String:
    return english if en else zh

func shown():
    return trail[review] if review >= 0 else s

func depth(a) -> int:
    # A replay shows the room that just resolved. A fallen guard never enters
    # the next floor. Only a live run advances to the next set of choices.
    var last_room: bool = review >= 0 or a.status != "run"
    var index := maxi(0,a.col - int(last_room))
    return mini(int(index / 5.0),2)

func seal_unreachable(a) -> bool:
    if a.status!="run" or a.marks>0: return false
    var step: int = a.col%5
    if step==3: return true
    if step!=2: return false
    var mark: int = a.grid[a.col].find("seal")
    return mark<0 or not a.valid(mark,false)

func coords(x: int,y: int) -> Rect2:
    return Rect2(COL_X+COL_STRIDE*x,ROW_Y+ROW_STRIDE*y,CARD_W,CARD_H)

func keybox(y: int) -> Rect2:
    return Rect2(41,ROW_Y+ROW_STRIDE*y+17,47,47)

func clear_run(seed_value: int):
    s = Mine.new(seed_value)
    trail = [s.fork()]
    review = -1
    ward = false
    warning = ""
    jump_at = -100.0
    pointer = Vector2(-100,-100)
    encounter.clear()
    sound.play_fx("switch")
    focus_lane=-1

func note(tag: String):
    warning = tag
    warning_until = clock_time+2.6
    sound.play_fx("reject")

func choose(n: int):
    var failure: String = s.reject(n,ward)
    if failure != "":
        note(failure)
        return
    s.commit(n,ward)
    sound.play_fx(encounter.capture(trail.back(),s,n,ward))
    trail.append(s.fork())
    focus_lane=-1
    ward = false
    warning = ""
    jump_at = clock_time

func toggle_ward():
    if not ward and s.power < 2:
        note("mana")
        return
    warning = ""
    ward = not ward
    sound.play_fx("raise" if ward else "lower")

func move_review(to: int):
    review = clampi(to,0,trail.size()-1)
    jump_at = -100
    warning = ""
    encounter.clear()
    focus_lane=-1
    sound.play_fx("switch")

func pointed_lane() -> int:
    if focus_lane>=0: return focus_lane
    for i in range(3):
        if coords(s.col%5,i).has_point(pointer) or keybox(i).has_point(pointer):
            return i
    return -1

func sound_toggle():
    sound.set_mute(not sound.muted)
    if not sound.muted: sound.play_fx("switch")

func change_motion():
    motion = not motion
    jump_at = -100.0
    encounter.clear()
    sound.play_fx("switch")

func open_practice():
    tips=false
    lesson=Practice.new()
    warning=""
    encounter.clear()
    sound.play_fx("switch")

func leave_practice():
    lesson=null
    pointer=Vector2(-100,-100)
    sound.play_fx("switch")

func handle(code):
    if code==KEY_M:
        sound_toggle()
    elif code==KEY_V:
        change_motion()
    elif code==KEY_L:
        en = not en
        sound.play_fx("switch")
    elif lesson!=null:
        if code in [KEY_G,KEY_ESCAPE] or (lesson.step==4 and code in [KEY_ENTER,KEY_KP_ENTER]):
            leave_practice()
        else:
            if code>=KEY_KP_1 and code<=KEY_KP_3: code=KEY_1+code-KEY_KP_1
            sound.play_fx(lesson.input(code))
    elif code==KEY_G:
        open_practice()
    elif code==KEY_H or code==KEY_F1:
        tips = not tips
        sound.play_fx("switch")
    elif tips:
        if code in [KEY_ESCAPE,KEY_ENTER,KEY_SPACE]: tips = false
    elif review >= 0:
        match code:
            KEY_LEFT: move_review(review-1)
            KEY_RIGHT: move_review(review+1)
            KEY_HOME: move_review(0)
            KEY_END: move_review(s.col)
            KEY_ESCAPE,KEY_T: review = -1
    elif code == KEY_T:
        move_review(s.col)
    elif code == KEY_R:
        clear_run(s.run_seed)
    elif code == KEY_N:
        clear_run(s.run_seed+1)
    elif s.status == "run":
        if code == KEY_SPACE: toggle_ward()
        elif code == KEY_ESCAPE:
            ward = false
            warning = ""
            focus_lane = -1
            pointer=Vector2(-100,-100)
        elif code in [KEY_UP,KEY_DOWN]:
            var n := pointed_lane()
            if n<0: n=s.lane
            focus_lane = posmod(n+(-1 if code==KEY_UP else 1),3)
            warning = ""
        elif code in [KEY_ENTER,KEY_KP_ENTER] and focus_lane>=0: choose(focus_lane)
        elif code >= KEY_1 and code <= KEY_3: choose(code-KEY_1)
        elif code >= KEY_KP_1 and code <= KEY_KP_3: choose(code-KEY_KP_1)
    queue_redraw()

func hit(p: Vector2) -> int:
    if lesson!=null: return lesson.hit(p)
    if tips:
        if GUIDE_PRACTICE.has_point(p): return KEY_G
        if GUIDE_MOTION.has_point(p): return KEY_V
        if GUIDE_SOUND.has_point(p): return KEY_M
        return KEY_ESCAPE if CLOSE_HELP.has_point(p) else 0
    if review < 0 and s.status != "run":
        if AGAIN.has_point(p): return KEY_R
        if REVIEW.has_point(p): return KEY_T
        if ROLL.has_point(p): return KEY_N
        if Rect2(1030,232,70,42).has_point(p): return KEY_L
        return 0
    if AUDIO.has_point(p): return KEY_M
    if LANG.has_point(p): return KEY_L
    if HELP.has_point(p): return KEY_H
    if review >= 0:
        if PREV.has_point(p): return KEY_LEFT
        if FORWARD.has_point(p): return KEY_RIGHT
        if BACK.has_point(p): return KEY_T
        return 0
    if s.col==0 and PRACTICE.has_point(p): return KEY_G
    if WARD.has_point(p): return KEY_SPACE
    if RESET.has_point(p): return KEY_R
    if NEXT.has_point(p): return KEY_N
    if REPLAY.has_point(p): return KEY_T
    for n in range(3):
        if keybox(n).has_point(p) or coords(s.col%5,n).has_point(p): return KEY_1+n
    return 0

func _input(e):
    if e is InputEventKey and e.pressed and not e.echo:
        handle(e.keycode)
    elif e is InputEventMouseMotion:
        focus_lane=-1
        pointer = e.position
        Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hit(pointer) else Input.CURSOR_ARROW)
        queue_redraw()
    elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
        pointer = e.position
        focus_lane=-1
        handle(hit(pointer))

func txt(t: String,x: float,y: float,size: int,c: Color=PAPER,strong: bool=false,width: float=-1.0,align: int=HORIZONTAL_ALIGNMENT_LEFT):
    var f = bold if strong else font
    if width > 0:
        while size > 11 and f.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x > width:
            size -= 1
    draw_string(f,Vector2(roundf(x),roundf(y)),t,align,width,size,c)

func mid(t: String,x: float,y: float,w: float,size: int,c: Color=PAPER,strong: bool=false):
    txt(t,x,y,size,c,strong,w,HORIZONTAL_ALIGNMENT_CENTER)

func icon(tag: String,x: float,y: float,k: float=3,alpha: float=1.0):
    var im = pix.icons[tag]
    var extent: Vector2 = im.get_size()*k
    var pos := (Vector2(x,y)-extent*.5).round()
    draw_texture_rect(im,Rect2(pos,extent),false,Color(1,1,1,alpha))

func box(r: Rect2,fill: Color,edge: Color=LINE,thick: int=1):
    draw_rect(r,fill)
    draw_rect(r.grow(-thick*.5),edge,false,thick)

func line(x,y,u,v,c: Color=LINE,w: float=1):
    draw_line(Vector2(x,y),Vector2(u,v),c,w)

func button(r: Rect2,value: String,bright: bool=false):
    var hot := r.has_point(pointer)
    var fg := INK if bright else (GOLD if hot else PAPER)
    box(r,(Color("#ffeab1") if hot else GOLD) if bright else (Color("#20364d") if hot else Color("#142336")),
        GOLD if hot or bright else Color("#39536c"),2 if hot else 1)
    mid(value,r.position.x+7,r.get_center().y+7,r.size.x-14,18,fg,true)

func name_of(tag: String) -> String:
    return tag.capitalize() if en else NAMES[tag]

func blurb(tag: String,d: int) -> String:
    match tag:
        "seal": return lang("−1 生命   +1 印","−1 HP   +1 seal")
        "claw": return lang("−3 生命   +2 矿","−3 HP   +2 ore")
        "fang": return lang("−2 生命   +1 矿","−2 HP   +1 ore")
        "spring": return lang("+3 生命","+3 HP")
        "cell": return lang("+3 法力","+3 MP")
        "shop": return lang("治疗 / 补法","Trade / mana")
        "ore": return lang("+3 矿石","+3 ore")
        "gate": return lang("−%d 生命   耗印","−%d HP   use seals")%(3+d)
    return ""

func reason(tag: String) -> String:
    match tag:
        "gate": return lang("先拿本层封印，才能通过关口。","Collect a seal before approaching the gate.")
        "lane": return lang("不能跨越两条矿道。请选择相邻或当前矿道。","Too far away. Move at most one lane at a time.")
        "safe": return lang("这里没有伤害。按空格收盾，再选择这条路。","No damage here. Lower the ward with Space first.")
        "mana": return lang("法力不足。开启护盾需要 2 点法力。","You need 2 MP to arm the ward.")
    return ""

func meter(x: int,tag: String,title: String,v: int,cap: int,tint: Color,bar: int):
    icon(tag,x+16,44,3)
    txt(title,x+49,38,17,LIGHT,true)
    txt("%d / %d"%[v,cap],x+49,39,19,PAPER,true,bar,HORIZONTAL_ALIGNMENT_RIGHT)
    for n in range(cap):
        var pitch := float(bar)/cap
        draw_rect(Rect2(x+49+roundi(n*pitch),52,floori(pitch)-3,10),tint if n<v else Color("#28394d"))

func header(a):
    draw_rect(Rect2(0,0,1440,88),Color("#0c1625"))
    icon("brand",63,44,3)
    txt(lang("岩盐哨兵","SALTGUARD"),102,43,28,PAPER,true,212)
    txt(lang("S A L T G U A R D","T H E   S A L T   M I N E S"),103,68,14,GOLD,true,202)
    line(317,20,317,68)
    meter(358,"heart",lang("生命","HP"),a.hp,10,Color("#ff7068"),178)
    meter(639,"shield",lang("法力","MP"),a.power,5,Color("#5fb9ff"),139)
    for j in range(2):
        var x := 881+j*136
        icon("gem" if j==0 else "seal",x+13,44,3)
        txt(lang("矿石","Ore") if j==0 else lang("封印","Seals"),x+45,36,16,LIGHT)
        txt(str(a.gems if j==0 else a.marks),x+45,66,25,IRIS if j==0 else GOLD,true)
    box(AUDIO,Color("#142336"),GOLD if AUDIO.has_point(pointer) else Color("#39536c"))
    icon("quiet" if sound.muted else "speaker",1140,44,2)
    button(LANG,lang("EN","中文"))
    button(HELP,lang("玩法   H","Guide   H"))
    line(0,87,1440,87,LINE,2)

func panorama(a,d: int):
    draw_texture_rect(caverns[d],Rect2(0,88,1440,240),false)
    var accent: Color = [JADE,IRIS,GOLD][d]
    var art_time: float=clock_time if motion else 0.0
    for j in range(43):
        var x := 405+((j*127)%958)
        var y := 301-int(fposmod(j*33.0+art_time*(5+j%12),184))
        var q := 2+j%3
        draw_rect(Rect2(x,y,q,q),Color(accent,.3+.28*sin(j+art_time*1.5)))
    for x in [160,248,282,381]:
        var rise := roundi(2*sin(art_time*7+x))
        draw_rect(Rect2(x*3-3,226+rise,6,9-rise),Color("#ffb540"))
        draw_rect(Rect2(x*3,222+rise,3,10),Color("#fff2b9"))
    var step := mini(a.col-5*d,5)
    var t := clampf((clock_time-jump_at)*4,0,1) if step>0 and review<0 and motion else 1.0
    var x := roundi(570+76*(step-1+sqrt(t)))
    var y := 234-roundi(sin(t*PI)*25)-roundi(sin(art_time*3)*2.0)
    draw_rect(Rect2(x-36,273,68,5),Color("#091320"))
    encounter.draw(self,a,d,Vector2(x,y),step)
    var title: String = lang(["荧石裂谷","紫晶回廊","烬火王庭"][d],["Fluorite Rift","Amethyst Hall","Cinder Court"][d])
    txt(lang("矿层  %02d  /  03","DEPTH  %02d  /  03")%(d+1),48,151,19,accent,true)
    txt(title,45,212,45,PAPER,true,352)
    line(49,236,96,236,accent,4)
    txt(lang("种子  %d      步数  %02d / 15","Seed  %d      Turn  %02d / 15")%[a.run_seed,a.col],48,277,20,LIGHT,true,362)
    line(0,328,1440,328,Color("#345069"),2)

func route_lane(k: int) -> int:
    # A gate resets lane to the centre, so read the input from the log.
    var seq: String = trail[k+1].history
    if seq.ends_with("*"): seq = seq.left(-1)
    return int(seq.right(1))-1

func board(a,d: int):
    var step: int = a.col-d*5
    var live: bool = a.status=="run" and review<0
    var active: Color = ICE if ward and live else GOLD
    var enabled := ward and live
    for i in range(4):
        var k := d*5+i
        for j in range(3):
            for n in range(maxi(0,j-1),mini(3,j+2)):
                var prev := i < step and route_lane(k)==j
                var used := prev and i+1<step and route_lane(k+1)==n
                var open: bool = live and prev and i+1==step and a.valid(n,enabled)
                var from := coords(i,j)
                var to := coords(i+1,n)
                line(from.end.x,from.get_center().y,to.position.x,to.get_center().y,
                    JADE if used else (active if open else Color("#293b50")),3 if used or open else 1.5)
    for j in range(3):
        var feasible: bool = live and a.valid(j,enabled)
        var r := keybox(j)
        var fg := active if feasible else DIM
        box(r,Color(active,.12) if feasible else Color("#101b2a"),fg if feasible else LINE,2)
        mid(str(j+1),r.position.x,r.position.y+32,r.size.x,23,fg,true)
    for i in range(5):
        var k := d*5+i
        var now := step==i and live
        var past := step>i
        var x := COL_X+COL_STRIDE*i
        var caption := lang("前路","Path")
        if i==4: caption = lang("关口","Gate")
        var failed: bool = past and i==step-1 and a.status in ["lost","sealed"]
        if past: caption = lang("已通过","Taken")
        if failed: caption = lang("阵亡","Fell") if a.status=="lost" else lang("封路","Sealed")
        if now: caption = lang("选择矿道","Choose a lane")
        var tint: Color = active if now else (JADE if past else DIM)
        mid("%02d   %s"%[k+1,caption],x,364,CARD_W,17,RED if failed else tint,true)
        for j in range(3):
            var r := coords(i,j)
            var selected := past and route_lane(k)==j
            var legal: bool = now and a.valid(j,enabled)
            var hot := now and pointed_lane()==j
            var faded := (past and not selected) or (now and not legal)
            var bg := Color("#132134")
            var border := LINE
            if faded: bg = Color("#0d1825")
            if selected:
                bg = Color("#341f2c") if failed else Color("#102c30")
                border = RED if failed else JADE
            elif legal:
                bg = Color("#142c43") if enabled else Color("#292721")
                border = active
            if hot:
                border = active if legal else RED
                bg = bg.lerp(border,.1)
            box(r,bg,border,2 if selected or now else 1)
            if selected or legal:
                draw_rect(Rect2(r.position.x,r.position.y+5,4,CARD_H-10),border)
            var tag: String = a.grid[k][j]
            var cy := r.get_center().y
            var left := r.position.x
            icon(tag,left+42,cy,3,.43 if faded else 1.0)
            var ink: Color = DIM if faded else TINTS[tag]
            txt(name_of(tag),left+81,cy-3,21,ink,true,126)
            if not en:
                var endx := left+81+bold.get_string_size(NAMES[tag],HORIZONTAL_ALIGNMENT_LEFT,-1,21).x+10
                txt(tag.to_upper(),endx,cy-5,13,DIM,true,left+CARD_W-endx-12)
            var effect := blurb(tag,d)
            if now and not legal:
                match a.reject(j,enabled):
                    "lane": effect = lang("无法跨道","Out of reach")
                    "safe": effect = lang("请先收盾","Lower ward")
                    "mana": effect = lang("法力不足","Need mana")
                    "gate": effect = lang("缺少封印","Need seal")
            if legal and enabled:
                var cost: int = -d if tag=="gate" else 0
                effect = lang("抵挡   −2 法力","Block   −2 MP") if cost==0 else lang("%d 生命  −2 法力","%d HP   −2 MP")%cost
            if legal and tag=="shop":
                if a.gems>=2:
                    var gain := mini(5,10-a.hp)
                    effect = lang("−2 矿   +%d 生命","−2 ore   +%d HP")%gain if gain>0 else lang("满血仍扣 2 矿","Full HP, −2 ore")
                else:
                    effect = lang("+1 法力","+1 MP") if a.power<5 else lang("法力已满","MP full")
            if selected and trail[k+1].history.ends_with("*"): effect = lang("护盾已用","Ward used")
            txt(effect,left+81,cy+24,17,LIGHT if not faded else DIM,false,136)

func totals(a) -> String:
    return lang("生命 %d     法力 %d     矿石 %d     封印 %d","HP %d     MP %d     Ore %d     Seals %d")%[a.hp,a.power,a.gems,a.marks]

func delta_text(before,after) -> String:
    var cells := PackedStringArray()
    for entry in [["hp",lang("生命","HP")],["power",lang("法力","MP")],["gems",lang("矿石","Ore")],["marks",lang("封印","Seals")]]:
        var diff: int = after.get(entry[0])-before.get(entry[0])
        if entry[0]=="hp" and after.col in [5,10] and after.status=="run":
            # Gate damage is applied before recovery. A zero net delta can
            # otherwise hide both the hit and the subsequent floor bonus.
            var damage := (3 if after.col==5 else 4) - (3 if after.history.ends_with("*") else 0)
            if damage>0:
                cells.append(lang("受伤 −%d  进层 +1","Hit −%d HP  New floor +1")%damage)
                continue
        if diff != 0: cells.append("%s %+d"%[entry[1],diff])
    return "    ".join(cells) if cells.size()>0 else lang("资源没有变化","No change")

func history_text(a) -> String:
    var steps := PackedStringArray()
    var buf := ""
    for i in range(a.col):
        var h: String = trail[i+1].history
        buf += h.substr(trail[i].history.length())
        if i%5==4 or i==a.col-1:
            steps.append(buf)
            buf = ""
    return "  /  ".join(steps) if not steps.is_empty() else "—"

func log_title(k: int) -> String:
    if k==0: return lang("出发","Start")
    var chosen := route_lane(k-1)
    var tag: String = s.grid[k-1][chosen]
    return lang("第 %02d 步    %d 号道 · %s","Turn %02d    Lane %d · %s")%[k,chosen+1,name_of(tag)] + (lang("  ·  护盾","  ·  Ward") if trail[k].history.ends_with("*") else "")

func hint_panel(a,d: int):
    var title := lang("本层目标   取得至少一枚封印","Goal   Take at least one seal")
    var message := lang("按 1 / 2 / 3 或点击亮框选路。第 1、3 列有封印。","Use 1 / 2 / 3 or click an outlined room. Seals appear in columns 1 and 3.")
    var color := GOLD
    if a.col>0:
        title = log_title(a.col)+"      "+delta_text(trail[a.col-1],a)
        color = JADE
        if a.marks>0:
            message = lang("封印已就绪。关口会消耗本层全部封印，造成 %d 点伤害。","Seal ready. The gate takes all seals and deals %d damage.")%(3+d)
        elif seal_unreachable(a):
            color = RED
            message = lang("已走不到本层封印。第 4 步后即使存活也会封路。按 R 重试。","No seal is reachable. Survive step 4 and the path will close. R retries.")
        elif a.col%5==2:
            message = lang("最后取印机会。错过本列封印，将在第 4 步后封路。","Last seal on this floor. Miss it and the path closes after step 4.")
        else:
            message = lang("先取封印，第四步后仍无封印会封路。悬停亮框查看结果。","Take a seal by step 4. Hover over a highlighted room to preview.")
    if ward:
        title = lang("护盾已就绪   抵消最多 3 点伤害","Ward armed   Absorbs up to 3 damage")
        message = lang("仅能进入有伤害的房间。按空格可收盾。","Choose a damaging room or press Space to lower the ward.")
        color = ICE
        if not (a.valid(0,true) or a.valid(1,true) or a.valid(2,true)):
            message = lang("当前没有可用护盾的路线。按空格收盾后继续。","No damaging room is in reach. Press Space to cancel the ward.")
    for n in range(3):
        if pointed_lane()!=n: continue
        var reason_tag: String = a.reject(n,ward)
        if reason_tag!="":
            title = lang("这条路暂时不可选","Unavailable")
            color = RED
            message = reason(reason_tag)
        else:
            var clone = a.fork()
            clone.commit(n,ward)
            var tag: String = a.grid[a.col][n]
            title = lang("预计 · %s     ","Preview · %s     ")%name_of(tag)+delta_text(a,clone)
            message = totals(clone)
            color = ICE
            if clone.status in ["lost","sealed"]:
                color = RED
                message = lang("此步将耗尽生命。","Lethal move.") if clone.status=="lost" else lang("此步后将因缺少封印而封路。","The route will seal behind you.")
            elif clone.status=="won":
                message = lang("此步可通关     ","Survives the last gate     ")+totals(clone)
            elif seal_unreachable(clone):
                color = RED
                message = lang("走这条路将无法取得封印。第 4 步后即使存活也会封路。","This leaves no seal within reach. The path closes after step 4.")
    if warning!="" and clock_time < warning_until:
        title = lang("无效选择   未扣资源，步数不变","Rejected   No resource or turn spent")
        color = RED
        message = reason(warning)
    txt(title,370,728,20,color,true,733)
    txt(message,370,769,18,LIGHT,false,736)

func footer(a,d: int):
    draw_rect(Rect2(0,674,1440,226),Color("#0d1929"))
    line(0,674,1440,674,LINE,2)
    line(44,807,1395,807)
    if review >= 0:
        button(PREV,lang("←   上一步","←   Previous"))
        button(FORWARD,lang("下一步   →","Next   →"))
        button(BACK,lang("退出复盘   T","Back   T"),true)
        txt(lang("复盘  %02d / %02d      ","Replay  %02d / %02d      ")%[review,s.col]+log_title(review),414,724,21,JADE,true,746)
        txt(delta_text(trail[review-1],a) if review>0 else totals(a),414,765,20,LIGHT,false,746)
        txt(lang("左右键逐步查看。Home 回到开局，End 回到最新一步。","Arrow keys to step. Home to start, End to latest."),801,856,17,DIM,false,592,HORIZONTAL_ALIGNMENT_RIGHT)
    else:
        var hover := WARD.has_point(pointer)
        box(WARD,Color("#173c58") if ward else Color("#10273e"),ICE if ward or hover else Color("#335673"),2)
        icon("shield",88,741,4,1 if a.power>=2 else .5)
        txt(lang("收起护盾","Lower ward") if ward else lang("开启护盾","Arm ward"),131,734,22,ICE,true,181)
        txt(lang("空格    消耗 2 法力","Space    Costs 2 MP"),131,766,17,LIGHT,false,189)
        if a.status=="run": hint_panel(a,d)
        for pair in [[RESET,"R",lang("重开","Retry")],[NEXT,"N",lang("新种子","New seed")]]:
            var r: Rect2 = pair[0]
            var hot := r.has_point(pointer)
            box(r,Color("#1d334a") if hot else Color("#132337"),GOLD if hot else LINE)
            mid(pair[1],r.position.x,r.position.y+34,r.size.x,21,GOLD,true)
            mid(pair[2],r.position.x,r.position.y+65,r.size.x,18,LIGHT)
        button(REPLAY,lang("路线复盘   T","Replay   T"))
        txt(lang("* 表示该步先按空格开盾","*  Arm before that move"),823,856,17,DIM,false,357,HORIZONTAL_ALIGNMENT_RIGHT)
    if review<0 and a.col==0:
        button(PRACTICE,lang("新手演练   G","Practice   G"))
        txt(lang("↑ ↓  预览路线      Enter  确认      M  音效","↑ ↓  Preview      Enter  Confirm      M  Audio"),260,856,17,LIGHT,false,534)
    else:
        txt(lang("行进记录","Route"),45,856,18,DIM,true)
        txt(history_text(a),152,857,22,PAPER,true,633)


func outcome():
    var success: bool = s.status=="won"
    var locked: bool = s.status=="sealed"
    var accent := GOLD if success else RED
    draw_rect(Rect2(0,0,1440,900),Color("#030811c9"))
    box(Rect2(321,212,798,488),Color("#0e1c2c"),accent,2)
    line(348,232,419,232,accent,4)
    button(Rect2(1030,232,70,42),lang("EN","中文"))
    icon("brand" if success else ("seal" if locked else "gate"),720,278,5)
    var headline := lang("三层矿洞已通过","All gates cleared") if success else (lang("矿道封闭","Sealed in") if locked else lang("哨兵倒下了","The guard fell"))
    mid(headline,338,375,764,40,accent,true)
    var why := lang("你带着 %d 枚矿石，穿过最后一道关口。","You crossed the last gate carrying %d ore.")%s.gems
    if not success:
        why = lang("未取得本层封印。先看第 1、3 列，再规划前四步。","You missed both seals. Plan for column 1 or 3.") if locked else lang("生命耗尽。可以在受伤前开盾，或在商铺用两枚矿石治疗。","No HP left. Arm a ward before damage or trade two ore to heal.")
    if not success and not locked:
        var previous=trail[s.col-1]
        var tile: String=s.grid[s.col-1][route_lane(s.col-1)]
        var raw: int={"seal":1,"claw":3,"fang":2,"gate":3+depth(s)}.get(tile,0)
        var hurt:=maxi(0,raw-(3 if s.history.ends_with("*") else 0))
        why=lang("第 %d 层 · %s 造成 %d 点伤害。出手前生命仅剩 %d。","Floor %d · %s dealt %d damage. You had %d HP.")%[depth(s)+1,name_of(tile),hurt,previous.hp]
    mid(why,351,420,738,20,LIGHT)
    line(387,451,1053,451)
    mid(lang("种子 %d     步数 %02d / 15     生命 %d     法力 %d","Seed %d     Turns %02d / 15     HP %d     MP %d")%[s.run_seed,s.col,s.hp,s.power],374,494,692,20,PAPER,true)
    mid(history_text(s),374,548,692,27,JADE,true)
    button(AGAIN,lang("重开   R","Retry   R"),not success)
    button(REVIEW,lang("查看复盘   T","Replay   T"),success)
    button(ROLL,lang("新种子   N","New seed   N"))
    if success: encounter.celebration(self)

func guide():
    draw_rect(Rect2(0,0,1440,900),Color("#030811db"))
    box(Rect2(256,102,928,696),Color("#101d2c"),Color("#52708b"),2)
    txt(lang("地下矿道指南","Field guide"),305,169,32,GOLD,true)
    txt(lang("L  切换语言      H / Esc  返回","L  Language       H / Esc  Back"),675,158,17,LIGHT,false,385,HORIZONTAL_ALIGNMENT_RIGHT)
    button(CLOSE_HELP,"×")
    txt(lang("每层走五步，三层通关。按 1 / 2 / 3 选上、中、下路。只能走同路或相邻一路。","15 turns, 3 floors. Pick the top, middle or bottom lane with 1 / 2 / 3. Never skip a lane."),306,220,20,PAPER,false,829)
    txt(lang("每层第 1、3 列有封印。第 4 步结束时无印就会封路。进入新层回中路并回复 1 生命。","Seals appear in columns 1 and 3. Have one by step 4. Surviving gates 1 and 2 grants 1 HP and recentres you."),306,258,19,LIGHT,false,829)
    line(305,286,1135,286)
    var tags := ["seal","gate","claw","fang","cell","spring","ore","shop"]
    for i in range(8):
        var x := 334+411*(i%2)
        var y := 331+70*int(i/2.0)
        var tag: String = tags[i]
        icon(tag,x,y,3)
        txt(name_of(tag),x+43,y+8,19,TINTS[tag],true,81)
        var detail := blurb(tag,0)
        if tag=="shop": detail = lang("2 矿换 5 生命，矿不足则 +1 法力","2 ore for 5 HP, else +1 MP")
        if tag=="gate": detail = lang("耗尽封印，受伤 3 / 4 / 5","All seals, −3 / 4 / 5 HP")
        txt(detail,x+125,y+7,17,LIGHT,false,245)
    line(305,589,1135,589)
    icon("shield",332,641,3)
    txt(lang("空格开盾    花 2 法力，抵消最多 3 点伤害。只能对受伤格使用。再按一次收起。","Space arms a ward. Spend 2 MP to block up to 3 damage. Damaging rooms only. Space again cancels."),378,648,19,ICE,true,755)
    txt(lang("生命上限 10，法力上限 5。生命为 0 时立即失败。按 T 复盘，左右键逐步回看。","HP cap 10, MP cap 5. Zero HP ends your run. Press T to replay with the arrow keys."),305,707,18,LIGHT,false,830)
    button(GUIDE_PRACTICE,lang("新手演练   G","Practice   G"))
    button(GUIDE_SOUND,(lang("音效已关","Sound off") if sound.muted else lang("音效已开","Sound on"))+"   M")
    button(GUIDE_MOTION,(lang("动效已开","Motion on") if motion else lang("动效已关","Motion off"))+"   V")

func _draw():
    if pix == null: return
    var a = shown()
    var d := depth(a)
    draw_rect(Rect2(0,0,1440,900),INK)
    header(a)
    panorama(a,d)
    board(a,d)
    footer(a,d)
    if s.status!="run" and review<0: outcome()
    if tips: guide()
    if lesson!=null: lesson.draw(self)
