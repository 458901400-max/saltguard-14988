extends RefCounted
## A disposable practice state. The live run is never passed into this class.
const Mine = preload("res://mine.gd")
const CLOSE = Rect2(1128,128,66,46)
const ACTION = Rect2(690,659,470,64)
const EXIT = Rect2(280,662,184,58)
const REPEAT = Rect2(485,662,180,58)
var sample = Mine.new(17)
var step := 0
var feedback := ""
var raised := false

func card(i: int) -> Rect2:
    return Rect2(280+300*i,370,280,166)

func restart():
    sample = Mine.new(17)
    step=0
    feedback=""
    raised=false

func hit(point: Vector2) -> int:
    if CLOSE.has_point(point) or EXIT.has_point(point): return KEY_ESCAPE
    if REPEAT.has_point(point): return KEY_R
    if ACTION.has_point(point):
        if step==4: return KEY_ESCAPE
        if step==0: return KEY_SPACE
        return KEY_1 if step==1 else KEY_2
    if step<4:
        for j in range(3):
            if card(j).has_point(point): return KEY_1+j
    return 0

func input(code: int) -> String:
    if code==KEY_R:
        restart()
        return "switch"
    if step==4: return ""
    if code==KEY_SPACE:
        if step!=0:
            feedback="hold" if raised else "mana"
            return "reject"
        raised=true
        step=1
        feedback=""
        return "raise"
    if code<KEY_1 or code>KEY_3: return ""
    var n := code-KEY_1
    if step==0:
        feedback="shield"
        return "reject"
    if n!=(0 if step==1 else 1):
        feedback="lane" if sample.reject(n,raised)=="lane" else "target"
        return "reject"
    if not sample.commit(n,raised):
        feedback="target"
        return "reject"
    step+=1
    raised=false
    feedback=""
    return ["","","shield","strike","shop"][step]

func draw(g):
    g.draw_rect(Rect2(0,0,1440,900),Color("#040913e0"))
    g.box(Rect2(217,97,1006,698),Color("#0d1b2b"),Color("#476681"),2)
    g.icon("lantern",286,152,3)
    g.txt(g.lang("新手演练","Practice"),326,164,32,g.PAPER,true,280)
    g.txt(g.lang("独立练习　不改变当前进度","Practice only · Your run stays intact"),622,159,18,g.LIGHT,false,478,HORIZONTAL_ALIGNMENT_RIGHT)
    g.button(CLOSE,"×")
    for i in range(4):
        var r := Rect2(280+222*i,204,212,5)
        g.draw_rect(r,g.JADE if step>i else (g.GOLD if step==i else g.LINE))
    var titles = [
        g.lang("01　先按空格，准备护盾","01   Arm your ward with Space"),
        g.lang("02　走上路，带盾取印","02   Collect a seal with the ward"),
        g.lang("03　向中路移动，换取矿石","03   Take the middle lane for ore"),
        g.lang("04　在商铺用矿石治疗","04   Trade your ore for health"),
        g.lang("演练完成　你掌握了取印、换道和交易","Practice complete   Seal, move, trade")]
    var details = [
        g.lang("每层要带一枚封印过门。开盾后再走进伤害格，才会用掉 2 点法力。","Each gate needs a seal. Arming costs nothing until you enter a damaging room."),
        g.lang("选 1 号道。护盾能挡住封印的 1 点伤害，生命会保持在 10。","Pick lane 1. Blocking the seal's 1 damage keeps you at 10 HP."),
        g.lang("现在在上路，只能去上路或中路。按 2 迎战利爪，失去 3 生命，得到 2 矿。","Only your lane and its neighbour are reachable. Press 2 to trade 3 HP for 2 ore."),
        g.lang("按 2 进入商铺。它会自动扣除 2 矿，回复最多 5 生命，生命上限为 10。","Press 2. The shop automatically takes 2 ore and heals up to 5 HP, capped at 10."),
        g.lang("正式挑战每层走 5 步。记得在第 1 或第 3 列取印，留些法力对付守门人。","Each floor takes 5 moves. Take a seal in column 1 or 3 and save mana for the gate.")]
    g.txt(titles[step],280,274,29,g.JADE if step==4 else g.GOLD,true,875)
    var msg: String = details[step]
    match feedback:
        "shield": msg=g.lang("这一步先按空格备盾，再取封印。练习不会耗用正式局的资源。","Arm the ward with Space first. Your live resources stay untouched.")
        "hold": msg=g.lang("护盾已经备好。按 1 取印，看看它怎样抵消伤害。","The ward is ready. Press 1 to block the seal's damage.")
        "mana": msg=g.lang("练习局的法力已经用完。按 2 继续。","No mana left in practice. Press 2 to continue.")
        "lane": msg=g.lang("不能从上路直接到下路。按 2 走到相邻的中路。","You cannot jump two lanes. Press 2 to move to the middle.")
        "target": msg=g.lang("试试金框标出的路线。这次选择没有扣除任何资源。","Try the outlined lane. No resources were spent.")
    g.txt(msg,281,323,20,g.LIGHT if feedback=="" else g.RED,false,875)
    for j in range(3):
        var r:=card(j)
        var tag: String = sample.grid[sample.col][j] if step!=4 else ["seal","claw","shop"][j]
        var selected := step in [1,2,3] and j==(0 if step==1 else 1)
        var marked: Color = g.JADE if step==4 else (g.GOLD if selected else g.LINE)
        g.box(r,Color("#2a2925") if selected else Color("#14263a"),marked,2)
        g.icon(tag,r.position.x+140,416,4)
        var num := str(j+1)+"   " if step!=4 else ""
        g.mid(num+g.name_of(tag),r.position.x+10,481,260,21,g.TINTS[tag],true)
        var effect: String = g.blurb(tag,0)
        if step==1 and selected: effect=g.lang("挡住 1 伤害　−2 法力","Block 1 damage    −2 MP")
        if step==3 and selected: effect=g.lang("−2 矿　+3 生命","−2 ore   +3 HP")
        if step==4: effect=[g.lang("第 1 步　开盾取印","1   Shield + seal"),g.lang("第 2 步　换道取矿","2   Move + mine"),g.lang("第 3 步　回满生命","3   Heal to full")][j]
        g.mid(effect,r.position.x+8,514,264,17,g.LIGHT)
    var data = [["heart",g.lang("生命","HP"),sample.hp,g.RED],["shield",g.lang("法力","MP"),sample.power,g.ICE],
                ["gem",g.lang("矿石","Ore"),sample.gems,g.IRIS],["seal",g.lang("封印","Seals"),sample.marks,g.GOLD]]
    for i in range(4):
        var x:=310+i*225
        var cell: Array=data[i]
        g.icon(cell[0],x,595,2)
        g.txt("%s   %d"%[cell[1],cell[2]],x+30,604,22,cell[3],true,167)
    var actions = [g.lang("空格　准备护盾","Space   Arm the ward"),g.lang("1　取封印","1   Take seal"),g.lang("2　走中路","2   Move to the middle"),
        g.lang("2　进商铺","2   Visit shop"),g.lang("返回正式挑战　Enter","Return to your run   Enter")]
    g.button(EXIT,g.lang("退出　Esc","Back   Esc"))
    g.button(REPEAT,g.lang("重练　R","Retry   R"))
    g.button(ACTION,actions[step],true)
    g.mid(g.lang("可直接点击金色按钮。按 G 或 Esc 随时退出演练。","Click the gold button to try a move. G or Esc returns to your run."),265,763,910,16,g.DIM)
