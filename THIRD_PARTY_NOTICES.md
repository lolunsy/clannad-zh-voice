# 第三方组件许可

项目原创的启动器、安装脚本和语音打包工具遵循仓库的 [MIT 许可](LICENSE)。安装后可在游戏目录的 `zh-voice/licenses` 查看随包文本。

| 组件 | 许可与出处 |
| --- | --- |
| Inno Setup 6 | 安装程序由 Inno Setup 构建，随包提供该版本的许可文本。 [Inno Setup](https://jrsoftware.org/isinfo.php) |
| Rust 启动器依赖 | `windows-sys`、`windows-link`、`serde_json`、`serde_core`、`itoa`、`memchr`、`zmij` 的对应 MIT 文本位于 `installer/licenses`。依赖版本见 `launcher/Cargo.lock`。 |
| Python 3.12 | Steam 原版安装器随附 Python 嵌入式运行时，许可证保存在 `zh-voice/python/LICENSE.txt`。 [Python 许可](https://docs.python.org/3.12/license.html) |
| FFmpeg | Steam 原版安装器调用玩家本机提供的 FFmpeg。所用构建和依赖依各自许可使用。 [FFmpeg 下载与来源](https://ffmpeg.org/download.html) |
| IndexTTS 2.5 | 中文语音的合成工具，模型使用许可随语音包提供。项目公开发放的是语音文件与安装工具。 [IndexTTS 2.5](https://huggingface.co/IndexTeam/IndexTTS-2.5) |
| VoxCPM2 | 用于合成部分中文配音。语音包不包含模型权重和推理程序。 [VoxCPM](https://github.com/OpenBMB/VoxCPM) |

原作、重制版与语音包的内容说明见 [版权与使用声明](DISCLAIMER.md)。
