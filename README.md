# CLANNAD 中文语音

给 [CLANNAD 重制版](https://github.com/MuRongxin/CLANNAD-remake) 用的中文语音。下载 Release 里的压缩包，解压后运行安装程序，选择重制版所在的文件夹即可。

重制版地址：<https://github.com/MuRongxin/CLANNAD-remake>

## 下载

打开 [Releases](https://github.com/lolunsy/clannad-zh-voice/releases)，下载 `CLANNAD中文语音-重制版.zip`（约 681 MB）。

压缩包里有安装程序和中文语音。两者要留在同一个文件夹里。

## 需要哪一版游戏

用作者的外接版：目录里有 `clannad-remake.exe`，`standard.pak` 大约 2.86 GB。这一版会先读 `assets\audio` 里的语音文件，没有的句子再去读你自己的 Steam 原版。

资源包大约 4.36 GB 的全量版不能用这个包。安装程序认错目录时会拒绝，或者只复制语音、不替换游戏程序。

日语原声使用你电脑上已购买的 Steam《CLANNAD》，本包不附带游戏，也不附带日语录音。

## 安装

1. 解压整个文件夹，不要只拿出安装程序。
2. 运行 `CLANNAD中文语音-重制版-安装.exe`。
3. 路径选择重制版目录（里面有 `clannad-remake.exe`）。不要选 Steam 原版目录。
4. 从原来的游戏图标进入。桌面上会多一个「CLANNAD 中文语音」。

## 切换语言

资源包和切换程序是同一次构建时，进入游戏后打开「设置 → 角色语音」，在「日语」和「汉语」之间切换，不用重启。

作者若重做了资源包，安装仍会完成，中文语音仍然可用，但游戏里的切换按钮暂时不会换上。这时用桌面上的「CLANNAD 中文语音」选择日语。作者只改版本号、资源包没变时，重新安装即可装上游戏内切换。

感叹和无词句共 4002 条不在这个压缩包里。这些句子用你自己 Steam 原版里的日语。

## 这个仓库里有什么

| 路径 | 内容 |
| --- | --- |
| `launcher` | 启动器源码。进游戏前选择汉语或日语 |
| `installer` | 安装脚本。语音文件放在安装程序旁边，不写进安装程序里 |
| Release 压缩包 | 可直接安装的中文语音，38527 条 |

原版（Siglus）的整库语音没有放上来。那些档案里还留着游戏原声，不能公开分发。

## 自己编译启动器

需要 Rust。

```text
cd launcher
cargo build --release
```

安装包用 [Inno Setup 6](https://jrsoftware.org/isdl.php) 编译 `installer\setup-remake.iss`。编译前把中文语音放在安装程序输出目录的 `语音` 文件夹里。

## 许可

`launcher` 和 `installer` 里的代码以 MIT 许可发布，见 `LICENSE`。

语音包只供配合你自行取得的游戏使用。重制版的程序和资源归其作者，原作归 Key / Visual Arts。
