extends SceneTree
## Input events through the root viewport, followed by reference state checks.
## Use rubric.md to judge another layout or a different art style.
var game
var failures := 0
const KEYS = ["1","1","2","2","1*","1","1","1*","1","1*","3","3","3","2","1*"]
const EXPECT = [[10,2,0,0],[9,2,0,1],[9,5,0,1],[9,5,0,1],[10,5,0,1],
    [10,3,0,0],[9,3,0,1],[9,5,0,1],[9,3,1,1],[9,5,1,1],[9,3,1,0],
    [8,3,1,1],[10,3,1,1],[10,5,1,1],[10,5,1,1],[8,3,1,0]]

func _initialize():
    run.call_deferred()

func record(ok: bool,what: String):
    if not ok: failures+=1
    print(("PASS " if ok else "FAIL ")+what)

func key(code: int,hold: bool=false):
    for down in [true,false]:
        var ev := InputEventKey.new()
        ev.keycode=code
        ev.pressed=down
        ev.echo=hold and down
        root.push_input(ev,true)

func click(x: float,y: float):
    var motion := InputEventMouseMotion.new()
    motion.position=Vector2(x,y)
    root.push_input(motion,true)
    for down in [true,false]:
        var ev := InputEventMouseButton.new()
        ev.position=Vector2(x,y)
        ev.button_index=MOUSE_BUTTON_LEFT
        ev.pressed=down
        root.push_input(ev,true)

func res_of(g) -> Array:
    return [g.hp,g.power,g.gems,g.marks]

func run():
    game=load("res://main.tscn").instantiate()
    root.add_child(game)
    await process_frame
    await process_frame
    var g = game.s
    record(g.grid[0]==["seal","fang","spring"] and res_of(g)==EXPECT[0],"R1 seed 17 first column and resources")
    key(KEY_1,true)
    key(KEY_H)
    key(KEY_1)
    record(game.tips and game.s.col==0,"Help blocks moves and key repeat is ignored")
    key(KEY_ESCAPE)
    var initial: bool = game.en
    click(1200,43)
    record(game.en!=initial,"Language button toggles")
    key(KEY_L)
    key(KEY_1)
    key(KEY_3)
    record(g.col==1 and g.history=="1" and res_of(g)==EXPECT[1] and game.warning=="lane","R2 1 then 3 stays on step 1")
    click(1188,743)
    click(120,744)
    click(190,611)
    record(game.s.col==0 and game.ward and game.warning=="safe","R3 ward on spring rejected at no cost")
    click(186,431)
    record(game.s.col==1 and res_of(game.s)==[10,0,0,1] and not game.ward,"R3 first seal with mouse ward")
    key(KEY_SPACE)
    record(not game.ward and game.warning=="mana" and game.s.power==0,"R3 empty mana prevents arming")
    key(KEY_R)
    key(KEY_2)
    key(KEY_1)
    record(game.seal_unreachable(game.s) and game.s.col==2 and game.s.status=="run","R2 21 cannot reach the last seal, no early lock")
    key(KEY_3)
    record(game.s.col==2 and game.s.status=="run","R2 unreachable seal cannot bypass adjacency")
    key(KEY_2)
    key(KEY_2)
    record(game.s.col==4 and game.s.status=="sealed","R4 unreachable seal locks only after turn four")
    key(KEY_R)
    key(KEY_2)
    key(KEY_2)
    record(not game.seal_unreachable(game.s) and game.s.valid(2,false),"R2 22 still has a path to the seal")
    key(KEY_R)
    for i in range(4): key(KEY_2)
    key(KEY_1)
    record(game.s.status=="sealed" and game.s.col==4 and game.s.history=="2222","R4 2222 seals the mine and freezes play")
    click(450,618)
    # Reach the first gate with 2 HP on a natural, unedited map.
    for c in [KEY_2,KEY_2,KEY_3,KEY_3,KEY_2]: key(c)
    record(game.s.status=="lost" and game.s.hp==0 and game.s.col==5,"R4 22332 is lethal at the first gate")
    key(KEY_T)
    record(game.review==5 and game.depth(game.shown())==0 and game.route_lane(4)==1,"R4 death at gate one stays on floor one in replay")
    key(KEY_T)
    key(KEY_R)
    for i in range(10): key(KEY_1)
    record(game.s.status=="lost" and game.s.col==10 and game.depth(game.s)==1,"R4 1111111111 is lethal at gate two on floor two")
    key(KEY_T)
    record(game.review==10 and game.depth(game.shown())==1,"R4 death at gate two stays on floor two in replay")
    key(KEY_T)
    key(KEY_R)
    print("Seed 17 / turn | action | room | [HP, MP, ore, seals] | status")
    var correct := true
    for i in range(15):
        var token: String = KEYS[i]
        var lane := int(token[0])-1
        var tag: String = game.s.grid[i][lane]
        if token.ends_with("*"): key(KEY_SPACE)
        key(KEY_1+lane)
        await process_frame
        print("%02d | %s | %s | "%[i+1,token,tag],res_of(game.s)," | ",game.s.status)
        if i in [4,9]:
            record(game.depth(game.s)==int((i+1)/5.0),"R4 surviving gate advances the live view on turn "+str(i+1))
        if game.s.col!=i+1 or res_of(game.s)!=EXPECT[i+1]:
            print("FIRST DIVERGENCE step=",i+1," expected=",EXPECT[i+1])
            correct=false
            break
    record(correct and game.s.status=="won" and game.s.history=="11221*111*11*33321*","R5 original 15 key choices finish at 8 HP")
    click(720,617)
    var intact: bool = game.review==15
    for i in range(14,-1,-1):
        key(KEY_LEFT)
        var right_floor := int(maxi(0,i-1)/5.0)
        intact = intact and game.review==i and res_of(game.shown())==EXPECT[i] and game.depth(game.shown())==right_floor
    key(KEY_1)
    key(KEY_R)
    key(KEY_N)
    record(intact and game.s.col==15 and game.s.status=="won" and game.review==0,"Replay walks 16 snapshots without rewriting a result")
    key(KEY_END)
    click(1311,734)
    record(game.review==-1 and game.s.status=="won","Replay exit returns to the terminal screen")
    key(KEY_R)
    record(game.s.col==0 and game.trail.size()==1 and not game.ward and game.s.run_seed==17,"R6 reset all state")
    for k in range(15):
        var item: String = KEYS[k]
        if item.ends_with("*"): click(141,734)
        click(185+263*(k%5),421+94*(int(item[0])-1))
    record(game.s.status=="won" and res_of(game.s)==EXPECT[15],"R5 independent mouse-only clear")
    click(955,622)
    record(game.s.run_seed==18 and game.s.col==0 and game.s.status=="run","R6 next seed by mouse")
    print("PLAYTEST_FAILURES=",failures)
    quit(0 if failures==0 else 1)
