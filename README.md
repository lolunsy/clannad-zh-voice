# CLANNAD 中文语音

这个项目有两条线，各装各的游戏，互不代替。

试听每个角色的一句中文：[试听页](https://lolunsy.github.io/clannad-zh-voice/)。
43 秒介绍视频：[pv.mp4](https://lolunsy.github.io/clannad-zh-voice/pv.mp4)。

## 先选你玩的是哪一版

| | 重制版 | Steam 原版 |
| --- | --- | --- |
| 游戏目录里有什么 | `clannad-remake.exe` | `SiglusEngine_Steam.exe` |
| 语音包（两条线都要下） | [CLANNAD-zh-voice-pack.zip](https://github.com/lolunsy/clannad-zh-voice/releases/download/v1.0.0/CLANNAD-zh-voice-pack.zip) 653 MiB | 同一份 |
| 再下对应的安装程序 | [remake-setup.exe](https://github.com/lolunsy/clannad-zh-voice/releases/download/v1.0.0/CLANNAD-zh-voice-remake-setup.exe) 2.7 MB | [steam-setup.exe](https://github.com/lolunsy/clannad-zh-voice/releases/download/v1.0.0/CLANNAD-zh-voice-steam-setup.exe) 237 MB |
| 怎么选语言 | 游戏里：设置 → 角色语音 | 进游戏前，用「CLANNAD 中文语音」选择 |

**只想装重制版、想一次下完**：直接下 [CLANNAD-zh-voice-remake.zip](https://github.com/lolunsy/clannad-zh-voice/releases/download/v1.0.0/CLANNAD-zh-voice-remake.zip)（656 MiB），语音和安装程序已经放在同一个文件夹里，解压就能装。

安装程序要放进语音包解压出来的 `CLANNAD中文语音` 文件夹里再运行。它会检查旁边的「语音」文件夹，缺了会提示，不会装错。
以后只更新安装程序时，重新下对应的小文件即可，语音文件夹不用动。

重制版本体：<https://github.com/MuRongxin/CLANNAD-remake>

## 重制版语音

给重制版用。路径不要选成 Steam 目录；安装程序看到 `SiglusEngine_Steam.exe` 会停下。

1. 解压语音包，得到 `CLANNAD中文语音` 文件夹。
2. 把 `CLANNAD-zh-voice-remake-setup.exe` 放进这个文件夹。
3. 运行它，路径选择重制版目录。
4. 从原来的游戏图标进入。桌面会多一个「CLANNAD 中文语音」。

旧版 MOD 升级时，请解压到新文件夹再运行当前安装程序。若旧 MOD 在游戏目录的 `assets/audio` 中留下 `voice-450203360.ogg`，请把它移到该目录之外，让这一句恢复为游戏自带的日语。

游戏要用作者的外接版：`standard.pak` 大约 2.86 GB。大约 4.36 GB 的全量版不能用这个包。

资源包和切换程序一致时，打开「设置 → 角色语音」，汉语和日语可以随时换，不用重启。资源包若被作者重做，中文语音仍在，游戏里的切换按钮要等换上对应程序；在此之前用桌面的「CLANNAD 中文语音」选日语。

v7.5 语音包包含 38,526 条中文语音，另有 4,003 条沿用游戏自带的日语。

## Steam 原版语音

给 Steam 里的《CLANNAD》用。和重制版共用同一份语音包。路径不要选成重制版目录。

1. 解压语音包，得到 `CLANNAD中文语音` 文件夹。
2. 把 `CLANNAD-zh-voice-steam-setup.exe` 放进这个文件夹。
3. 运行它，路径选择 Steam 的游戏目录。

安装程序读取你电脑上的 `koe`，把中文语音生成成原版能读的语音库。日语原声留在你自己的游戏里，不会删掉，也不会放进这个下载。生成需要一段时间。

装好以后，`koe` 改名为 `koe.ja`，中文在 `koe.zh`，游戏看到的 `koe` 指向其中一边。原版游戏里没有语音设置，也不能在对话中途切换。打开「CLANNAD 中文语音」，选好汉语或日语，再开始。以后用 Steam 的开始按钮，会沿用上次的选择。

Steam「验证游戏文件完整性」会把语音恢复成日语。再运行一次原版安装程序即可接回中文。

## 感谢重制版

谢谢慕容欣的重制版。这版重制给了《CLANNAD》第二春，让这部游戏多年以后还能被重新玩一遍。重制版地址：<https://github.com/MuRongxin/CLANNAD-remake>

## 源码

| 路径 | 内容 |
| --- | --- |
| `launcher` | 两条线共用的启动器 |
| `installer/setup-remake.iss` | 重制版安装脚本 |
| `installer/setup-steam.iss` | Steam 原版安装脚本 |
| `installer/pack_ovk.py` | 用本机 Steam 的 `koe` 和中文语音生成原版语音库，只读游戏目录 |

编译启动器需要 Rust，在 `launcher` 里执行 `cargo build --release`。安装包用 [Inno Setup 6](https://jrsoftware.org/isdl.php) 编译对应脚本。

## 许可与版权

`launcher` 和 `installer` 的代码以 MIT 许可发布，见 `LICENSE`。

重制版程序和资源归慕容欣，原作归 Key / Visual Arts。

**语音是 AI 合成的**（IndexTTS2，音色参考取自游戏自带的日语原声），不是原版声优录制的中文配音。
本项目非官方，与 Key / Visual Arts、慕容欣均无关联。仓库不包含游戏本体，需自备正版。
试听页与介绍视频用到的立绘、背景、BGM 取自游戏自带资源，版权归各自权利人。

完整说明见 [DISCLAIMER.md](DISCLAIMER.md)。
