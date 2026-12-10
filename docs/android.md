# Android 重制版中文语音安装教程

语音助手 v0.1.0 独立安装。手机需要 **Android 8 及以上**，并已装好能正常进入游戏的 **CLANNAD 重制版 v2.1.1**。重制版使用玩家从电脑复制到手机的原版游戏资源，助手使用同一个目录。 [重制版发布与安装说明](https://github.com/MuRongxin/CLANNAD-remake/releases/tag/v2.1.1)

## 下载

- [安卓语音助手 v0.1.0 APK](https://github.com/lolunsy/clannad-zh-voice/releases/download/android-assistant-v0.1.0/CLANNAD-Voice-Assistant-Android-v0.1.0.apk)
- [开场三句样例 ZIP，约 69 KB](https://github.com/lolunsy/clannad-zh-voice/releases/download/android-assistant-v0.1.0/CLANNAD-Android-Opening-Sample.zip)
- [完整中文语音包 ZIP，653 MiB](https://github.com/lolunsy/clannad-zh-voice/releases/download/v1.0.2/CLANNAD-zh-voice-pack.zip)

手机直接下载即可。APK 用于安装助手，语音 ZIP 保持原样，在助手内打开。推荐先用开场样例确认切换与恢复，再换整包。使用整包时建议预留约 3 GB 空间，用于暂存和备份。

## 切成汉语

1. 先确认游戏现在播放的是日语，保存游戏进度，再完全退出重制版。
2. 打开「CLANNAD 语音助手」，选择重制版正在使用的原版资源目录。这一级应能直接看到 `Koe` 和 `BGM`，名称可能是小写。
3. 点「选择已下载的语音包」，选中下载的 ZIP。勾选「我已完全退出重制版」，点「换成汉语」。第一次使用会把现有日语语音库备份到助手内，请等待完成。
4. 助手显示成功后重新打开重制版。开场样例会让坡道上的「你喜欢这所学校吗？」「我非常非常喜欢。」「但是，所有的这一切…都在不断改变着。」播放中文。附近其他台词仍用日语原声。

![安卓助手完成开场样例切换，显示配对三条中文并写入一个语音库](screenshots/android-voice-assistant.png)

## 恢复日语

保存进度、完全退出重制版，在助手里选同一个原版资源目录，勾选退出后点「恢复日语」。恢复使用助手里的备份，下载的 ZIP 删除后也能恢复。等助手确认，再重开游戏。

语音备份保存在助手的应用数据里。卸载或清除助手数据前，请先恢复日语。切换如果中途停止，保持重制版关闭，重开助手并点「恢复日语」。

## 显示成功但仍播放日语

确认助手选择的是游戏正在使用的原版目录。v0.1.0 适用于**游戏直接读取原版资源目录**的模式。若首次设定时开启了「游戏资源加速」，重制版可能仍在读取它的内部副本。请保留游戏数据和存档，避免用系统「清除存储」来切换。

## 验证范围

Android 11 模拟器完整导入了 38,525 条中文，并核对恢复后的 191 个 OVK 文件与原版 SHA-256 一致。Android 15 模拟器在同一台设备上验证了助手换汉语、重制版播放中文、助手恢复日语、重开游戏读取同一个存档并播放日语。实体手机和资源加速模式仍待实测。
