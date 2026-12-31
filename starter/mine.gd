extends RefCounted
## Starter interface. Replace the TODO bodies with your own implementation.
const Layout = preload("res://layout.gd")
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

func _init(seed_value: int = 17):
    run_seed = seed_value
    grid = Layout.build(seed_value)

func valid(_n: int,_ward: bool) -> bool:
    # TODO R2-R4. A query must not mutate the state.
    return false

func commit(_n: int,_ward: bool) -> bool:
    # TODO R2-R5. Return false without side effects for an illegal move.
    return false

func fork():
    # TODO R5. Preserve the run and isolate future actions.
    return null
