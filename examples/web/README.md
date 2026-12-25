# 独立网页示例（直接套用 NanoNote 酷狗工具页）

`examples/web/` 就是 NanoNote `tools/kugou/` 工具页的独立版：界面、样式、轮询、歌词定位、封面、音量控制全部沿用原工具，只把 NanoNote 的宿主桥接替换为浏览器 `fetch` 直连 KugouCore HTTP 服务，不依赖 NanoNote 本体。

## 运行

0. 准备设备：启动应用宝电脑版 / Androws 模拟器，或用 USB 连接开启了调试的 Android 手机，并运行酷狗概念版
1. 先启动 KugouCore HTTP 服务（默认 `127.0.0.1:8765`）：

   ```powershell
   .\KugouCore.exe server --port 8765
   ```

2. 用浏览器打开 `examples/web/index.html`。

也可以直接双击 `start-demo.cmd`：没有 `KugouCore.exe` 时会先调用 `build.ps1` 编译，再启动服务并打开页面。

## 和 NanoNote 工具页的区别

| 能力 | NanoNote 工具页 | 独立示例页 |
|---|---|---|
| 状态 / 歌词 / 封面 / 音量 / 播放控制 | 通过宿主 `call('http')` 代理 | 浏览器 `fetch` 直连（KugouCore 已带 CORS 头） |
| 启动 / 停止内核 | 由宿主 `exec` 托管进程 | 浏览器不能托管进程，按钮只提示用命令行启动 / Ctrl+C 停止 |
| 顶栏按钮 / 菜单 / 徽标 / 底部信息条 | 注册到 NanoNote | 不注册，仅页面内提示 |
| 设置 | 宿主设置页持久化 | 使用 `localStorage`（`kugou:cfg`）保存端口与上次连通端口 |

> 修改界面时优先改 NanoNote `tools/kugou/`，再把 `index.html` / `tool.css` / `tool.js` 同步到这里；本目录只需要保留 `STANDALONE` 相关的桥接差异。