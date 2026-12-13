# 应用与工具

[返回 README](../README.md)

记录本仓库声明的应用、命令行工具及主要服务，以及涉及配置取舍的系统应用。

## 桌面应用与日常工具

| 应用 | 用途 | 配置与取舍 |
| --- | --- | --- |
| Kitab Reader | 阅读 PDF、电子书、DjVu、XPS 和漫画 | 已关联的文档和漫画格式默认用它打开。 |
| ibisOffice | 编辑文档、表格和演示文稿 | 默认打开 DOCX、XLSX 和 PPTX。 |
| Flectar Mail | 收发与管理邮件 | 通过 Flatpak 安装。 |
| Loupe | 查看图片 | 默认打开常见图片格式。 |
| Open PDF Studio | 编辑和批注 PDF | 使用官方 Flake。 |
| Luciole | 浏览和管理文件 | 终端文件管理使用 Yazi。 |
| Tabularis | 连接数据库、浏览数据和执行 SQL | Home Manager 生成 `$XDG_CONFIG_HOME/tabularis/config.json` 并启用 `followSystemTheme`。 |
| Anytype | 管理笔记和个人知识库 | 账户与同步在应用内管理，软件包来自主 nixpkgs。 |
| Mission Center | 查看进程和系统资源占用 | — |
| Blender | 三维建模、动画和渲染 | 启用 ROCm，Cycles 设备在应用内选择 HIP。 |
| Steam | 购买、管理与运行游戏 | 集成 GameMode、Gamescope 和 MangoHud。 |
| Epic Games Launcher | 管理与运行 Epic 游戏 | 使用 nixpkgs 的 `x86_64-linux` 软件包。 |
| Faugus Launcher | 使用 Wine 或 Proton 管理与运行游戏 | — |
| ProtonUp-rs | 安装和管理兼容层版本 | — |
| GameMode | 为游戏动态调整系统性能设置 | — |
| Gamescope | 为游戏提供独立的合成环境 | — |
| MangoHud | 在游戏中显示帧率和资源占用 | — |
| Umbriel | 管理 Wayland 窗口和工作区 | — |
| Noctalia | 提供桌面面板和系统界面 | — |
| Noctalia Greeter | 提供图形登录界面 | — |
| Ringboard | 保存和检索 Wayland 剪贴板历史 | — |
| Fcitx5 | 管理输入法 | — |
| Rime Ice | 提供 Rime 中文输入方案 | — |
| GPU Screen Recorder | 使用 GPU 录制桌面或游戏 | — |
| mpvpaper | 使用视频作为桌面壁纸 | — |
| Bitwarden CLI | 供 Noctalia 集成访问 Bitwarden 密码库 | — |
| Slurp | 在 Wayland 上选择屏幕区域 | — |

Noctalia 的插件提供录屏、Bongo Cat、翻译、计时、Wallhaven、视频壁纸、颜文字、便签、Bitwarden、世界时钟、壁纸景深、Umbriel 集成和歌词显示。启用项以 [插件配置](../noctalia/plugins.nix) 为准。

### Steam 与 Decky 插件

Steamix 提供可在登录界面选择的 Steam Gaming Mode，Steam 和 Decky 插件均使用 `maxwell`。进入 Gaming Mode 后，在 Decky 的 **Settings → General → Store Channel → Custom** 填入 `http://127.0.0.1:8737/plugins`。代理只在本机监听，额外来源只登记 Store Proxy 自己的仓库。

| 分类 | 工具 | 用途或状态 |
| --- | --- | --- |
| 基础配置 | [Steamix](https://github.com/arunoruto/steamix) | 已配置。提供 Gaming Mode 会话，Decky Loader 由 Jovian 软件包提供，以支持自定义商店。 |
| 基础配置 | [Decky Store Proxy](https://github.com/paulmiro/decky-store-proxy) | 已配置本机商店代理。可选的 Store Proxy 面板插件用于手动刷新索引。 |
| General · 通用 | [DeckyHub](https://github.com/mazillka/deckyhub-plugin) | 查找、安装和跟踪插件更新。仅记录。 |
| General · 通用 | [New Suspend Mode](https://github.com/hileydson/New-Suspend-Mode) | 用游戏进程暂停等方式提供替代挂起行为。仅记录，需按设备和游戏验证。 |
| General · 通用 | [DeepPause](https://www.reddit.com/r/SteamDeck/comments/1wpx4iv/deep_pause_quick_resume/) | 预览阶段项目，尝试暂停游戏进程并将待恢复数据转移到磁盘。仅记录，尚未确认公开安装包。 |
| General · 通用 | [Boiler S2-S4 Switcher](https://github.com/FlightDan/SteamOS-S2-S4-switcher) | 切换 SteamOS 的睡眠或休眠行为。仅记录。 |
| Graphics · 通用图形增强 | [MAKO](https://github.com/eugeniosegala/MAKO) | 补帧、缩放和着色器控制。仅记录。 |
| Graphics · 通用图形增强 | [Decky MultiFrameGen](https://github.com/MWGIH/DeckyMultiFrameGen) | 按游戏管理多个补帧后端。仅记录。 |
| Graphics · 通用图形增强 | [Decky FrameGen Hub](https://github.com/davnozdu/Decky-FrameGen-Hub) | 整合补帧和超分辨率后端，功能取决于硬件。仅记录。 |
| Hardware · 跨设备硬件 | [Led Lights](https://github.com/mops1k/decky-led-lights) | 调整受支持设备的 LED 灯效。仅记录。 |

## Zen Beta

通过上游 Home Manager 模块安装 Zen Beta，并设为系统默认浏览器。

策略禁用应用内更新和默认浏览器检查，将 Google 设为默认搜索引擎，通过 Mozilla Add-ons 自动安装 AdGuard AdBlocker，并阻止安装 uBlock Origin。

Home Manager 管理 `profiles.ini`，默认档和目录均为 `zen-nix`。页面间距由只读的 `user.js` 设为 0，外部链接进入最近使用的工作区。Zen 重新启动时恢复上次打开的窗口与标签页。外链路由由上游模块在激活时写入 Zen 自己维护的 `zen-space-routing.jsonlz4`。

## mpv 与媒体播放

mpv 是已声明视频格式的默认应用。使用 `hwdec = "auto"`、`vo = "gpu-next"`、`gpu-api = "auto"`，视频外背景不透明度为 0.8。关闭内置 OSC，由 Material OSC 提供播放界面。

| 功能 | 软件包 |
| --- | --- |
| 界面与缩略图 | Material OSC、`thumbfast` |
| 跳过赞助片段 | Material OSC 内置 SponsorBlock，自动跳过 YouTube 赞助片段 |
| 片头、回顾与片尾 | JumpSkip |
| 静音跳过与加速 | mpv-skipsilence（`pkgs.mpvScripts.skipsilence`） |
| 字幕同步 | LAPSE 命令行，对齐字幕并校正帧率漂移和剪辑差异 |
| 同步观影 | `syncplay` |
| 超分着色器 | ArtCNN C4F16 |
| 桌面媒体控制 | `mpris` |

JumpSkip 按章节和在线时间戳跳过片头、回顾与片尾。切换后重启 mpv，必要时检查 `mpv/scripts/jumpskip.lua` 是否已部署到 XDG 配置目录。用 `mpv --profile=artcnn 文件` 启用 ArtCNN。

Material OSC 使用官方 Flake，通过 `programs.mpv.scripts` 加载。inotify-tools 为 Material OSC 提供配置热重载。JumpSkip 和 ArtCNN 使用 Flake 锁定的上游原文件。

运行 `lapse video.mkv subtitle.srt` 对齐字幕，原字幕默认备份为 `.bak`。


## 终端与开发工具

Ghostty 默认打开 Nushell。Ghostty 与 Zed 使用浅色 GitHub Dark Dimmed、深色 IR Black，背景不透明度为 0.8，开启背景模糊。Fresh 的 `terminal` 主题跟随终端前景、背景和 ANSI 色板。

Ghostty 和 Zed 各自声明终端字体回退顺序，当前均为 Monaspace Neon Var → Cascadia Code NF → Maple Mono NF → Maple Mono NF CN → Recursive → Sarasa Mono SC → Sarasa Term SC。

| 工具 | 用途 |
| --- | --- |
| Ghostty | 终端模拟器 |
| Nushell | 使用结构化数据和管道的 Shell |
| Bash | 执行 Shell 脚本与交互命令 |
| Starship | 渲染跨 Shell 提示符 |
| devenv | 声明并进入开发环境 |
| Atuin | 检索与管理 Shell 历史 |
| bottom | 在终端查看系统资源与进程 |
| zoxide | 按访问历史快速切换目录 |
| tealdeer | 在终端查看命令用法示例 |
| broot | 浏览和检索目录树 |
| mcat | 在终端预览文件 |
| ast-grep | 按语法树搜索和重写代码 |
| fd | 搜索文件和目录 |
| ripgrep | 搜索文件内容 |
| Yazi | 在终端浏览和管理文件 |
| curl | 发起 HTTP 请求，供 JumpSkip 查询时间戳 |
| resterm | 在终端构造和测试 HTTP 请求 |
| sendme | 通过点对点连接传输文件 |
| zstd | 压缩和解压数据 |
| nix-output-monitor | 显示 Nix 构建进度 |
| nix-tree | 浏览 Nix 闭包依赖和大小 |
| mvs | 查找和选取 nixpkgs 中的历史软件包版本 |
| CleanSys | 扫描并按需清理缓存和构建产物 |
| Git | 管理版本历史和代码变更 |
| gh | 在终端操作 GitHub |
| OmniDiff | 通过官方 Flake 安装，按内容比较文件并提供 Git diff 视图 |
| Rustup | 安装和切换 Rust 工具链 |
| Bun | 运行 JavaScript 和管理 npm 依赖 |
| uv | 管理 Python 项目、虚拟环境和包 |
| Oxlint | 检查 JavaScript 和 TypeScript 代码 |
| Oxfmt | 格式化 JavaScript、TypeScript 和受支持的配置文件 |
| Ruff | 检查并格式化 Python |
| ty | 检查 Python 类型并提供语言服务 |
| nixfmt | 格式化 Nix 代码 |
| Fresh | 在终端编辑代码和文本 |
| Zed | 在图形界面编辑代码并使用语言服务 |
| Tix | 提供 Nix 语言服务 |
| VS Code JSON Language Server | 校验 JSON、JSONC 及其 schema |
| rust-analyzer | 提供 Rust 语言服务 |
| rustfmt | 格式化 Rust 代码 |
| Tombi | 校验、补全和格式化 TOML |
| lsr | 列出目录内容 |
| Impression | 将系统映像写入可移动磁盘 |
| Ventoy | 制作可启动多个系统映像的 U 盘 |
| OpenGrep | 通过规则扫描源码中的安全问题 |
| Python | 运行 Python 脚本 |
| socat | 连接和转发套接字或其他数据流 |
| nvtop | 在终端查看 GPU 负载 |
| ddcutil | 通过 DDC/CI 调整外接显示器 |
| libva-utils | 检查 VA-API 硬件加速能力 |
| Mesa demos | 验证 OpenGL 等图形功能 |
| pciutils | 列出和检查 PCI 设备 |
| Vulkan Tools | 查询和测试 Vulkan 设备 |
| Vulkan Validation Layers | 检查 Vulkan API 调用 |
| OpenRGB | 控制兼容设备的 RGB 灯效 |
| HyperColor | 管理受支持设备的显示设置 |
| libinput | 检查和调试输入设备 |

### Fresh 与 Zed

Nix、纯文本和 Markdown 默认用 Zed 打开。Fresh 是 `EDITOR`、`VISUAL`、Git 和 Pi 使用的终端编辑器。启用输入补全、系统剪贴板、相对行号、软换行、行内诊断和内联提示，状态栏分隔符设为 `""`。

| 语言 | 语言服务 | 保存时格式化 |
| --- | --- | --- |
| Nix | `tix lsp`，Zed 通过 `nil` 入口调用并禁用 `nixd` | `nixfmt` |
| JSON、JSONC | Fresh 自动启动 VS Code JSON Language Server，启用语法和 schema 校验 | Fresh 使用 Oxfmt |
| Python | ty、Ruff | Ruff |
| Rust | rust-analyzer | Fresh 使用 rustfmt |
| TOML | Tombi | Tombi |
| JS、TS 和 Web 文件 | Zed 的 JS、JSX、TS、TSX 使用 Oxc 扩展 | Oxfmt，具体文件类型见 [Fresh](../editor/fresh.nix) 和 [Zed](../editor/zed.nix) |

Tix 使用 nixpkgs 原始包和默认配置。OmniDiff 是 `git difftool` 的默认工具。Git 启用 `rerere`、`fetch.prune`、`zdiff3` 和 `push.autoSetupRemote`。

Home Manager 安装 `gh`，由 `programs.gh.gitCredentialHelper` 为 GitHub 和 Gist 的 HTTPS 连接配置凭据助手。首次登录运行 `gh auth login`。若提示是否由 `gh` 配置 Git，选择跳过。Wayland 会话通过 `wl-clipboard-rs` 的 `wl-copy` 复制设备代码。 [Git 模块](../apps/git.nix)

## AI 与会话工具

| 工具 | 配置与使用 |
| --- | --- |
| Herdr | nixpkgs 提供桌面应用 `herdr-app`、会话运行时 `hc` 和 TUI `herdr`。TUI 使用 `terminal` 主题，桌面应用使用自身默认外观，TUI 和 `hc` 均使用 Nushell。iOS 可经 SSH 接入 `herdr-core`。 |
| Codex | 编程 Agent。Home Manager 生成配置并启用 Herdr 会话钩子。 |
| Claude Code | 编程 Agent。Home Manager 启用 `claude-code`。账号凭据由用户管理。 |
| Pi | 可扩展的终端编程 Agent。使用 `system` 主题，默认为 OpenRouter 的 `openrouter/free`，通过 Bun 安装声明的 npm 扩展。账号凭据由用户管理。 |
| Chrome DevTools MCP | 将浏览器调试接口提供给 Agent。当前用作 Kitesurf 桥接器。 |
| Kitesurf | 为 Agent 提供浏览器自动化。Codex、Claude Code 和 Pi 共用 Home Manager 声明的 MCP 服务，Pi 由 MCP Adapter 读取 `~/.config/mcp/mcp.json`。 |
| Vibex | 上游 Flake 提供的 Agent 工作台。 |
| Gas City | 编排和管理多个 Agent。安装 `pkgs.gascity`，命令为 `gc`。 |
| Delta | 提供代码审阅和 Agent 协作工作台。`pkgs.zed-delta` 提供 CLI 和桌面入口。 |

Herdr 开启 Agent 恢复、pane 历史和 Kitty 图片协议。退出客户端（`Ctrl+B` 后按 `Q`）保留后台进程，可恢复布局、受支持的 Agent 会话和屏幕历史。图片显示取决于 Agent 的终端识别。版本由 Nix 管理。[Herdr 会话恢复](https://herdr.dev/docs/session-state/)

### Pi 扩展

| 扩展 | 用途 |
| --- | --- |
| `billion-context` | 长会话上下文管理 |
| `pi-observational-memory` | 将会话内容整理为可延续的记忆 |
| `pi-lens` | 提供语言服务、诊断和代码反馈 |
| `pi-subagents@0.90.0` | 调用子 Agent，配置位于 `~/.pi/agent/pi-subagents/config.json`。[nicobailon/pi-subagents](https://github.com/nicobailon/pi-subagents) |
| `pi-web-access@0.48.0` | 搜索和获取网页资料。[nicobailon/pi-web-access](https://github.com/nicobailon/pi-web-access) |
| `@juicesharp/rpiv-todo` | 管理会话待办 |
| `pi-mcp-adapter` | 加载 MCP 服务并提供 `/mcp-adapter` |
| `@narumitw/pi-starship` | 使用 Starship 渲染 Pi 状态栏 |
| `pi-agent-browser-native` | 使用 `agent-browser` 操作独立浏览器会话，配置位于 `~/.pi/config/pi-agent-browser-native/config.json` |
| `pi-control-surfbird-for-kitesurf` | 使用 Kitesurf 的 Surfbird 浏览器会话，配置位于 `~/.pi/agent/surfbird.json` |

[Pi 模块](../apps/pi.nix)声明扩展清单和核心设置。可用 `pi list` 查看启用及固定版本的包，仓库来源可在 `~/.pi/agent/npm/node_modules/pi-subagents/package.json` 的 `repository` 核对。扩展各自读取上游支持的配置文件。Pi Starship 的覆盖文件是 `~/.pi/agent/pi-starship.toml`。CometAPI 模型目录由用户维护在 `~/.pi/agent/models.json`，凭据由 Pi 的登录流程管理。支持推理的模型逐项声明 `reasoning: true`，Pi 默认从 `medium` 开始。 [Pi 模型配置](https://docs.pi.dev/latest/models)

## 系统与网络工具

| 工具 | 用途 |
| --- | --- |
| NetBird | 连接私有组网并管理路由，提供桌面托盘 |
| sing-box | 提供 TUN 代理、DNS 和分流，按流量类别选择对应分组 |
| OpenSSH | 提供 SSH 远程登录 |
| NetworkManager、iwd | 分别管理网络连接和 Wi-Fi |
| systemd-resolved、Chrony | 分别提供系统 DNS 解析和网络校时 |
| nftables | 管理防火墙规则 |
| PipeWire、rtkit | 分别管理音视频流和实时调度权限 |
| GVFS、GNOME Keyring | 分别接入文件系统后端和保存会话密钥 |
| fwupd | 管理设备固件更新 |
| run0 | 以授权身份运行系统管理命令 |
| Flatpak | 管理沙箱化桌面应用 |
| Scrutiny、InfluxDB | 分别监控磁盘 SMART 健康和存储时序数据 |
| Podman、containerd | 分别管理和运行容器 |
| BuildKit | 构建容器镜像 |
| gVisor | 为容器提供隔离运行时 |
| Cloud Hypervisor | 运行轻量虚拟机 |
| systemd-oomd、zram-generator | 分别处理内存压力和配置压缩内存交换空间 |
| Home Manager | 声明和管理用户应用与配置 |
| Disko | 声明磁盘布局 |
| EYD | 开机按清单保留根卷文件，将其余内容移到 `/oldroot`。见 [根目录与持久化](system.md#根目录与持久化) |
| Lix、nix-ld | 分别管理 Nix 软件环境和运行需要通用动态链接器的程序 |

### 功耗管理

system76-power 管理 CPU 功耗，通过 `org.freedesktop.UPower.PowerProfiles` 接入 Noctalia 的省电、平衡和性能档位。`power-profiles-daemon` 已关闭。 [Noctalia 功耗档位](https://docs.noctalia.dev/noctalia/v5.6.0/ipc/system-controls/#power-profile)

RX 9070 XT 启用 AMD OverDrive，LACT 可读取和调整显卡功耗设置。CoolerControl 管理受支持的机箱和 CPU 风扇，显卡风扇使用固件默认曲线。[CoolerControl GPU 文档](https://docs.coolercontrol.org/devices/gpus)

## 软件取舍

| 项目 | 取舍 |
| --- | --- |
| Watt / system76-power | 当前用 system76-power。Watt 1.4.0 缺少 Noctalia 所需的 D-Bus 接口，兼容修复已提交，等待合入。 [Watt PR #138](https://github.com/NotAShelf/watt/pull/138) |
| EYD、Preservation | 采用 EYD 的原生 initrd 模块自动清理 Bcachefs 根目录。Preservation 管理指定路径的持久化，自动清理根卷需要另配重置机制 |
| Open PDF Studio v3 | 目标是使用 v3。v3 仍在开发，当前用官方 Flake 提供的 Open PDF Studio。 [v3 上游仓库](https://github.com/OpenAEC-Foundation/open-pdf-studio-v3) |
| Hyperjump JSON Language Server | 当前锁定的 nixpkgs 暂无可用包，当前采用 VS Code JSON Language Server |
| all-smi | 没有 nixpkgs 包，不自行打包，当前采用 nvtop |
| Glanvu | 暂无 nixpkgs 包，当前采用 Loupe |
| BetterOffice | 目前只有 SDK，没有桌面应用，暂不安装 |
| Home Assistant + SMART Sniffer | 可提供健康面板和通知，但需要额外平台与代理，当前采用 Scrutiny + InfluxDB |
| FluxDown | nixpkgs 与已知社区包均无可用版本，不自行打包，暂不安装 |
| 字体 | 方正可变悠黑的授权和可固定 Nix 来源尚未确认，当前采用 思源黑体 VF → Chiron Hei HK VF；西文使用 Roboto Flex → Google Sans Flex → Inter |
| Hickory DNS | 当前由 NetworkManager 与 systemd-resolved 管理系统 DNS，代理流量按 sing-box 的 DNS 规则处理 |
| Meta oomd / MetaOOM | 没有可用 Nix 包，当前采用 systemd-oomd + zram-generator |
| Cassotis、Rime 万象及独立语法模型 | `rime-wanxiang` 已入库，仍需独立语法模型。当前采用 Fcitx5 + Rime Ice，等待可复现的模型来源 |
| Spacedrive 2.x | nixpkgs 提供 0.4.3，2.x 尚未达到可替换当前目录浏览和索引用途的版本。继续使用 Luciole 和 Yazi |
| 系统基础组件 | 沿用 glibc、应用默认分配器、systemd、journald 和 udev，保持桌面、Steam 和系统服务兼容 |
