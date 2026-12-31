extends RefCounted
## Pure run state. The UI can preview a choice by cloning this state.
const Layout = preload("res://layout.gd")
const DAMAGE = ["claw", "fang", "gate", "seal"]
var run_seed: int
var grid: Array
var hp := 10
var power := 2
var marks := 0
var gems := 0
var lane := 1
var col := 0
var status := "run"
var history := ""

func _init(seed_value: int = 17, existing: Array = []):
    run_seed = seed_value
    grid = existing if not existing.is_empty() else Layout.build(seed_value)

func fork():
    var copy = get_script().new(run_seed, grid)
    for k in ["hp","power","marks","gems","lane","col","status","history"]:
        copy.set(k, get(k))
    return copy

func reject(n: int, ward: bool) -> String:
    if status != "run": return "finished"
    if n < 0 or n > 2 or abs(n - lane) > 1: return "lane"
    var tile: String = grid[col][n]
    if tile == "gate" and marks < 1: return "gate"
    if ward and power < 2: return "mana"
    if ward and tile not in DAMAGE: return "safe"
    return ""

func valid(n: int, ward: bool) -> bool:
    return reject(n, ward).is_empty()

func commit(n: int, ward: bool) -> bool:
    if not valid(n, ward): return false
    var tile: String = grid[col][n]
    history += str(n + 1) + ("*" if ward else "")
    var damage := 0
    match tile:
        "claw":
            damage = 3
            gems += 2
        "fang":
            damage = 2
            gems += 1
        "spring": hp = mini(10, hp + 3)
        "ore": gems += 3
        "shop":
            if gems >= 2:
                gems -= 2
                hp = mini(10, hp + 5)
            else: power = mini(5, power + 1)
        "cell": power = mini(5, power + 3)
        "seal":
            marks += 1
            damage = 1
        "gate":
            marks = 0
            damage = 3 + int(col / 5.0)
    if ward:
        power -= 2
        damage = maxi(0, damage - 3)
    hp = maxi(0, hp - damage)
    lane = n
    col += 1
    if hp == 0: status = "lost"
    elif col == 15: status = "won"
    elif col % 5 == 0:
        lane = 1
        hp = mini(10, hp + 1)
    elif col % 5 == 4 and marks == 0:
        status = "sealed"
    return true
