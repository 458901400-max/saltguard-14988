# 岩盐哨兵　Saltguard

**版本 2.2 · Godot 4.5.1 · Roguelike 地牢 · 困难 · 一道完整游戏开发题**

一盏矿灯，三层地牢，十五次选择。护盾可以挡住房间里的攻击，也可以留给最后一道门。矿石够用时，商店会强制交易，哪怕你已经满血。每层只有两次拿封印的机会。

![种子 17 的第一层及三条可选路线](evidence/start.png)

## 按角色取用

| 使用者 | 从哪里开始 | 怎样得到结果 |
|---|---|---|
| 做题者 | **只分发 [brief.md](brief.md) 和 [starter/](starter/)** | 在给定地图生成器和空接口上实现自己的工程。不要把其余目录、历史记录或此说明交给做题者 |
| 试玩者 | [play/project.godot](play/project.godot) | 打开工程按 F5。先按 H 看规则，按 T 可逐步复盘 |
| 评测者 | [rubric.md](rubric.md) 和 [play/verify.gd](play/verify.gd) | 实测可见行为，再核对规则与可达性，遇到偏差记录第一步 |
| 数据审核者 | [SOURCES.md](SOURCES.md) 和 [development.md](development.md) | 追溯来源、适用授权、开发迭代与测试限制 |

**English quick start.** Open `play/project.godot` in standard Godot 4.5.1, press F5 and L for English. Choose a lane with 1–3 or click a room. Space arms a ward, H opens help, T reviews the run, R retries, N changes the seed. G opens a separate practice session. Press M to mute effects or V to stop motion. Up and Down preview an option, Enter confirms it. For an unseen coding task, distribute only `brief.md` and `starter/` as a clean copy. Keep the reference solution and evaluator separate.

## 盲测时单独打包题目

在已检出待评估版本的 Git 仓库根目录运行下面的命令。它只导出题面和起始项目，跳过参考答案、测试、截图、提交历史和本机产生的缓存。直接导出文件树，压缩包注释中也不会附带答案仓库的提交编号。

```text
git archive --format=zip --output=../saltguard-student.zip "HEAD^{tree}" -- brief.md starter/
```

如果使用下载的压缩包，解压后先将 `brief.md` 和 `starter/` 单独复制至空白目录，再让做题者打开工程。最小输入共六个文件，包括题面和起始项目中的 `layout.gd`、`main.gd`、`main.tscn`、`mine.gd`、`project.godot`。盲测期间不要把包含答案的仓库地址提供给做题者。

## 在干净环境复现

使用 Windows x86-64 与 [Godot 4.5.1 stable 标准版](https://godotengine.org/download/archive/4.5.1-stable/)，无需 .NET、外部素材包、账号或第三方插件。复测用版本为 `4.5.1.stable.official.f62fdbde1`，渲染路径为 GL Compatibility。默认窗口 1152 × 720，设计分辨率 1440 × 900。字体由系统提供。若系统缺少中文字形，可按 L 使用英语。

解压后应直接看见 `brief.md`、`starter/` 和 `play/`。在项目管理器中分别选择两个子目录内的 `project.godot` 导入。仓库根目录无需作为 Godot 工程打开。两个项目可以分别复制到空目录运行。起始工程仅有输入预览，完整玩法位于 `play/`。

命令行方式把同版 Godot 控制台程序设为 `godot`。在本仓库根目录执行下列命令，每次关闭前一个游戏窗口再运行下一条。

```text
godot --version
godot --path starter
godot --path play
```

如果没有配置 PATH，在 PowerShell 中将每条命令开头的 `godot` 换成 `& "实际解压目录\Godot_v4.5.1-stable_win64_console.exe"`。

## 参考成品的辅助功能

直接按数字即可挑战。第一次接触规则的玩家可先按 G 用独立的种子 17 练习。依次按空格、1、2、2，即可看到护盾抵消伤害、转入中路拿矿和商铺自动交易。演练使用独立状态，按 G 或 Esc 随时退出。正式局原有的资源、选路、护盾和复盘位置会保留。

| 操作 | 结果 |
|---|---|
| 鼠标悬停或按 ↑ / ↓ | 预览可走路线、房间后果与过关净变化。Enter 提交键盘选中的格子 |
| 数字 1–3 或鼠标点击 | 提交该路线。空格切换护盾，Esc 可收盾并取消预览 |
| G / H / L | 演练、指南、中英文切换。演练内 R 只重开练习 |
| M / V | 切换合成音效和动效。偏好在本次运行中保留，关闭后仍能读到全部结算信息 |
| T / ← / → | 进入、退出复盘或逐步查看。回看显示刚结算的楼层 |
| R / N | 正常对局中重开相同种子或从下一种子开始 |

[独立练习](evidence/practice.png) · [受击反馈](evidence/strike.png) · [护盾效果](evidence/shield.png)

## 一分钟试玩

1. 打开参考工程。第一列依次为封印、狼牙、清泉。按 1 拿印，再按 3 尝试跨道。步数保持 1，生命 9。
2. 按 R，先按空格再按 1。同样获得封印，生命仍为 10，法力变成 0。把鼠标移到可选格，可以看见本步净变化。
3. 按 R，每层按一组数字。`11221* / 111*11* / 33321*` 共 15 步。星号跟在数字后，**操作时先按空格再按对应数字**。不用输入星号、空格分隔符或斜杠。
4. 最终应剩 8 HP、3 MP、1 矿、0 印。按 T 后用左右键查看从开局至第 15 步的 16 个快照，Home / End 可到首尾，T 返回结局。按 R 重试相同种子，N 换新图。

[第二层](evidence/depth2.png) · [末关开盾预览](evidence/gate.png) · [通关画面](evidence/won.png) · [回看第 7 步](evidence/review.png)

可进一步核对三处细节。种子 17 输入 `21` 后会[提示封印已不可达](evidence/seal-warning.png)。输入 `22332` 再按 T，会在[第一层显示致命关口](evidence/gate-loss.png)。[第二层开盾过关](evidence/floor-bonus.png)会将受到的 1 点伤害和进入下层的 1 点回复分开展示。

## 自动复测

四个程序均从仓库根目录执行。首条是通用验收，后三条是参考工程的扩展检查。核验时同时检查进程退出码、末行标记和完整输出，不接受有脚本错误或引擎错误的运行。

```text
godot --headless --path play --script res://verify.gd
godot --headless --path play --script res://playtest.gd
godot --headless --path play --script res://experience.gd
godot --headless --path play --script res://audit.gd
```

| 程序 | 测量对象 | 本次通过标记与原始输出 |
|---|---|---|
| [verify.gd](play/verify.gd) | R1–R6、逐格对照 64 张图、预设边界、固定按键逐步断言、逐个种子搜索并在新开局中回放胜局 | [results.txt](results.txt) 中有 `reachable 64/64`、`fresh replay 64/64` 和 `FAILURES=0` |
| [playtest.gd](play/playtest.gd) | 向窗口注入真实事件类型，走键盘及鼠标两条操作路径，涵盖失败与复盘 | [evidence/playtest.txt](evidence/playtest.txt) 末行为 `PLAYTEST_FAILURES=0` |
| [experience.gd](play/experience.gd) | 演练隔离、音效样本、键盘预览和低动态模式。对 64 个种子分别用键盘与鼠标事件回放 | [evidence/experience.txt](evidence/experience.txt) 末行为 `EXPERIENCE_FAILURES=0` |
| [audit.gd](play/audit.gd) | 另一套结算模型，按种子、列及资源状态合并等价路径，每个未结束局面尝试六种选择 | [evidence/audit.txt](evidence/audit.txt) 末行为 `AUDIT_FAILURES=0`。本项耗时长于前三项 |

可达性搜索证明每个受测种子**存在**一条赢法。状态审计只考察种子 1–64、三条路与开关盾，不对所有整数种子、所有历史串或所有平台作保证。自动界面测试不代替人工审美评价。具体计分和盲测流程见 [rubric.md](rubric.md)。

## 复用七组按键样本

[agent-cases.jsonl](evidence/agent-cases.jsonl) 将 [试玩手册](rubric.md) A–G 的 48 次按键按顺序分成七行。每行是一组 JSON，列出操作前的状态、每次按键后应有的状态和实际读数。第一组从种子 17 的新局开始，后续组承接上一组。文件包含解答，只供评测者使用。

在默认的快速验收命令后加 `-- --cases` 即可重建数据。保留完整日志检查退出码和错误，再从以 `CASE ` 开头的行去掉前五个字符。以下命令展示如何在 PowerShell 里直接读取。

```powershell
$log = & godot --headless --path play --script res://verify.gd -- --cases 2>&1
$exitCode = $LASTEXITCODE
$lines = @($log | ForEach-Object { $_.ToString() })
if ($exitCode -ne 0 -or $lines[-1] -ne 'FAILURES=0' -or ($lines -match 'ERROR:|WARNING:|^FAIL ')) {
    $lines
    throw 'Inspect the full run before using any result.'
}
$cases = @($lines | Where-Object { $_.StartsWith('CASE ') } | ForEach-Object { $_.Substring(5) | ConvertFrom-Json })
if ($cases.Count -ne 7 -or ($cases.case -join '') -ne 'ABCDEFG' -or ($cases.events).Count -ne 48) {
    throw 'Incomplete case stream.'
}
$cases | Select-Object -Property case, rule, ok
```

自动记录通过根节点的输入接口发送按键。它只比较题面规定的数据和地图，不能代替对画面、操作反馈、来源及授权的检查。

## 文件完整性

[SHA256SUMS.txt](SHA256SUMS.txt) 按相对路径列出除清单自身以外的所有交付文件。建议在首次用编辑器打开工程之前核验原始解压内容。支持 sha256sum 的终端可运行 `sha256sum -c SHA256SUMS.txt`。Windows PowerShell 也可以在根目录执行以下命令，任一缺失或不符会终止。

```powershell
$items = Get-Content -LiteralPath '.\SHA256SUMS.txt' -Encoding UTF8
foreach ($row in $items) {
    $hash, $name = $row -split '  ', 2
    $observed = (Get-FileHash -Algorithm SHA256 -LiteralPath $name -ErrorAction Stop).Hash
    if ($observed -ne $hash) { throw "Mismatch $name" }
}
Write-Output "OK $($items.Count) files"
```

本包只含项目源文件、图形及音效生成代码、说明和验证材料。Godot 引擎不随包分发。[Godot 官方 MIT 许可](https://godotengine.org/license/)与本题原创内容的授权范围分别列于 [SOURCES.md](SOURCES.md)。
