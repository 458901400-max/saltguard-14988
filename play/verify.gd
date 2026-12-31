extends SceneTree
## Portable acceptance suite. Copy THIS file alone into the root of a finished
## candidate project (beside project.godot) to test the public contract in brief.md.
const Mine = preload("res://mine.gd")
const ROUTE = ["1","1","2","2","1*","1","1","1*","1","1*","3","3","3","2","1*"]
# Selected lane after floor reset (zero based), HP, MP, ore, seals.
const EXPECTED = [
    [0,9,2,0,1], [0,9,5,0,1], [1,9,5,0,1], [1,10,5,0,1], [1,10,3,0,0],
    [0,9,3,0,1], [0,9,5,0,1], [0,9,3,1,1], [0,9,5,1,1], [1,9,3,1,0],
    [2,8,3,1,1], [2,10,3,1,1], [2,10,5,1,1], [1,10,5,1,1], [0,8,3,1,0]]
var failures := 0
var visited := {}
var stage

func _initialize():
    run.call_deferred()

func check(ok,label):
    if not ok: failures+=1
    print(("PASS " if ok else "FAIL ")+label)

func pack_run(g) -> Array:
    return [g.lane,g.hp,g.power,g.gems,g.marks,g.col,g.status,g.history,g.run_seed]

func rejected(g,n:int,w:bool) -> bool:
    var before := pack_run(g)
    var map_copy: Array = g.grid.duplicate(true)
    return not g.valid(n,w) and not g.commit(n,w) and pack_run(g)==before and g.grid==map_copy

func frozen(g) -> bool:
    for index in range(3):
        if not rejected(g,index,false) or not rejected(g,index,true): return false
    return true

func press(code,repeating: bool=false):
    var e := InputEventKey.new()
    e.pressed = true
    e.echo = repeating
    e.keycode = code
    stage._input(e)

func solve(g):
    if g.status=="won": return g if g.col==15 and g.hp>0 else null
    if g.status!="run" or g.col>=15: return null
    var key := [g.col,g.lane,g.hp,g.power,g.marks,g.gems]
    if visited.has(key): return null
    visited[key] = true
    var order := ["seal","cell","spring","shop","ore","fang","claw","gate"]
    if g.marks>0: order = ["cell","spring","shop","ore","seal","fang","claw","gate"]
    for tile in order:
        for i in range(3):
            if g.grid[g.col][i]!=tile: continue
            for shield in [true,false] if tile in ["claw","gate","fang"] else [false,true]:
                if not g.valid(i,shield): continue
                var child = g.fork()
                if child==null or not child.commit(i,shield) or child.col!=g.col+1: continue
                var got = solve(child)
                if got!=null: return got
    return null

# Independent copy of the draw order from R1. Do not read the candidate's map
# to construct the answer. This catches callers that ignore the supplied seed.
func expected_map(k: int) -> Array:
    var random := RandomNumberGenerator.new()
    random.seed = k
    var tokens := ["claw","spring","cell","fang","ore","shop"]
    var expected := []
    for floor_id in range(3):
        for step in range(1,6):
            var rooms := []
            for lane in range(3):
                rooms.append(tokens[random.randi_range(0,5)])
            if step==1 or step==3: rooms[random.randi_range(0,2)] = "seal"
            expected.append(rooms if step!=5 else ["gate","gate","gate"])
    return expected

func check_inputs():
    var maps_ok := true
    var init_ok := true
    var history_ok := true
    for k in range(1,65):
        var g = Mine.new(k)
        var correct := expected_map(k)
        if g.grid!=correct or Mine.new(k).grid!=correct:
            if maps_ok: print("MAP DIVERGENCE seed=",k)
            maps_ok=false
        if pack_run(g)!=[1,10,2,0,0,0,"run","",k]:
            if init_ok: print("INITIAL DIVERGENCE seed=",k," got=",pack_run(g))
            init_ok=false
        if g.grid!=correct: continue
        for lane in range(3):
            var first = Mine.new(k)
            if not first.commit(lane,false) or first.history!=str(lane+1):
                if history_ok: print("LOG DIVERGENCE seed=",k," choice=",lane+1)
                history_ok=false
    check(maps_ok,"R1 all 64 exact seeded layouts on two independent starts")
    check(init_ok,"R1 all 64 initial resource and seed tuples")
    check(history_ok,"R5 three opening records on each seed")

func replay_witness(k: int,solved) -> bool:
    # Search uses forks. Replay the resulting actions on a fresh, unedited run.
    if solved==null: return false
    var fresh = Mine.new(k)
    var route: String = solved.history
    var cursor := 0
    for turn in range(15):
        if cursor>=route.length() or route[cursor] not in ["1","2","3"]: return false
        var n := int(route[cursor])-1
        cursor+=1
        var ward := cursor<route.length() and route[cursor]=="*"
        if ward: cursor+=1
        if not fresh.commit(n,ward) or fresh.col!=turn+1: return false
    return cursor==route.length() and fresh.status=="won" and pack_run(fresh)==pack_run(solved) and fresh.grid==expected_map(k)

func generation():
    var g = Mine.new(17)
    check(pack_run(g)==[1,10,2,0,0,0,"run","",17],"R1 initial values")
    check(g.grid==Mine.new(17).grid and g.grid!=Mine.new(18).grid,"R1 generation")
    check(g.grid[0]==["seal","fang","spring"],"R1 seed 17 first column SEAL FANG SPRING")
    var pattern := true
    for k in range(1,65):
        var grid: Array = Mine.new(k).grid
        if grid.size()!=15:
            pattern=false
            break
        for j in range(15):
            var c: Array = grid[j]
            if c.size()!=3 or c.count("seal")!=int(j%5 in [0,2]) or c.count("gate")!=(3 if j%5==4 else 0):
                pattern = false
            for tile in c:
                if tile not in ["seal","claw","fang","spring","ore","cell","shop","gate"]: pattern=false
    check(pattern,"R1 64 maps, 3 floors, 5 columns, 3 lanes, paired seals and gates")
    var twin = g.fork()
    var ok: bool = twin!=null and twin.commit(0,false) and g.col==0 and g.hp==10 and twin.marks==1
    check(ok,"R1 independent branches")

func resources():
    var g = Mine.new(17)
    check(rejected(g,-1,false) and rejected(g,3,true),"R2 out-of-range inputs")
    check(g.commit(0,false) and pack_run(g)==[0,9,2,0,1,1,"run","1",17] and rejected(g,2,false),"R2 seed 17 no skips")
    check(g.commit(1,false) and g.hp==6 and g.gems==2,"R2 adjacent move and unguarded claw")
    check(g.commit(1,false) and g.hp==10 and g.gems==0,"R3 real shop, upper HP cap")
    g = Mine.new(17)
    g.hp=4
    check(g.commit(2,false) and g.hp==7,"R3 spring grants exactly 3 below the cap")
    check(rejected(g,0,false) and rejected(g,0,true),"R2 bottom cannot jump directly to top")
    g = Mine.new(17)
    var original := pack_run(g)
    var before: Array = g.grid.duplicate(true)
    var pure := true
    for n in range(3):
        for raised in [false,true]:
            var permitted: bool = g.valid(n,raised)
            if permitted!=(n!=2 or not raised) or pack_run(g)!=original or g.grid!=before: pure=false
    check(pure,"R2 valid reports correct choices without side effects")
    check(g.commit(1,false) and g.hp==8 and g.gems==1,"R3 unguarded fang takes 2 HP and gives 1 ore")
    g = Mine.new(17)
    check(rejected(g,2,true) and g.commit(0,true) and g.hp==10 and g.power==0 and g.marks==1,"R3 safe tile rejected and seed 17 ward cost")
    check(rejected(g,1,true) and g.commit(0,false) and g.power==3,"R3 insufficient mana, cell")
    g = Mine.new(17)
    g.grid[0][1]="claw"
    check(g.commit(1,true) and g.power==0 and g.hp==10 and g.gems==2,"R3 guarded claw")
    g.grid[1][1]="shop"
    g.hp=4
    check(g.commit(1,false) and g.hp==9 and g.gems==0,"R3 trade pays 2 ore for 5 health")
    g.grid[2][1]="shop"
    check(g.commit(1,false) and g.power==1 and g.hp==9,"R3 shop fallback grants 1 MP")
    g = Mine.new(17)
    g.grid[0][1]="shop"
    g.gems=3
    check(g.commit(1,false) and g.gems==1 and g.hp==10,"R3 mandatory purchase at full HP")
    g = Mine.new(17)
    g.grid[0][1]="ore"
    g.grid[1][1]="cell"
    g.power=4
    check(g.commit(1,false) and g.gems==3 and g.commit(1,false) and g.power==5,"R3 ore and mana cap")

func endings():
    var g = Mine.new(17)
    g.hp=1
    check(g.commit(1,false) and g.status=="lost" and g.hp==0 and frozen(g),"R4 1 HP fang, loss freezes")
    g = Mine.new(17)
    for i in range(4):
        g.grid[i][1]="ore"
        g.commit(1,false)
    check(g.status=="sealed" and g.col==4 and g.gems==12 and frozen(g),"R4 four ores, no seal, lock freezes")
    g = Mine.new(17)
    g.col=4
    check(rejected(g,1,true) and rejected(g,1,false),"R4 missing seal bars gate even with ward")
    g.marks=2
    g.hp=7
    check(g.commit(0,false) and pack_run(g).slice(0,7)==[1,5,2,0,0,5,"run"],"R4 gate spends both seals, heals 1, recentres")
    g = Mine.new(17)
    g.col=14
    g.marks=1
    g.hp=5
    check(g.commit(2,false) and g.status=="lost" and g.col==15 and frozen(g),"R4 lethal final gate takes priority over victory")
    for start_col in [4,9]:
        g=Mine.new(17)
        g.col=start_col
        g.marks=1
        g.hp=3 if start_col==4 else 4
        check(g.commit(1,false) and g.hp==0 and g.status=="lost" and frozen(g),"R4 lethal gate before floor heal at turn "+str(start_col+1))
    g = Mine.new(17)
    g.col=3
    g.hp=1
    check(g.commit(0,false) and g.status=="lost" and frozen(g),"R4 death before seal check")

func play_route():
    stage = load("res://main.tscn").instantiate()
    root.add_child(stage)
    await process_frame
    var original := pack_run(stage.s)
    press(KEY_2,true)
    check(pack_run(stage.s)==original,"R2 held number cannot auto-commit")
    press(KEY_R)
    press(KEY_1)
    press(KEY_3)
    check(pack_run(stage.s)==[0,9,2,0,1,1,"run","1",17],"R2 keyboard ignores a skipped lane")
    press(KEY_R)
    press(KEY_SPACE)
    press(KEY_1)
    check(pack_run(stage.s)==[0,10,0,0,1,1,"run","1*",17],"R3 keyboard ward and seal")
    press(KEY_R)
    var seq := ""
    var valid_run := true
    for i in range(15):
        var cmd: String = ROUTE[i]
        seq += cmd
        if cmd.ends_with("*"): press(KEY_SPACE)
        press(KEY_1+int(cmd[0])-1)
        var expected: Array = EXPECTED[i]+[i+1,"won" if i==14 else "run",seq,17]
        var observed := pack_run(stage.s)
        if observed!=expected:
            print("FIRST DIVERGENCE seed=17 turn=",i+1," key=",cmd," expected=",expected," observed=",observed)
            valid_run=false
            break
    check(valid_run,"R5 keyboard replay checks all 15 steps")
    print("SEED 17 ",stage.s.history," hp ",stage.s.hp," mp ",stage.s.power," ore ",stage.s.gems)
    var terminal := pack_run(stage.s)
    press(KEY_SPACE)
    press(KEY_3)
    check(stage.s.status=="won" and frozen(stage.s) and terminal==pack_run(stage.s),"R4 win freezes")
    press(KEY_R)
    check(pack_run(stage.s)==[1,10,2,0,0,0,"run","",17] and stage.s.grid==Mine.new(17).grid,"R6 reset")
    press(KEY_N)
    check(pack_run(stage.s)==[1,10,2,0,0,0,"run","",18] and stage.s.grid==Mine.new(18).grid,"R6 next seed")
    press(KEY_SPACE)
    press(KEY_1)
    check(pack_run(stage.s)==[0,10,0,2,0,1,"run","1*",18],"R3 seed 18 first claw can be guarded")
    press(KEY_R)
    check(pack_run(stage.s)==[1,10,2,0,0,0,"run","",18],"R6 retry keeps the new seed and restores spent mana")
    press(KEY_SPACE)
    press(KEY_N)
    check(pack_run(stage.s)==[1,10,2,0,0,0,"run","",19] and stage.s.grid==expected_map(19),"R6 second N advances to seed 19")
    press(KEY_1)
    check(pack_run(stage.s)==[0,7,2,2,0,1,"run","1",19],"R6 changing seed clears the pending ward")
    stage.queue_free()

# These are the physical inputs in rubric.md. Expected states are fixed here,
# independent of the submitted move logic. No answer fixture is read at run time.
func fields(row: Array) -> Dictionary:
    return {"lane":row[0],"hp":row[1],"power":row[2],"gems":row[3],"marks":row[4],
        "col":row[5],"status":row[6],"history":row[7],"run_seed":row[8]}

func agent_case(id: String,rule: String,start: Array,actions: Array):
    var initial := pack_run(stage.s)
    var correct: bool = initial==start and stage.s.grid==expected_map(start[8])
    var report := {"schema":"saltguard.inputs.v1","case":id,"rule":rule,
        "start":fields(start),"observed_start":fields(initial),"start_ok":correct,"events":[]}
    var keys := {"1":KEY_1,"2":KEY_2,"3":KEY_3,"Space":KEY_SPACE,"R":KEY_R,"N":KEY_N}
    if not correct:
        print("FIRST DIVERGENCE case=",id," at start expected=",start," observed=",initial)
    for i in range(actions.size()):
        var key: String = actions[i][0]
        var want: Array = actions[i][1]
        press(keys[key])
        var actual := pack_run(stage.s)
        var grid_ok: bool = stage.s.grid==expected_map(want[8])
        var ok: bool = actual==want and grid_ok
        if not ok and correct:
            print("FIRST DIVERGENCE case=",id," event=",i+1," key=",key,
                " expected=",want," observed=",actual," grid_match=",grid_ok)
        correct = correct and ok
        report.events.append({"input":key,"expected":fields(want),"observed":fields(actual),
            "grid_ok":grid_ok,"ok":ok})
    report["ok"]=correct
    if OS.get_cmdline_user_args().has("--cases"):
        print("CASE ",JSON.stringify(report))
    check(correct,rule+" agent case "+id+" ("+str(actions.size())+" key presses)")

func agent_inputs():
    await process_frame
    stage=load("res://main.tscn").instantiate()
    root.add_child(stage)
    await process_frame
    # lane (0-based), HP, MP, ore, seals, completed moves, result, route, seed.
    var home := [1,10,2,0,0,0,"run","",17]
    var top := [0,9,2,0,1,1,"run","1",17]
    var guarded := [0,10,0,0,1,1,"run","1*",17]
    var shop := [1,10,2,0,1,3,"run","122",17]
    agent_case("A","R2",home,[["1",top],["3",top]])
    agent_case("B","R3",top,[["R",home],["Space",home],["3",home],["1",guarded]])
    agent_case("C","R3",guarded,[["R",home],["1",top],["2",[1,6,2,2,1,2,"run","12",17]],["2",shop]])
    var middle := [1,8,2,1,0,1,"run","2",17]
    var claw := [1,5,2,3,0,2,"run","22",17]
    var locked := [1,10,2,1,0,4,"sealed","2222",17]
    agent_case("D","R4",shop,[["R",home],["2",middle],["2",claw],
        ["2",[1,10,2,1,0,3,"run","222",17]],["2",locked],["1",locked]])
    var fallen := [1,0,2,4,0,5,"lost","22332",17]
    agent_case("E","R4",locked,[["R",home],["2",middle],["2",claw],
        ["3",[2,4,2,3,1,3,"run","223",17]],["3",[2,2,2,4,1,4,"run","2233",17]],
        ["2",fallen],["3",fallen]])
    var commands := [["R",home]]
    var before := home
    var record := ""
    for i in range(ROUTE.size()):
        var step: String=ROUTE[i]
        if step.ends_with("*"): commands.append(["Space",before])
        record+=step
        before=EXPECTED[i]+[i+1,"won" if i==14 else "run",record,17]
        commands.append([step[0],before])
    commands.append(["3",before])
    agent_case("F","R5",fallen,commands)
    var next_seed := [1,10,2,0,0,0,"run","",18]
    agent_case("G","R6",before,[["R",home],["N",next_seed],["1",[0,7,2,2,0,1,"run","1",18]],["R",next_seed]])
    stage.queue_free()

func run():
    check_inputs()
    generation()
    resources()
    endings()
    var count := 0
    var replicated := 0
    for n in range(1,65):
        visited.clear()
        var solved = solve(Mine.new(n))
        if solved!=null:
            count+=1
            if replay_witness(n,solved): replicated+=1
            else: print("WITNESS REPLAY FAILED seed=",n," route=",solved.history)
        else: print("NO WITNESS seed=",n)
    check(count==64,"R5 reachable "+str(count)+"/64")
    check(replicated==64,"R5 fresh replay "+str(replicated)+"/64")
    await play_route()
    await agent_inputs()
    print("FAILURES=",failures)
    quit(0 if failures==0 else 1)
