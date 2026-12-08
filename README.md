# CLANNAD 中文语音

这里有两套语音，对应两个完全不同的游戏目录。下载前先看清自己玩的是哪一套，不要装错地方。

| | 重制版 | Steam 原版 |
| --- | --- | --- |
| 游戏 | [CLANNAD 重制版](https://github.com/MuRongxin/CLANNAD-remake) | Steam 里购买的《CLANNAD》 |
| 认哪个文件 | `clannad-remake.exe` | `SiglusEngine_Steam.exe` |
| 资源包 | 约 2.86 GB 的外接版 | 游戏自己的 `koe` |
| 本仓库的下载 | 有，`CLANNAD-zh-voice-remake.zip` | 没有。语音库含游戏原声，不能上传 |
| 在哪里选语言 | 游戏里：设置 → 角色语音 | 游戏外面的启动器，进游戏前选好 |

重制版地址：<https://github.com/MuRongxin/CLANNAD-remake>

## 感谢重制版

谢谢慕容欣的 [CLANNAD 重制版](https://github.com/MuRongxin/CLANNAD-remake)。这版重制给了原作第二春：多年以后，这部游戏又能以现在的画面和阅读方式被重新玩一遍。中文语音是加在这个重制上的。

玩的时候请用重制版。Steam 原版是旧引擎上的另一套安装，目录不要和重制版混在一起。

## 重制版

下载 [Release](https://github.com/lolunsy/clannad-zh-voice/releases/tag/v1.0.0) 里的 `CLANNAD-zh-voice-remake.zip`（约 681 MB）。压缩包里是安装程序和 38527 条中文语音，两者要留在同一个文件夹里。

请安装作者发布的外接版：目录里有 `clannad-remake.exe`，`standard.pak` 大约 2.86 GB。这一版先读 `assets\audio` 里的语音，没有的句子再去读你自己的 Steam 原版。

资源包大约 4.36 GB 的全量版不能用这个包。

1. 解压整个文件夹，不要只拿出安装程序。
2. 运行 `CLANNAD中文语音-重制版-安装.exe`。
3. 路径选择重制版目录。安装程序若发现 `SiglusEngine_Steam.exe`，会停下来，避免装进 Steam 原版。
4. 之后仍从原来的游戏图标进入。桌面上会多一个「CLANNAD 中文语音」。

资源包和切换程序是同一次构建时，进游戏后打开「设置 → 角色语音」，在「日语」和「汉语」之间切换，不用重启。

作者若重做了资源包，安装仍会完成，中文语音仍然可用，游戏里的切换按钮暂时不会换上。这时用桌面上的「CLANNAD 中文语音」选择日语。作者只改版本号、资源包没变时，重新安装就会装上游戏内切换。

感叹和无词句共 4002 条不在压缩包里。这些句子用你自己 Steam 原版里的日语。本包不附带游戏程序，也不附带日语录音。

## Steam 原版

这一套只认 Steam 安装目录，也就是里面有 `SiglusEngine_Steam.exe` 和 `koe` 的那个文件夹。不要选重制版目录。

安装时不会删掉日语。`koe` 会改名为 `koe.ja`，中文放在旁边的 `koe.zh`，游戏读到的 `koe` 只是一个目录联接，指向其中一边。用启动器「CLANNAD 中文语音」在进游戏前选择汉语或日语，再开始。原版游戏里面没有语音设置，对话途中不能换。之后从 Steam 里直接开始，会沿用上次的选择。

Steam 的「验证游戏文件完整性」会把语音恢复成日语。验证之后再安装一次，就会重新接上中文，`koe.ja` 里的原声还在。

Release 里没有原版语音库，也没有原版安装压缩包。191 个 `.ovk` 里除了中文，还保存着未替换句子的游戏原声。这些原声不能放上公开仓库。仓库里只有安装脚本 `installer/setup-steam.iss` 和说明 `installer/说明-原版.txt`。

## 仓库里的源码

| 路径 | 内容 |
| --- | --- |
| `launcher` | 启动器。重制版可在进游戏前选语言；原版用它切换 `koe` 的联接 |
| `installer/setup-remake.iss` | 重制版安装脚本 |
| `installer/setup-steam.iss` | Steam 原版安装脚本 |
| `installer/pack_ovk.py` | 从本机的 Steam `koe` 和中文语音生成原版语音库。只读游戏目录，不往游戏里写 |

自己编译启动器需要 Rust：

```text
cd launcher
cargo build --release
```

安装包用 [Inno Setup 6](https://jrsoftware.org/isdl.php) 编译对应的脚本。重制版编译前，把中文语音放在安装程序旁边的 `语音` 文件夹里。

## 许可

`launcher` 和 `installer` 里的代码以 MIT 许可发布，见 `LICENSE`。

语音包只供配合你自行取得的游戏使用。重制版的程序和资源归 [慕容欣](https://github.com/MuRongxin/CLANNAD-remake)，原作归 Key / Visual Arts。
