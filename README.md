# CLANNAD 中文语音

v7.8 为《CLANNAD》提供 38,460 条中文配音，支持 Windows 重制版、Steam 原版和 Android 重制版。没有中文配音的台词继续使用玩家自己的日语原声。

[试听角色配音，查看下载与安装教程](https://lolunsy.github.io/clannad-zh-voice/)

[v7.8-r1 适配说明](https://github.com/lolunsy/clannad-zh-voice/releases/tag/v7.8-r1) · 已验证重制版 v2.2.2 稳定版。38,460 条语音未变。新目录可用原有 v7.8 语音包搭配下方新版安装器。

## 先选你玩的是哪一版

| 游戏 | 安装工具 | 语音切换 |
| --- | --- | --- |
| Windows 重制版 | [重制版安装器](https://github.com/lolunsy/clannad-zh-voice/releases/download/v7.8-r1/CLANNAD-zh-voice-remake-setup.exe) | 装好即可进游戏听中文，匹配的补丁支持游戏内切换 |
| Steam 原版 | [Steam 原版安装器](https://github.com/lolunsy/clannad-zh-voice/releases/download/v7.8/CLANNAD-zh-voice-steam-setup.exe) | 启动前切换 |
| Android 重制版 | [安卓语音助手 v0.1.0 APK](https://github.com/lolunsy/clannad-zh-voice/releases/download/android-assistant-v0.1.0/CLANNAD-Voice-Assistant-Android-v0.1.0.apk) · [手机教程](docs/android.md) | 在助手中切换后重开游戏 |

三个入口共用 [完整中文语音包 CLANNAD-zh-voice-pack.zip](https://github.com/lolunsy/clannad-zh-voice/releases/download/v7.8/CLANNAD-zh-voice-pack.zip)（681 MiB）。安卓测试可先下载 [开场三句样例](https://github.com/lolunsy/clannad-zh-voice/releases/download/android-assistant-v0.1.0/CLANNAD-Android-Opening-Sample.zip)（约 69 KB），在助手里直接选择 ZIP。

**重制版一键安装**可以用 [CLANNAD-zh-voice-remake.zip](https://github.com/lolunsy/clannad-zh-voice/releases/download/v7.8-r1/CLANNAD-zh-voice-remake.zip)（684 MiB）。解压后运行自带的安装器。

Windows 安装程序要放进语音包解压出来的 `CLANNAD中文语音` 文件夹里再运行。它会检查旁边的「语音」文件夹，缺了会提示。
以后只更新安装程序时，重新下对应的小文件即可，语音文件夹不用动。

重制版本体：<https://github.com/MuRongxin/CLANNAD-remake>

## Windows 重制版语音

给重制版用。路径不要选成 Steam 目录；安装程序看到 `SiglusEngine_Steam.exe` 会停下。

1. 解压语音包，得到 `CLANNAD中文语音` 文件夹。
2. 把 `CLANNAD-zh-voice-remake-setup.exe` 放进这个文件夹。
3. 运行它，路径选择重制版目录。
4. 从原来的游戏图标进入。桌面会多一个「CLANNAD 中文语音」。

升级时请先关闭游戏，将 v7.8 解压到新文件夹，再运行 1.0.4 重制版安装器。请保留包内的 `v7.6-撤回旧语音.txt`。安装器会核对待撤回文件，把与 v7.5-r1 公开版匹配的旧语音备份到游戏目录的 `zh-voice/backup-v7.5-r1`。若更早的版本或自定义语音仍在生效，请按该清单核对。v7.7 已重新录制 `voice-342603780.ogg`，请保留新文件。若仍有早期版本的 `voice-450203360.ogg`，请将它备份到游戏外。

本包覆盖《CLANNAD》本篇。[重制版 v2.2.2](https://github.com/MuRongxin/CLANNAD-remake/releases/tag/v2.2.2) 新增的《智代 After》使用独立语音，本包未提供该篇章配音。换版本前先确认新游戏可以单独启动，再将 v7.8 装进新目录。请勿把旧版本的程序和资源包混用。

使用作者原程序时，安装后默认读取中文。想听日语，可从桌面的「CLANNAD 中文语音」启动。公开合集不含修改版游戏程序。要在游戏中切换语言，需使用与该版本匹配的切换程序。

**重制版游戏内选择汉语**（已安装匹配的热切换补丁）

![重制版环境设置的角色语音标签，当前已选择汉语](docs/screenshots/remake-voice-language.png)

在 Windows 上，使用 [v2.2.2 对应的源码](https://github.com/MuRongxin/CLANNAD-remake/tree/e481fdbed9f9925819d0a17ba9faf23af476ee95) 和作者原版 standard.pak 构建的切换版已验证开场、中文播放、日语切换和缺音回退。请按 [v2.2.2 切换补丁与构建说明](patches/windows-v2.2.2/构建与使用.md) 自行构建，放在原程序旁单独启动。v2.1.1 的补丁仅适用于对应旧版。作者重新发布的稳定版原程序已在测试机通过启动与播放检查。原先下载的同名旧包如有启动异常，请重新下载稳定版并单独解压。

v7.8 相比 v7.7 公开版更新了 104 条中文语音。重点调整礼堂、花田等剧情的喊声、哭腔和换气，也重做了春原挨踢后的惨叫。语音总数不变。 [v7.8 版本说明](https://github.com/lolunsy/clannad-zh-voice/releases/tag/v7.8)

## Steam 原版语音

给 Steam 里的《CLANNAD》用。和重制版共用同一份语音包。路径不要选成重制版目录。

1. 首次安装前准备支持 `libvorbis` 的 FFmpeg。把 `ffmpeg.exe` 放到安装器同目录，或将其 `bin` 目录加入 `PATH`。也可以通过环境变量 `FFMPEG` 指定完整文件路径。 [FFmpeg 下载页](https://ffmpeg.org/download.html)
2. 解压语音包，得到 `CLANNAD中文语音` 文件夹，并把 `CLANNAD-zh-voice-steam-setup.exe` 放进去。
3. 运行安装器，路径选择 Steam 的游戏目录。

安装程序读取你电脑上的 `koe`，把中文语音生成成原版能读的语音库。日语原声留在你自己的游戏里，不会删掉，也不会放进这个下载。生成需要一段时间。

装好以后，`koe` 改名为 `koe.ja`，中文在 `koe.zh`，游戏看到的 `koe` 指向其中一边。原版游戏里没有语音设置，也不能在对话中途切换。打开「CLANNAD 中文语音」，选好汉语或日语，再开始。以后用 Steam 的开始按钮，会沿用上次的选择。

**Steam 原版启动前选择汉语**

![Steam 原版中文语音启动器，当前已选择汉语](docs/screenshots/steam-voice-language.png)

Steam「验证游戏文件完整性」会把语音恢复成日语。再运行一次原版安装程序即可接回中文。

## Android 重制版语音

语音助手独立安装，支持 Android 8 及以上。它从手机上已下载的 ZIP 导入中文语音，并在首次切换时备份日语。请选重制版正在直接读取的原版资源目录，切换前完全退出重制版，完成后重新打开。Android 15 模拟器已验证 v2.1.1 升级到 v2.2.2、使用 v7.8 读旧档听中文、恢复日语。旧目录缺少 `dat` 和 `g00` 时，请从玩家自备原版补齐，保留原有的 `koe`。手机真机和开启「游戏资源加速」的路径仍待实测。 [手机安装与恢复教程](docs/android.md) · [安卓助手发布页](https://github.com/lolunsy/clannad-zh-voice/releases/tag/android-assistant-v0.1.0)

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

项目制作与维护为 **lolunsy**。`launcher` 和 `installer` 中的原创代码按 MIT 许可发布。第三方组件依各自许可。 [MIT 许可](LICENSE) · [第三方组件许可](THIRD_PARTY_NOTICES.md)

重制版程序和资源归慕容欣，原作归 Key / Visual Arts。

**中文语音是由 lolunsy 制作的 AI 合成配音。** 使用 IndexTTS 2.5、VoxCPM2 等工具，音色参考游戏日语原声。语音包及试听内容供个人非商业游玩与试听。 [版权与使用声明](DISCLAIMER.md)
本项目非官方，与 Key / Visual Arts、慕容欣均无关联。仓库不包含游戏本体，需自备正版。
试听页使用的立绘和背景来自重制版资源，相关权利由各权利人保有。

完整说明见 [DISCLAIMER.md](DISCLAIMER.md)。
