# CLANNAD 中文语音

这个项目有两条线，各装各的游戏，互不代替。

| | 重制版语音 | Steam 原版语音 |
| --- | --- | --- |
| 装到哪里 | 重制版目录，里面有 `clannad-remake.exe` | Steam 目录，里面有 `SiglusEngine_Steam.exe` |
| 下载 | [CLANNAD-zh-voice-remake.zip](https://github.com/lolunsy/clannad-zh-voice/releases/tag/v1.0.0) | [CLANNAD-zh-voice-steam-setup.exe](https://github.com/lolunsy/clannad-zh-voice/releases/tag/v1.0.0) |
| 怎么选语言 | 游戏里：设置 → 角色语音 | 进游戏前，用「CLANNAD 中文语音」选择 |

重制版本体：<https://github.com/MuRongxin/CLANNAD-remake>

## 重制版语音

给重制版用。路径不要选成 Steam 目录；安装程序看到 `SiglusEngine_Steam.exe` 会停下。

下载上面的 `CLANNAD-zh-voice-remake.zip`（约 681 MB）。压缩包里是安装程序和中文语音，解压后两者留在同一个文件夹。

游戏要用作者的外接版：`standard.pak` 大约 2.86 GB。大约 4.36 GB 的全量版不能用这个包。

1. 解压整个文件夹。
2. 运行 `CLANNAD中文语音-重制版-安装.exe`。
3. 路径选择重制版目录。
4. 从原来的游戏图标进入。桌面会多一个「CLANNAD 中文语音」。

资源包和切换程序一致时，打开「设置 → 角色语音」，汉语和日语可以随时换，不用重启。资源包若被作者重做，中文语音仍在，游戏里的切换按钮要等换上对应程序；在此之前用桌面的「CLANNAD 中文语音」选日语。

这个压缩包是 38527 条中文语音。另外 4002 条按制作时的决定留成日语，没有放进这个公开压缩包。

## Steam 原版语音

给 Steam 里的《CLANNAD》用。路径不要选成重制版目录。

安装不删除日语。`koe` 改名为 `koe.ja`，中文放在 `koe.zh`，游戏看到的 `koe` 是指向其中一边的目录联接。原版游戏里没有语音设置，也不能在对话中途切换。打开「CLANNAD 中文语音」，选好汉语或日语，再开始游戏。以后用 Steam 的开始按钮，会沿用上次的选择。

Steam「验证游戏文件完整性」会把语音恢复成日语。再安装一次即可接回中文，`koe.ja` 里的原声还在。

Release 里的 `CLANNAD-zh-voice-steam-setup.exe` 就是这个安装器，约 2.7 MB。它只负责安装和切换，里面没有语音。

旁边的 `语音` 文件夹是 191 个 `.ovk`。没做成中文的句子仍是游戏原声，所以这个文件夹没有放进 Release。安装器单独运行时，会因为找不到旁边的 `语音` 文件夹而停下来。脚本在 `installer/setup-steam.iss`。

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

## 许可

`launcher` 和 `installer` 的代码以 MIT 许可发布，见 `LICENSE`。

重制版程序和资源归慕容欣，原作归 Key / Visual Arts。
