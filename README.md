# KugouCore

酷狗概念版（`com.kugou.android.lite`）控制内核，C# 单文件原生实现，用于在 Windows 上通过 ADB 读取播放状态、控制播放、获取歌词。支持应用宝电脑版 / Androws 模拟器，也支持开启 USB 调试的 Android 真机；也可以作为本地 HTTP 服务运行（默认只监听 `127.0.0.1:8765`）。

## 快速开始

1. 准备设备并运行酷狗概念版：启动应用宝电脑版 / Androws，或用 USB 连接开启了调试的 Android 手机
2. 到 [Releases](https://github.com/ImLaPiGe/KugouCore/releases) 下载最新 zip 并解压
3. 双击 `examples\web\start-demo.cmd`：自动启动内核服务并打开独立网页控制台

也可以手动运行：

```powershell
# 编译（源码运行或改过源码后；发布 zip 内也带源码与脚本，可直接重编译）
powershell -NoProfile -ExecutionPolicy Bypass -File .\build.ps1

# 单次查询 / 控制
.\KugouCore.exe status
.\KugouCore.exe play

# 启动本地 HTTP 服务 + 独立网页控制台
.\KugouCore.exe server --port 8765
# 浏览器打开 examples\web\index.html
```

## 特性

- 单文件 `src/KugouCore.cs`，只依赖 .NET Framework 自带的 `csc.exe` 与 `System.Web.Extensions`
- 直连本机 ADB Server（5037）的快速通道，减少启动 `adb.exe` 的开销
- 自动发现设备：优先应用宝模拟器，找不到时回退到在线 USB 手机；可用环境变量 `KUGOU_SERIAL` 固定设备串号、`KUGOU_ADB` 指定 adb.exe 路径
- 播放状态 / 播放控制 / 音量 / 精确跳转 / 在线歌词检索与 LRC 解析 / 当前歌词行 / 歌曲封面
- HTTP 服务模式：`/health`、`/status`、`/play`、`/pause`、`/toggle`、`/play-pause`、`/next`、`/previous`、`/rewind`、`/forward`、`/stop`、`/seek`、`/volume`、`/lyrics`、`/current-line`、`/cover`
- 歌词缓存在可执行文件同级的 `歌词缓存/` 目录，封面缓存在 `封面缓存/` 目录

## 构建

需要 Windows 与 .NET Framework 4.x（系统自带）：

```powershell
powershell -NoProfile -File .\build.ps1
```

脚本会先结束正在运行的 `KugouCore.exe`（防止锁文件），再编译生成同目录的 `KugouCore.exe`。

## 使用

```powershell
# 查看完整帮助
.\KugouCore.exe help

# 状态查询
.\KugouCore.exe status
.\KugouCore.exe status --full

# 播放控制
.\KugouCore.exe play
.\KugouCore.exe pause
.\KugouCore.exe toggle
.\KugouCore.exe play-pause
.\KugouCore.exe next
.\KugouCore.exe previous
.\KugouCore.exe forward
.\KugouCore.exe rewind
.\KugouCore.exe stop

# 音量与跳转
.\KugouCore.exe volume
.\KugouCore.exe volume --set 80
.\KugouCore.exe volume --adj raise
.\KugouCore.exe volume --adj lower
.\KugouCore.exe seek --ms 60000

# 歌词
.\KugouCore.exe lyrics
.\KugouCore.exe lyrics --title "歌名" --artist "歌手"
.\KugouCore.exe lyrics --plain
.\KugouCore.exe current-line
.\KugouCore.exe current-line --offset 500

# 通道健康检查
.\KugouCore.exe health

# 本地 HTTP 服务（仅 127.0.0.1）
.\KugouCore.exe server --port 8765

# 指定设备串号（默认自动发现）
$env:KUGOU_SERIAL = '127.0.0.1:5555'
.\KugouCore.exe status

# Android 手机（USB 调试）
# 1) 用 adb devices 确认手机已连接并授权，记下串号（如 124a9e8c）
adb devices
# 2) 较新的手机建议用新版 platform-tools 里的 adb.exe；把它放到 KugouCore.exe 同目录或标准路径即可
$env:KUGOU_ADB = 'C:\platform-tools\adb.exe'   # 可选，也可把 adb.exe 放到程序同目录
$env:KUGOU_SERIAL = '124a9e8c'                 # adb devices 里显示的手机串号
.\KugouCore.exe status
```

> `previous` 可简写为 `prev`，`forward` 可简写为 `fast-forward`，`server` 可简写为 `serve`。
> `lyrics` 还支持 `--nocache` 跳过本地歌词缓存重新联网检索；`current-line` 还支持 `--nocache`。

设备自动发现规则：优先应用宝模拟器的 `127.0.0.1:*`；没有模拟器时回退到在线 USB 手机；两者都在线或想固定设备时，用 `KUGOU_SERIAL` 指定串号。

HTTP 示例：

```powershell
Invoke-RestMethod http://127.0.0.1:8765/status
Invoke-RestMethod 'http://127.0.0.1:8765/seek?ms=60000'
Invoke-RestMethod 'http://127.0.0.1:8765/lyrics?title=...&artist=...'
```

`/status` 的返回包含 `"service":"kugou-core"` 字段，调用方可据此判断端口上运行的是不是本内核。

## 示例：独立网页控制台（套用 NanoNote 酷狗工具页）

`examples/web/` 是 NanoNote `tools/kugou/` 工具页的独立示例：沿用同一套界面与逻辑，只把宿主桥接换成浏览器 `fetch` 直连本机 HTTP 服务，不依赖 NanoNote。

```powershell
# 方式一：先启动服务，再用浏览器打开 examples\web\index.html
.\KugouCore.exe server --port 8765

# 方式二：直接双击 examples\web\start-demo.cmd
# 没有 exe 时会自动编译，然后启动服务并打开页面
```

示例支持状态 / 歌词 / 封面 / 音量 / 播放控制；浏览器不能托管本地进程，所以页面里的「启动内核 / 停止内核」只给命令行提示。详见 [`examples/web/README.md`](examples/web/README.md)。

## 限制

- 面向 Windows 连接的应用宝电脑版 / Androws 模拟器，或开启 USB 调试的 Android 手机；目标应用为酷狗概念版
- 手机端建议使用新版 `adb.exe`：应用宝自带的旧版 adb 可能枚举不到新手机
- 精确跳转（seek）依赖 `cmd media_session` 能力，部分旧系统 / 旧引擎不支持
- 歌词检索依赖酷狗公开歌词接口，需要联网；离线时可读取 `歌词缓存/` 中已有缓存

## 许可

MIT，见 [LICENSE](LICENSE)。