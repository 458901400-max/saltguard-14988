extends Node2D
## Input and seed preview only. Complete the logic in mine.gd and replace this view.
const Mine = preload("res://mine.gd")
var s = Mine.new(17)
var selected := -1
var font := SystemFont.new()
var english := false
const PAPER = Color("#edf6ff")
const LIGHT = Color("#afc4dc")
const ACCENT = Color("#ffdb89")

func _ready():
    font.font_names = PackedStringArray(["Microsoft YaHei UI","Microsoft YaHei","PingFang SC","Noto Sans CJK SC","Arial","DejaVu Sans"])
    english = not font.has_char(0x76d0)

func words(zh: String,en: String) -> String:
    return en if english else zh

func _input(event):
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode in [KEY_R,KEY_N]:
            s = Mine.new(s.run_seed + (1 if event.keycode==KEY_N else 0))
            selected = -1
        if event.keycode >= KEY_1 and event.keycode <= KEY_3:
            selected = event.keycode-KEY_1
        if event.keycode == KEY_L: english = not english
        queue_redraw()

func label(t: String,x: int,y: int,size: int,ink: Color=PAPER):
    draw_string(font,Vector2(x,y),t,HORIZONTAL_ALIGNMENT_LEFT,-1,size,ink)

func _draw():
    draw_rect(Rect2(0,0,1440,900),Color("#0a1524"))
    draw_rect(Rect2(111,120,7,127),ACCENT)
    label("S A L T G U A R D     /     S T A R T E R",154,145,20,ACCENT)
    label(words("岩盐哨兵    起始工程","Saltguard     Starter project"),150,221,51)
    label(words("种子   %d     ·     第一列预览","Seed   %d     ·     First column")%s.run_seed,114,322,24,LIGHT)
    for j in range(3):
        var rect := Rect2(114,368+j*105,520,84)
        var color := ACCENT if j==selected else LIGHT
        draw_rect(rect,Color("#202b35") if j==selected else Color("#122439"))
        draw_rect(rect,color if j==selected else Color("#355475"),false,2)
        label(str(j+1),151,rect.position.y+52,26,color)
        label(s.grid[0][j].to_upper(),245,rect.position.y+52,24,color)
    label(words("接下来要实现的内容","Build the missing pieces"),729,401,28,ACCENT)
    var tasks := [words("相邻路线与资源结算","Lane rules and resource effects"),
        words("封印、过关与终局锁定","Seals, gates and terminal states"),
        words("可玩界面、输入与复盘","Playable screen, controls and replay")]
    for n in range(3):
        label("%02d    "%(n+1)+tasks[n],729,473+56*n,23)
    label(words("本页只预览输入。完整需求见 brief.md。","Input preview only. Read brief.md for the task."),729,646,21,LIGHT)
    draw_line(Vector2(114,731),Vector2(1324,731),Color("#33465b"),2)
    label(words("1 / 2 / 3   试选矿道         R   重置         N   下一个种子         L   English","1 / 2 / 3   Highlight lane       R   Reset       N   Next seed       L   Language"),114,794,22,LIGHT)
