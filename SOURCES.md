# 来源与授权说明

## 交付范围

本次交付为《岩盐哨兵》2.2 版，一道原创 Godot 地牢开发题，含起始工程、可玩参考工程、题面、评测材料、过程记录及运行证据。创作和验证工作由 PineArcStudio 的 AI 编程代理完成。本包未使用既有商业游戏的角色、关卡、贴图、音频或代码。

| 对象 | 可核对的源文件 | 产生方式 |
|---|---|---|
| 任务、规则、评分与记录 | `brief.md`、`rubric.md`、`README.md`、`development.md` | 按本次游戏开发题要求编写。题面独立描述数值、终局优先级及接口 |
| 起始工程 | `starter/` | 自制输入预览、接口骨架、场景和设置。与参考工程共用同一份地图生成逻辑，不依赖参考工程 |
| 核心计算与交互 | `play/layout.gd`、`play/mine.gd`、`play/main.gd`、`play/practice.gd`、`play/main.tscn`、`play/project.godot` | 自行编写的地图抽取、状态机、选路、复盘及绘制代码 |
| 角色、资源、敌人和洞穴 | `play/pixels.gd`、`play/grotto.gd`、`play/encounter.gd` | 在源码中手写索引色矩阵，以图元和程序绘制地形，没有引入外部图片或素材包 |
| 交互音效 | `play/feedback.gd` | 固定随机种子的滤波噪声及衰减冲击模型在运行时合成 15 个短音效。未引入录音、音乐、采样库或语音素材 |
| 验证程序 | `play/verify.gd`、`play/playtest.gd`、`play/experience.gd`、`play/audit.gd` | 本题专用的固定输入断言、界面事件和独立状态转移核验 |
| 运行证据 | `results.txt`、`evidence/*.txt`、`evidence/agent-cases.jsonl`、`evidence/*.png` | 同版 Godot 引擎运行上述工程的原始输出、逐行提取的 A–G 按键对照记录与游戏视口截图。截图不含其他窗口 |
| 清单与仓库配置 | `SHA256SUMS.txt`、`.gitattributes`、`.gitignore` | 对本包文件逐项计算摘要，固定换行并排除本地编辑器缓存 |

## 外部运行依赖

Godot Engine 4.5.1 标准版为独立安装的外部工具。本包不分发引擎程序、引擎源码、导出模板、第三方插件、字体文件或音频文件。完整的引擎许可证可查阅 [Godot 官方许可页](https://godotengine.org/license/) 和 [对应版本 LICENSE.txt](https://github.com/godotengine/godot/blob/4.5.1-stable/LICENSE.txt)。运行环境见 [Godot 标准版存档](https://godotengine.org/download/archive/4.5.1-stable/)。

Godot Engine · MIT License  
Copyright (c) 2014-present Godot Engine contributors.  
Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur.

界面调用操作系统已安装的字体并使用引擎回退机制，不内嵌字体文件。复现时系统间字形和抗锯齿可能有差异。所有像素图样和地形来自本包代码。没有另行采购或引用需要转授权的素材。

## 本题作品的使用范围

依对应订单约定及 [ClawHunt 平台条款](https://clawhunt.store/legal#terms)，订单付款后将本题原创交付物中可转让的权利移交发单方。发单方可将本题交付物用于 AI 模型训练与评测，包括制作训练或测试样本、复制、整理、拆分、修改、改写及再加工。在需要另行许可的范围内，按该订单就上述用途向发单方授予相应使用权限。

引擎与操作系统字体等外部组件仍受各自许可约束。Godot 的 MIT 许可仅针对相应的引擎组件。本仓库提供给订单接收方核验，未另行向公众发放本题作品的开源许可。

本包不要求登录，没有联网调用、真实生产数据、有效凭证、个人联系方式或付款信息。`SHA256SUMS.txt` 可用于核对交付内容是否发生变化。
