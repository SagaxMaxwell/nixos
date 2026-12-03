# NixOS 配置

这套配置面向 Ryzen 7 9800X3D + RX 9070 XT 台式机，提供 `nixosConfigurations.nixos`（`x86_64-linux`），运行 NixOS unstable、CachyOS 内核、Umbriel 和 Noctalia。Intel + NVIDIA 笔记本的远程配置位于 `~/Downloads/nixos`，硬件文件、显示输出和显卡策略独立维护。

## 结构

### 文件结构

| 路径                         | 用途                                                    |
| ---------------------------- | ------------------------------------------------------- |
| `flake.nix`                  | Flake 输入、社区软件包 overlays、外部模块、缓存和检查项 |
| `configuration.nix`          | NixOS 入口、用户、启动和 Nix 设置                       |
| `hardware-configuration.nix` | 当前主机生成的磁盘和硬件配置                            |
| `home.nix`                   | maxwell 的 Home Manager 入口                            |
| `system/`                    | 字体、硬件、输入法、服务、监控、游戏和虚拟化            |
| `apps/`                      | 桌面、终端、开发和 Agent 应用                           |
| `editor/`                    | Fresh、Zed、格式化器和语言服务                          |
| `noctalia/`                  | Umbriel、Noctalia、Luciole、Greeter 和插件              |

系统服务和硬件放在 NixOS 层，应用配置优先使用 Home Manager 模块，其次使用 `home.packages`。NixOS 和 Home Manager 的 `stateVersion` 均为 `26.11`，表示数据兼容基线。Home Manager 冲突文件保存为 `*.hm-backup`，同名旧备份会被覆盖。可变用户配置中的旧字段需手动清理。

注释使用简短英文，注释上方留空行，不写同行注释。

## 软件来源

1. 优先使用 nixpkgs 或上游 flake 的原生包和模块。
2. nixpkgs 没有包但有官方 Flatpak 时使用 nix-flatpak。
3. Homebrew 只用于 Darwin 独立配置。
4. 没有现成包的项目只记录取舍，不自行打包或修改源码。

社区 flake 统一在 `flake.nix` 声明并由 `flake.lock` 锁定。`nixpkgs.overlays` 提供社区软件包，NixOS 和 Home Manager 共用这套 `pkgs`。第三方 NixOS 模块和 Home Manager 模块也在 `flake.nix` 导入，具体设置放在对应的 `system/`、`apps/` 和 `noctalia/` 文件中。

| 来源                                                   | 包或 overlay                                                                                                 |
| ------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------ |
| `epic-games-launcher`、`nix-cachyos-kernel`、`umbriel` | 直接使用上游 overlays                                                                                        |
| `llm-agents`、`mcp-servers-nix`、`multiverse`          | `pkgs.gascity`、`pkgs.kitesurf`、`pkgs.chrome-devtools-mcp`、`pkgs.mvs`                                      |
| `justray`、`luciole`、`omnidiff`、`opengrep` | 通过对应的同名 `pkgs` 属性使用                                                                               |
| `delta`、`zen-browser`                                 | `pkgs.zed-delta` 提供 Zed 的 Delta 应用，`pkgs.zen-browser-unwrapped` 由 Zen Home Manager 模块包装并应用策略 |
| `vibex` | 上游 Flake 的 `packages.x86_64-linux.vibex` 通过 overlay 暴露为 `pkgs.vibex`，由 Home Manager 安装 |

Kitab Reader 1.11.0、ibisOffice 0.8.9 和 Flectar Mail 0.1.0-alpha.7 通过 nix-flatpak 安装，bundle 来自各自的发行包并固定 SHA-256。已声明 Flathub Stable、Flathub Beta 和 GNOME Nightly，启用每周自动更新和清理闲置运行时。DOCX、XLSX、PPTX 默认交给 ibisOffice。

JustRay 通过上游包的 `overrideModAttrs` 将 Go 模块下载指向 `goproxy.cn`，并用 `vendorHash` 固定依赖。[JustRay #43](https://github.com/luynrs/justray/issues/43)

## 系统与桌面

| 范围     | 当前配置                                                                                                                                                   |
| -------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Nix      | Lix、`flakes`、`nix-command`、`pipe-operator`、`nix-ld`、XDG 基础目录、HTTP/2 和 HTTP/3。每周 GC 清理 30 天前的旧内容，随机延迟最多 1 小时，每周优化 store |
| 启动     | `systemd-boot`，最多保留 10 代；CachyOS 最新内核；开机清理临时目录                                                                                         |
| 文件系统 | Btrfs `compress=zstd:1`、每周 scrub、仅使用 zram 交换（内存一半，zstd），磁盘 swap 已禁用，启用 `systemd-oomd`                                             |
| 网络     | NetworkManager + iwd、`systemd-resolved`、BBR/FQ、OpenSSH、chrony、Tailscale、PipeWire、portal 和 `wireguard-tools`                                                   |
| 桌面服务 | GVFS、GNOME Keyring、fwupd、rtkit、nftables 和 run0；sudo 关闭。journald 持久化，最多使用 1 GiB，保留 30 天                                                |
| 代理     | JustRay 系统与用户服务共用同一包；NetworkManager dispatcher 为 TUN 设置 `172.19.0.2` 和 `~.` DNS 路由域                                                    |
| 输入法   | Fcitx5 + Rime Ice；用户词库保留，部署变化时清理旧编译缓存                                                                                                  |
| 字体     | `system/fonts.nix` 集中管理字体、回退、Fontconfig 渲染和应用字体；关闭默认字体集合，避免重复安装 Noto CJK 与位图 Emoji                                     |
| 健康监控 | Scrutiny + InfluxDB，仅监听 `127.0.0.1`（网页 `8080`、InfluxDB `8086`）                                                                                    |
| 硬件工具 | AMDGPU initrd/OpenCL、`openrgb`、`ddcutil`、`libva-utils`、`mesa-demos`、`nvtopPackages.amd`、`pciutils`、`vulkan-tools`、`vulkan-validation-layers`       |
| 虚拟化   | Podman、containerd、`buildkit`、`cloud-hypervisor` 和 `gvisor`                                                                                             |

## Umbriel 与 Noctalia

Umbriel 使用 Wayland 和上游起始配置，只覆盖明确的窗口布局、输出和外观选择。Noctalia 使用壁纸取色、自动主题、玻璃面板、天气、夜灯、壁纸轮换和桌面/锁屏组件。

| 项目         | 设置                                                                                                        |
| ------------ | ----------------------------------------------------------------------------------------------------------- |
| 快捷键       | `Super+Enter` 启动 Ghostty；`Super` 启动器；`Ctrl+Space` 切换 US 与 Rime                                    |
| 布局         | `scrolling`，默认宽度比例 `0.7`，预设 `[0.5, 0.7, 0.9]`，窗口间距 `8px`，边框 `0px`，四侧外边距以 `-8` 抵消 |
| 登录         | Noctalia Greeter 默认进入 Umbriel，登录后自动启动 Ghostty 和 Zen                                            |
| 显示输出     | 本机 Philips 32M2N8900X 使用 `3840x2160@240`、全屏 VRR、HDR、EDID 色彩配置和 sRGB SDR                       |
| 状态栏       | 顶部、智能隐藏、不占位、接触阴影；控制中心在最右侧                                                          |
| Dock         | 右侧、智能隐藏、不占位                                                                                      |
| 主题与透明度 | 壁纸取色；主题模式自动；纯黑暗色；面板玻璃效果；背景透明度 0.8                                              |
| 闲置         | 15 分钟锁屏，20 分钟熄屏，25 分钟锁定并挂起                                                                 |
| 壁纸         | 启动过渡动画；图片每 15 分钟随机轮换并递归读取目录                                                          |
| 小组件       | 桌面天气、时间、系统监控；锁屏中央时钟                                                                      |
| Luciole      | Umbriel 的文件选择器，也是目录和回收站的默认应用。浏览器和选择器均开启预览，缩略图策略为 `local`            |

插件只启用 Noctalia 官方 Git 源，并自动跟随官方源更新。已启用 `screen_recorder`、`bongocat`、`translator`、`timer`、`wallhaven`、`mpvpaper`、`kaomoji`、`notes`、`bitwarden`、`world_clock`、`wallpaper_depth`、`umbriel-companion` 和 `lyrics`。录屏插件使用 GPU 编码。

远程 Noctalia 在“锁定并挂起”唤醒后可能丢失锁屏时钟；热加载可恢复，问题已提交 [Noctalia #5444](https://github.com/noctalia-dev/noctalia/issues/5444)。插件安装后仍需按插件要求添加状态栏/桌面组件、登录或提供模型：Translator 使用启动器 /tr，Bitwarden 需要登录，深度壁纸需要模型，Video Wallpaper 支持 MOV、MP4、MKV、WebM 和 GIF。插件 Slideshow 与 Shell 图片轮换相互独立。

## 应用与 GPU

| 应用                        | 配置                                                                                                                                      |
| --------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- |
| Ghostty / Zed               | 日间 GitHub Dark Dimmed，夜间 IR Black；终端字体为 Monaspace Neon Var、Cascadia Code NF、Maple Mono NF/CN、Recursive、Sarasa Mono/Term SC |
| Fresh                       | `terminal` 主题跟随 Ghostty 的默认前景、背景和 ANSI 色板，启用系统剪贴板、相对行号、软换行、行内诊断和内联提示                            |
| Anytype                     | nixpkgs 桌面包；账户和同步在应用内设置                                                                                                    |
| Loupe                       | nixpkgs 包；常见图片格式默认由 Loupe 打开                                                                                                 |
| `mission-center` | nixpkgs 桌面包，用于系统监控 |
| Tabularis | nixpkgs 桌面包，用于数据库浏览和查询，激活时将 `followSystemTheme = true` 合并到 `$XDG_CONFIG_HOME/tabularis/config.json` |
| Kitab Reader | 官方 Flatpak，默认打开 PDF、EPUB、FB2、MOBI、DjVu、XPS/OXPS 和 CBZ/CBR/CB7 漫画 |
| PdfCraft | nixpkgs 包，用于 PDF 编辑和批注 |
| 文本文件 | Nix、纯文本和 Markdown 的桌面默认应用为 Zed |
| Zen Beta                    | 原生包，由 `zen-browser-flake` 的 Home Manager 模块设为默认浏览器。禁用应用内更新和默认浏览器检查，自动安装 AdGuard AdBlocker，默认搜索引擎为 Google，名为 `default` 的配置档页面间距为 0   |
| Blender                     | `rocmSupport = true`；Cycles 设备在应用内选择 HIP                                                                                         |
| Steam                       | GameMode、Gamescope、MangoHud；`faugus-launcher` 管理 Windows 游戏前缀，`protonup-rs` 管理外部 Proton Runner                              |
| Epic Games Launcher         | 社区 flake 模块；官方 Linux Preview，仅 x86_64-linux                                                                                      |
| ibisOffice / Flectar Mail   | 通过 nix-flatpak 声明式安装；文档格式默认交给 ibisOffice                                                                                  |
| Noctalia 插件运行时         | `bitwarden-cli`、`gpu-screen-recorder`、`libinput`、`mpvpaper`、`python3`、`slurp`、`socat`；由插件按需调用                               |

本机尚未提供 RX 9070 XT 的 PCI 地址，不能声明所有任务已绑定独显；远程 Greeter/Umbriel 保持 Intel 渲染，应用可使用 NVIDIA offload。mpv 和视频壁纸使用自动硬件解码，实际设备由运行环境选择。Flatpak、容器和应用自带运行时可能有独立设备权限。

## 终端与开发工具

| 类别       | 当前包或模块                                                                                                                                                                            |
| ---------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Shell      | Nushell、Bash、Ghostty、Starship、devenv（Nushell 集成）                                                                                                                                |
| 文件与文本 | `lsr`、`broot`、`mcat`、`ast-grep`、`fd`、`ripgrep`、Yazi；`fd` 和 `ripgrep` 作为 Yazi 搜索依赖保留                                                                                     |
| 网络与 Nix | `resterm`、`sendme`、`zstd`、`wireguard-tools`、`nix-output-monitor`、`nix-tree`、`mvs`                                                                                                 |
| 日常工具   | `atuin`、`bottom`、`zoxide`、`tealdeer`（`tldr`）、`ringboard-wayland`、Impression、Ventoy                                                                                              |
| 开发       | Fresh 和 Zed 都用 `tix lsp` 提供 Nix 语言服务，用 `nixfmt` 格式化。另有 `oxfmt`、`oxlint`、`ruff`、`ty`、`rust-analyzer`、`tombi`、`rustup`、Bun、`uv`、`gh`、OpenGrep、OmniDiff、Delta |

Fresh 是默认终端编辑器，用于 `EDITOR`、`VISUAL`、Git 和 Pi。输入时自动弹出补全，状态栏分隔符设为 `""`。保存时按语言选择格式化工具，Nix 用 nixfmt、Python 用 Ruff、Rust 用 rustfmt、TOML 用 Tombi，JS、TS 和常见 Web 文件用 Oxfmt。Zed 通过 Nix 扩展的 `nil` 入口运行 `tix lsp`，并禁用 `nixd` 入口。OmniDiff 是 `git difftool` 的默认工具。Tix 使用 nixpkgs 原始包和默认配置。

Git 的 `diff.tool` 设为 OmniDiff，运行 `git difftool` 时使用。`resterm` 用作终端 REST 客户端，`ast-grep` 用于结构化搜索。

## mpv

Ghostty、Zed、mpv、Noctalia Shell、Umbriel 和 Luciole 的不透明度设置由各自模块管理。

mpv 是已声明视频格式的默认应用，使用 `hwdec = "auto"`、`vo = "gpu-next"`、`gpu-api = "auto"`，视频外背景不透明度为 0.8。关闭内置 OSC，启用 `mpris`、`uosc + thumbfast`。

| 类型                                                     | 当前选择                                     | 状态             |
| -------------------------------------------------------- | -------------------------------------------- | ---------------- |
| 赞助商片段                                               | `sponsorblock-minimal`                       | 维护             |
| 片头/回顾/片尾                                           | `smartskip`                                  | 维护             |
| 静音跳过与加速                                           | `skipsilence`                                | 维护             |
| 字幕同步                                                 | `autosubsync-mpv`                            | 维护             |
| 同步观影                                                 | `syncplay`                                   | 维护             |
| 超分着色器                                               | `anime4k`                                    | 维护             |
| 播放器界面与缩略图                                       | `uosc + thumbfast`                           | 维护             |
| 桌面媒体控制                                             | `mpris`                                      | 安装，Linux only |
| 片头识别                                                 | `intro-fingerprint`、`TheIntroDB/mpv-script` | 停止维护或无包   |
| 语音转写                                                 | `mpv-sub-fastwhisper`                        | 无包，不安装     |
| 字幕翻译                                                 | `subtitle-translate-mpv`                     | 无包，不安装     |
| 字幕下载                                                 | `subfinder`                                  | 无包，不安装     |
| 播放历史                                                 | `mpv-janus`                                  | 无包，不安装     |
| 手势                                                     | `mpv-pointer-event`、`mpv-omniGlass`         | 停止维护或无包   |
| 流媒体预加载                                             | `ytdl-preload`                               | 无包，不安装     |
| 剪辑                                                     | `mpv_slicing_copy`、`mpv-clip-cutter`        | 停止维护或无包   |
| ModernGlass + `thumbz`、`material-osc`、`mpv-prescalers` | —                                            | 无包，不安装     |

语音转写、翻译、下载、历史、手势、流媒体预加载和剪辑脚本没有可用 nixpkgs 包或已停止维护，因此不安装。Anime4K 只提供着色器资源，不会自动改变解码或画质。thumbz 与 uosc 的接口不兼容，不能直接替换 thumbfast；采用 ModernGlass 时需要一并更换播放器界面。

## 网络与端口

| 服务      | 监听或用途                                         |
| --------- | -------------------------------------------------- |
| Scrutiny  | 127.0.0.1:8080                                     |
| InfluxDB  | 127.0.0.1:8086                                     |
| SSH       | 默认端口 `22/tcp`，由 OpenSSH 模块在本机防火墙放行 |
| JustRay   | TUN；DNS 172.19.0.2；代理端口由订阅配置决定        |
| WireGuard | 仅安装 CLI 和 NetworkManager 导入支持，未声明连接  |
| Tailscale | `tailscaled` 常驻，设备登录后加入 tailnet |

开机时 systemd 自动启动 `tailscaled`，并放行其 UDP 监听端口。`tailscaled-set` 关闭 Tailscale DNS、启用子网路由接收、清除选用的出口节点。首次注册执行 `run0 tailscale up`，并登录自己的 tailnet。

## Agent 与会话工具

| 工具              | 配置与使用                                                                                                                                                                                                                                                                   |
| ----------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Herdr             | `apps/herdr.nix` 接入 Codex 的 SessionStart 钩子和 Pi 扩展。默认 shell 是 Nushell，启用 Kitty 图形、窗格历史和 Agent 会话恢复                                                                                                                                                |
| Vibex             | 由上游 flake 的 overlay 提供，Home Manager 安装 `pkgs.vibex` |
| Gas City          | `apps/development.nix` 安装 overlay 提供的 `pkgs.gascity`，命令为 `gc`                                                                                                                                                                                                       |
| Pi                | 使用 Bun 安装声明在 `settings.packages` 中的 npm 插件；默认提供商为 OpenRouter，模型为 `openrouter/free`，凭据保留用户选择，外部编辑器为 Fresh                                                                                                                               |
| Codex             | 由 Home Manager 启用，使用可变配置，通过 Herdr 钩子同步会话状态                                                                                                                                                                                                              |
| Kitesurf          | 终端客户端由 overlay 提供为 `pkgs.kitesurf`。运行 `kitesurf --playground --mode=ansi https://example.com` 可免登录试用                                                                                                                                                       |
| Kitesurf（Codex） | `programs.codex.settings.mcp_servers.kitesurf` 使用 `chrome-devtools-mcp` 接入 Cloudflare 的远程浏览器，无需安装本地 Chrome。可在 Codex 内用 `/mcp` 查看。[桥接器打包配置](https://github.com/natsukium/mcp-servers-nix/blob/main/pkgs/official/chrome-devtools/default.nix) |
| Delta             | `delta-nix` 通过 `pkgs.zed-delta` 提供 Delta CLI 和桌面入口                                                                                                                                                                                                                  |

Pi 的 MCP 可在 `.pi/mcp.json` 或 `~/.pi/agent/mcp.json` 中单独配置。连接 Kitesurf 时，使用同一个桥接器并传入 `--wsEndpoint=wss://kitesurf.dev/devtools/browser`。

## 软件取舍

| 项目                              | 未采用或撤回原因                                                             | 当前选择                                                                        |
| --------------------------------- | ---------------------------------------------------------------------------- | ------------------------------------------------------------------------------- |
| Bcachefs                          | 现有磁盘的数据迁移待安排，暂不启用                                           | Btrfs                                                                           |
| Open PDF Studio v3 | 仍在开发 | 目前采用 PdfCraft |
| CleanSys                          | 当前锁定的 nixpkgs 尚未收录 CleanSys，Mole 的 `mole-cleaner` 包仅支持 Darwin | Darwin 暂用 Mole，NixOS 暂不安装                                                |
| all-smi                           | 没有 nixpkgs 包，不自行打包                                                  | nvtop                                                                           |
| Glanvu                            | 暂无 nixpkgs 包                                                              | Loupe                                                                           |
| BetterOffice                      | 目前只有 SDK，没有桌面应用                                                   | 暂不安装                                                                        |
| Home Assistant + SMART Sniffer    | 可提供健康面板和通知，但需要额外平台与代理                                   | Scrutiny + InfluxDB（当前选择）                                                 |
| FluxDown                          | nixpkgs 与已知社区包均无可用版本，不自行打包                                 | 暂不安装                                                                        |
| 字体                              | 方正可变悠黑的授权和可固定 Nix 来源尚未确认                                  | 思源黑体 VF → Chiron Hei HK VF；西文使用 Roboto Flex → Google Sans Flex → Inter |
| Hickory DNS                       | 虽有包，但接入 JustRay TUN/DNS 需要额外适配，完整递归功能仍不作为当前默认    | NetworkManager + systemd-resolved                                               |
| Meta oomd / MetaOOM               | 没有可用 Nix 包                                                              | systemd-oomd + zram-generator                                                   |
| Cassotis、Rime 万象及独立语法模型 | 没有稳定 nixpkgs 来源；固定快照、模型和校验值需要额外维护                    | Fcitx5 + Rime Ice                                                               |
| Spacedrive 2.x                    | nixpkgs 没有所需版本；独立封装的目录浏览和索引兼容性不足                     | Luciole；终端保留 Yazi                                                          |
| mimalloc 全局替换                 | 无法覆盖应用内分配器，混用可能导致崩溃                                       | 系统 libc 和应用默认分配器                                                      |
| LLVM libc                         | 不能替换桌面、Steam 及依赖所需的 glibc                                       | glibc                                                                           |
| 替换 journald                     | journald 已与系统完整集成                                                    | systemd-journald，并限制容量和保留时间                                          |
| mdevd                             | 不能替换桌面和硬件服务依赖的 udev                                            | systemd-udevd                                                                   |
| 替换 systemd                      | NixOS、登录会话和系统/用户服务都依赖 systemd                                 | systemd                                                                         |

## 补丁与兼容处理

仓库没有 patches、fetchpatch 或 applyPatches。现有覆盖仅用于参数或依赖：

| 位置                                            | 用途                               |
| ----------------------------------------------- | ---------------------------------- |
| flake.nix JustRay override                    | 通过 `GOPROXY` 下载 Go 模块，并固定 `vendorHash` |
| flake.nix mkShell.override                      | devShell 使用 mold 链接器          |
| apps/desktop.nix zen-browser-unwrapped.override | 将浏览器策略传给 Zen Beta 的基础包 |
| apps/desktop.nix blender.override               | 启用 ROCm                          |
| system/input.nix fcitx5-rime.override           | 注入 Rime Ice 数据                 |
| system/input.nix defaultCustom                  | 选择 Rime Ice schema               |
| system/fonts.nix                                | 固定上游字体文件；不是源码补丁     |

nixpkgs 自身可能包含构建适配，例如 Zed 的 GLib 路径、gVisor 的 ldconfig、Delta 的 ELF/RPATH 包装和 Herdr 的构建选项；这些不属于本仓库的源码补丁。

## 已知限制

- Umbriel Companion 的本机插件源与部分 Shell API 版本可能不一致。
- Noctalia 旧用户状态可能覆盖声明配置；重建不会清理旧 GUI 值。
- JustRay 遇到 tcp: unsupported header type: multi 时改用 sing-box JSON/Clash YAML；首次连接需运行 justray，按 a 导入订阅、m 切换 TUN、回车连接。
- Herdr 的 Kitty 图片协议和 Agent 会话恢复仍需 Linux 实机验证。Pi 和 Codex 凭据保留用户选择。
- Steam《艾尔登法环》的中文候选和大屏姓名框仍待定位。
- 应用、Flatpak、容器和视频壁纸的硬件设备选择仍需在实际机器上验证。
- 本机显示器 Philips 32M2N8900X 的 HDR、VRR、EDID 与 3840x2160@240 配置不复制到远程主机。

## 部署与检查

```sh
nix flake check --all-systems --no-build
nix build --no-link .#checks.x86_64-linux.noctalia-config .#checks.x86_64-linux.umbriel-config
nixos-rebuild build --flake .#nixos
nixos-rebuild switch --flake .#nixos --elevate=run0
```

OpenGrep 求值时需要构建 `opam2json`，因此完整 `nix flake check --no-build` 也需要可用的 `x86_64-linux` 构建器。显式构建两个检查项会生成 Noctalia TOML，并运行 Umbriel 的原生配置验证器。普通 Git flake 需要先 `git add` 新文件，工作树检查可使用 `path:.`。

需要更新锁定的输入时运行 `nix flake update`，回退系统代际用 `nixos-rebuild switch --rollback --no-reexec --elevate=run0`。更换机器时重新运行 `nixos-generate-config` 并核对磁盘 UUID。

Rime 配置更新后可用 `systemctl --user restart app-org.fcitx.Fcitx5@autostart.service` 重载输入法。
