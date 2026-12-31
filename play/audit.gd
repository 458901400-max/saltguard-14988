extends SceneTree
## Optional independent audit. Breadth-first search keeps one witness for each
## resource state within a turn. All six actions are checked even when illegal.
const Mine = preload("res://mine.gd")
const COST = {"claw":3,"fang":2,"seal":1}
const ORE = {"claw":2,"fang":1,"ore":3}
var checked := 0
var states := 0
var outcomes := {"run":0,"lost":0,"sealed":0,"won":0,"rejected":0}

func state(g) -> Array:
    return [g.col,g.lane,g.hp,g.power,g.marks,g.gems,g.status]

func predict(old: Array,index: int,guarded: bool,room: String) -> Array:
    # This model only consumes the old tuple and room token. It never reads
    # valid(), reject(), commit(), constants or effects from the game.
    var turn: int = old[0]+1
    var tax: int = {5:3,10:4,15:5}.get(turn,0) if room=="gate" else COST.get(room,0)
    if absi(index-old[1])>1 or (room=="gate" and old[4]==0): return []
    if guarded and (tax==0 or old[3]<2): return []
    var purchase: bool = room=="shop" and old[5]>=2
    var gold: int = old[5]+ORE.get(room,0)-(2 if purchase else 0)
    var mana: int = old[3]-(2 if guarded else 0)
    if room=="cell": mana+=3
    if room=="shop" and not purchase: mana+=1
    var seals: int = old[4]+int(room=="seal")
    if room=="gate": seals = 0
    var health: int = old[2]-maxi(tax-(3 if guarded else 0),0)
    health += (3 if room=="spring" else 0)+(5 if purchase else 0)
    var result := "run"
    if health<=0:
        result="lost"
    elif turn==15:
        result="won"
    elif turn in [4,9,14] and seals==0:
        result="sealed"
    elif turn in [5,10]:
        index=1
        health+=1
    return [turn,index,clampi(health,0,10),mini(mana,5),seals,gold,result]

func audit(seed_value: int) -> bool:
    var frontier: Array = [Mine.new(seed_value)]
    var victory := false
    for turn in range(15):
        var future := {}
        for current in frontier:
            states+=1
            var old := state(current)
            var log_before: String = current.history
            for n in range(3):
                var room: String = current.grid[turn][n]
                for raised in [false,true]:
                    checked+=1
                    var expected := predict(old,n,raised,room)
                    var ok := not expected.is_empty()
                    var next = current.fork()
                    var eligible: bool = next.valid(n,raised)
                    var actual: bool = next.commit(n,raised)
                    var got := state(next)
                    var target: Array = expected if ok else old
                    var want_log := log_before+(str(n+1)+("*" if raised else "") if ok else "")
                    if eligible!=ok or actual!=ok or got!=target or next.history!=want_log:
                        print("DIVERGENCE seed=",seed_value," turn=",turn+1," route=",log_before," choice=",n+1," ward=",raised," room=",room)
                        print("expected=",target," legal=",ok," log=",want_log)
                        print("observed=",got," legal=",eligible," committed=",actual," log=",next.history)
                        return false
                    if not ok:
                        outcomes["rejected"]+=1
                        continue
                    outcomes[next.status]+=1
                    if next.status=="won": victory=true
                    if next.status=="run" and not future.has(got): future[got]=next
            if state(current)!=old or current.history!=log_before:
                print("MUTATED PARENT seed=",seed_value," step=",turn)
                return false
        frontier = future.values()
    if not victory: print("NO WIN seed=",seed_value)
    return victory

func _initialize():
    for k in range(1,65):
        if not audit(k):
            print("AUDIT_FAILURES=1")
            quit(1)
            return
        if k%16==0: print("Through seed ",k," states=",states," attempted actions=",checked)
    print("Outcomes ",outcomes)
    print("PASS R2-R5 compared ",checked," actions in ",states," distinct live states across seeds 1-64")
    print("AUDIT_FAILURES=0")
    quit(0)
