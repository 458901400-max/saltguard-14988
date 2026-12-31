extends RefCounted
## Input data only. No combat, route selection, solver or answer is included.
const POOL = ["claw", "spring", "cell", "fang", "ore", "shop"]

static func build(seed_value: int = 17) -> Array:
    var rng := RandomNumberGenerator.new()
    rng.seed = seed_value
    var grid := []
    for i in range(15):
        var row := []
        for j in range(3):
            row.append(POOL[rng.randi_range(0,5)])
        if i % 5 in [0, 2]:
            row[rng.randi_range(0, 2)] = "seal"
        if i % 5 == 4:
            row = ["gate", "gate", "gate"]
        grid.append(row)
    return grid
