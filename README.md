# 心跳频率1-1 · Sweet Trek

横屏单人音乐跑酷。六首歌，每首 11 关，打完对应 Boss 后还可进入「歌曲深处」。每首歌沿用同一套移动、下蹲和跳跃操作。

**[打开网页版](https://3047969285.github.io/macaron_girlfriend_run/)** · [首页截图](docs/screens/scene7.jpg) · [选关截图](docs/screens/scene6.jpg)

## 先玩一关

手机横屏后，从选关页进入第一首歌。遇到较宽的间隔时，先跳起，再用「素颜」的技能在空中补跳一次。沿路集齐 8 个收集物可以获得短暂守护。换歌后技能也会改变，具体效果见下方曲目表。

## 在 Mac 上玩

双击 `Play.command`。浏览器会打开本机地址 `http://127.0.0.1:18762/`，游玩期间保持终端开启。结束后在终端按 Ctrl+C。存档跟随浏览器和地址，其他端口或旧站点的记录不会自动迁移。

从源码启动需要 Flutter（Dart SDK 满足 `^3.9.2`）和 Python 3。缺少 `build/web/main.dart.js` 时，[启动脚本](Play.command) 会自动构建。修改源码后运行 `python3 scripts/build_web_release.py` 重新生成网页。

用左侧摇杆控制方向，推到底加速。右侧按住「跳」跳得更高。键盘用 A / D 移动，Shift 跑，空格跳，S 蹲，J 释放歌曲技能，Esc 暂停。

键盘模式会收起虚拟按键，左下角显示 J 键技能与冷却进度。点击场景空白处或左下角技能提示可恢复触控。首页显示续玩的曲目、关卡和总解锁数，六段进度条分别对应六首歌。

## 歌曲与技能

| 曲目 | 技能 | 集齐 8 个收集物 |
| --- | --- | --- |
| [素颜](docs/screens/scene0.jpg) | 空中再跳一次 | 获得短暂守护 |
| [身骑白马](docs/screens/scene1.jpg) | 向前闪冲 | 重置闪冲冷却 |
| [谁](docs/screens/scene2.jpg) | 开启糖盾 | 重置护盾冷却 |
| [静悄悄](docs/screens/scene3.jpg) | 发射花瓣 | 吸引附近的花瓣 |
| [5点20AM](docs/screens/scene4.jpg) | 空中下砸 | 增加两秒 |
| [Lost](docs/screens/scene5.jpg) | 糖线拉向高台 | 重置糖线冷却 |

[键盘模式截图](docs/screens/keyboard.jpg) · [iOS 构建说明](docs/BUILD_IOS.md) · [网页构建脚本](scripts/build_web_release.py)

## 验证

运行 `flutter test` 做回归测试。运行 `flutter test test/render_benchmark.dart -r expanded` 对比绘制开销。在相同 Flutter 环境中将该脚本复制到旧版即可复测。

此前在 Flutter 组件测试环境中运行了 219 项测试。对六首歌各自第一关的开场画面测三轮，每轮使用 900×400 逻辑像素，预热 30 次后记录 300 次固定镜头绘制。18 组结果中，单组 P50 的中位数为 40.5 微秒，单组 P95 的中位数为 72.5 微秒。前一次对应记录为 38.5 和 70 微秒。该测试仅覆盖画布指令录制，未计入物理模拟、音频、GPU 光栅化、合成或真机发热。截图来自加载了游戏字体及原画的 Flutter 组件测试。

## 音乐署名

- “Slow Jam” — Kevin MacLeod，来自 [incompetech](https://incompetech.com/music/royalty-free/index.html?Search=Search&isrc=USUAN1600015)，按 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) 授权。
- “Smooth Lovin” — Kevin MacLeod，来自 [incompetech](https://incompetech.com/music/royalty-free/index.html?Search=Search&isrc=USUAN1700077)，按 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) 授权。
- “Morning” — Kevin MacLeod，来自 [incompetech](https://incompetech.com/music/royalty-free/index.html?isrc=USUAN2300003)，按 [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) 授权。

曲目用于游戏内背景音乐；音频文件位于 `assets/audio/`。设置页的“音乐来源与授权”也可查看完整署名。

## Android

桌面 `马卡龙跑酷-debug.apk` 或：

```bash
flutter build apk --debug
```

## iOS

**Windows 不能直接打 ipa**，需 Mac + Xcode。工程已含 `ios/` 目录，配置已锁横屏、ProMotion。

- **没有 Mac？** 看 **`docs/NO_MAC_IOS.md`**（推荐先用 iPhone Safari / 添加到主屏幕）
- 有 Mac：看 **`docs/BUILD_IOS.md`**，或 `bash scripts/build_ios.sh`
- 云构建模板：`codemagic.yaml`

