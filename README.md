# NixOS 配置

这套配置面向 Ryzen 7 9800X3D + RX 9070 XT 台式机，提供 `nixosConfigurations.nixos`（`x86_64-linux`），运行 NixOS unstable、CachyOS 内核、Umbriel 和 Noctalia。Intel + NVIDIA 笔记本的远程配置位于 `~/Downloads/nixos`，硬件文件、显示输出和显卡策略独立维护。

## 结构

| 路径 | 用途 |
| --- | --- |
| [`flake.nix`](flake.nix) | Flake 输入、社区软件包 overlays、外部模块、缓存和检查项 |
| [`configuration.nix`](configuration.nix) | NixOS 入口、用户、启动和 Nix 设置 |
| [`hardware-configuration.nix`](hardware-configuration.nix) | 当前主机生成的磁盘和硬件配置 |
| [`home.nix`](home.nix) | maxwell 的 Home Manager 入口 |
| [`system/`](system/) | 字体、硬件、输入法、服务、监控、游戏和虚拟化 |
| [`apps/`](apps/) | 桌面、终端、开发和 Agent 应用 |
| [`editor/`](editor/) | Fresh、Zed、格式化器和语言服务 |
| [`noctalia/`](noctalia/) | Umbriel、Noctalia、Luciole、Greeter 和插件 |

NixOS 管理系统服务和硬件，Home Manager 管理用户环境。两者的 `stateVersion` 均为 `26.11`，用于确定数据兼容行为。

Fresh、Zed、Herdr、Codex、Pi 和 Tabularis 的设置文件由 Nix 生成，并以只读文件链接到 Nix store。持久修改写回对应模块。首次切换时，Home Manager 把冲突的本地文件备份为 `*.hm-backup`。仅存在于备份里的设置需要按需补入 Nix。此仓库启用了 `overwriteBackup`，同名旧备份会被覆盖。

## Nix 配置风格

- 按功能归组。多个 `programs`、`services` 或 `settings` 选项放进同一个属性集，块内的短路径可以用点号。
- 包列表显式写 `pkgs.foo`。只安装包用 `home.packages`，需要模块生成配置、提供集成或管理服务时用 `programs.foo` 或相应模块。
- 同名赋值用 `inherit foo;`，从已有属性集取同名字段用 `inherit (source) foo;`。
- 复用值默认在使用处用局部 `let … in …`。被文件内多个部分共用的值放在文件级 `let`。字体回退在各自的配置文件里定义 `fontFallbacks`。
- 固定的配置项逐条声明，便于单独修改。根据输入计算的列表或属性集可以用映射。
- 配置文件采用声明式管理。有原生只读选项时显式关闭可变模式，其余支持读取静态配置的应用可用 `pkgs.formats` 生成 JSON、TOML 等格式，再由 Home Manager 链接到 Nix store。缺少支持的字段暂缓。
- 自写 Shell 脚本用 `pkgs.writeShellApplication`，依赖列入 `runtimeInputs`。引用 Nix 包的主程序用 `lib.getExe pkgs.nushell`，需要指定二进制名时用 `lib.getExe' pkgs.systemd "resolvectl"`。系统自带命令可以使用其绝对路径。
- 能在一个属性集里写完的配置直接声明。`//` 用于合并已有数据，`lib.mkMerge` 用于需要按模块语义合并的定义。
- 连续的转换优先用 Lix 的 `|>`，例如 `builtins.readFile path |> builtins.fromTOML`。
- 普通条件值用 `if … then … else …`，条件列表用 `lib.optional` 或 `lib.optionals`，条件模块块用 `lib.mkIf`。需要修改模块优先级时才用 `lib.mkDefault` 或 `lib.mkForce`。
- 注释用简短英文，单独成行，上方留空行。

## 软件来源

软件包优先使用 nixpkgs 或上游 Flake。社区输入在 [`flake.nix`](flake.nix) 声明，由 [`flake.lock`](flake.lock) 锁定，通过 overlay 提供给 NixOS 和 Home Manager。外部模块也在 `flake.nix` 接入。

| 输入或来源 | 用途 |
| --- | --- |
| `nix-cachyos-kernel`、`umbriel` | 使用上游 overlays |
| `llm-agents`、`mcp-servers-nix`、`multiverse` | 提供 `gascity`、`kitesurf`、`chrome-devtools-mcp`、`mvs` |
| `justray`、`luciole`、`omnidiff`、`vibex` | overlay 提供同名包 |
| `delta`、`zen-browser` | 提供 `zed-delta` 和 Zen Beta 的 Home Manager 模块 |
| OpenGrep | overlay 安装固定 SHA-256 的 [v2.1.0 Linux 发行文件](https://github.com/opengrep/opengrep/releases/tag/v2.1.0) |
| nix-flatpak | 安装 Kitab Reader 1.11.0、ibisOffice 0.8.9 和 Flectar Mail 0.1.0-alpha.7 的官方 bundle，均固定 SHA-256 |

Flatpak 配置了 Flathub Stable、Flathub Beta 和 GNOME Nightly，每周自动更新并清理闲置运行时。

## 系统与桌面

| 范围 | 当前配置 |
| --- | --- |
| Nix | Lix，启用 `nix-command`、`flakes`、`pipe-operator`、`auto-allocate-uids`、`cgroups` 和 `daemon-trust-override`。默认拒绝裸 URL，启用 `nix-ld`、XDG 基础目录、HTTP/2 和 HTTP/3 |
| Store 清理 | 每周清理超过 30 天的旧内容，随机延迟最多 1 小时，每周优化 store |
| 启动 | CachyOS 内核，`systemd-boot` 保留最多 10 代，开机清理临时目录 |
| 文件系统与内存 | Btrfs `compress=zstd:1`、每周 scrub、交换空间仅使用 zram，容量为内存的一半，采用 zstd，启用 systemd-oomd |
| 系统服务 | PipeWire、GVFS、GNOME Keyring、fwupd、rtkit、nftables 和 run0。journald 持久化，最多 1 GiB，保留 30 天 |
| 输入法与字体 | Fcitx5 + Rime Ice。部署变化时清理编译缓存，保留词库。[`system/fonts.nix`](system/fonts.nix) 管理字体、回退和 Fontconfig |
| 硬件与虚拟化 | AMDGPU initrd/OpenCL、OpenRGB、ddcutil、libva-utils、Mesa demos、nvtop、pciutils 和 Vulkan 工具。Podman、containerd、buildkit、cloud-hypervisor 和 gVisor |

### Umbriel 与 Noctalia

Umbriel 使用 Wayland，以其上游起始文件为基础配置窗口布局和显示输出。Noctalia Greeter 默认进入 Umbriel，Ghostty、Zen、NetBird 托盘和 OpenRGB 通过 XDG 自启动。

| 项目 | 设置 |
| --- | --- |
| 快捷键 | `Super+Enter` 启动 Ghostty；`Super` 启动器；`Ctrl+Space` 切换 US 与 Rime |
| 布局 | `scrolling`，默认宽度比例 `0.7`，预设 `[0.5, 0.7, 0.9]`，窗口间距 `8px`，边框 `0px`，四侧外边距以 `-8` 抵消 |
| 显示输出 | 本机 Philips 32M2N8900X 使用 `3840x2160@240`、全屏 VRR、HDR、EDID 色彩配置和 sRGB SDR |
| 状态栏 | 顶部、智能隐藏、不占位，开启接触阴影。控制中心在最右侧 |
| Dock | 右侧、智能隐藏、不占位 |
| 主题与透明度 | 壁纸取色，自动切换主题，深色使用纯黑，面板使用玻璃效果，背景不透明度 0.8 |
| 闲置 | 15 分钟锁屏，20 分钟熄屏，25 分钟锁定并挂起 |
| 壁纸 | 启动过渡动画；图片每 15 分钟随机轮换并递归读取目录 |
| 小组件 | 桌面天气、时间、系统监控；锁屏中央时钟 |
| Luciole | Umbriel 的文件选择器，也是目录和回收站的默认应用。浏览器和选择器均开启预览，缩略图策略为 `local` |

插件只启用 Noctalia 官方 Git 源并跟随官方更新。当前启用的插件与对应运行时见 [`noctalia/plugins.nix`](noctalia/plugins.nix)，录屏使用 GPU 编码。Translator 可从启动器运行 `/tr`，Bitwarden 需要登录，深度壁纸需要模型。Video Wallpaper 支持 MOV、MP4、MKV、WebM 和 GIF。插件 Slideshow 与 Shell 的图片轮换分别配置。

## 桌面应用

| 应用 | 当前配置 |
| --- | --- |
| Kitab Reader | 默认打开 PDF、EPUB、FB2、MOBI、DjVu、XPS/OXPS 和已关联的漫画格式 |
| ibisOffice / Flectar Mail | ibisOffice 默认打开 DOCX、XLSX 和 PPTX。Flectar Mail 提供邮件客户端 |
| Loupe / PdfCraft | Loupe 打开常见图片格式，PdfCraft 用于 PDF 编辑和批注 |
| Tabularis | nixpkgs 安装。Home Manager 生成 `$XDG_CONFIG_HOME/tabularis/config.json`，启用 `followSystemTheme` |
| Anytype / Mission Center | Anytype 的账户与同步在应用内管理，Mission Center 用于系统监控 |
| Blender | 启用 ROCm，Cycles 设备在应用内选择 HIP |
| Steam / Epic Games Launcher | Steam 启用 GameMode、Gamescope、MangoHud，另装 Faugus Launcher 和 ProtonUp-rs。Epic Games Launcher 由 nixpkgs 安装，包支持 `x86_64-linux` |

### Zen Beta

通过上游 Home Manager 模块安装 Zen Beta，并设为系统默认浏览器。策略禁用应用内更新和默认浏览器检查，安装 AdGuard AdBlocker，将 Google 设为默认搜索引擎。Home Manager 管理 `profiles.ini`，默认档和目录均为 `zen-nix`。页面间距由只读的 `user.js` 设为 0，外部链接进入最近使用的工作区。外链路由由上游模块在激活时写入 Zen 自己维护的 `zen-space-routing.jsonlz4`。

### mpv

mpv 是已声明视频格式的默认应用。使用 `hwdec = "auto"`、`vo = "gpu-next"`、`gpu-api = "auto"`，视频外背景不透明度为 0.8。关闭内置 OSC，由 `uosc` 提供播放界面。

| 功能 | 软件包 |
| --- | --- |
| 界面与缩略图 | `uosc`、`thumbfast` |
| 跳过赞助片段 | `sponsorblock-minimal` |
| 片头、回顾与片尾 | `smartskip` |
| 静音跳过与加速 | `skipsilence` |
| 字幕同步 | `autosubsync-mpv` |
| 同步观影 | `syncplay` |
| 超分着色器 | `anime4k` |
| 桌面媒体控制 | `mpris` |

Anime4K 提供可用的着色器资源，实际启用取决于播放器配置。

## 终端与开发工具

Ghostty 默认打开 Nushell。Ghostty 与 Zed 使用浅色 GitHub Dark Dimmed、深色 IR Black，背景不透明度为 0.8，开启背景模糊。Fresh 的 `terminal` 主题跟随终端前景、背景和 ANSI 色板。

Ghostty 和 Zed 各自声明终端字体回退顺序，当前均为 Monaspace Neon Var → Cascadia Code NF → Maple Mono NF → Maple Mono NF CN → Recursive → Sarasa Mono SC → Sarasa Term SC。

| 类别 | 软件和集成 |
| --- | --- |
| Shell | Nushell、Bash、Starship、devenv（Nushell 集成） |
| 文件与文本 | `lsr`、`broot`、`mcat`、`ast-grep`、`fd`、`ripgrep`、Yazi |
| 网络与 Nix | `resterm`、`sendme`、`zstd`、`nix-output-monitor`、`nix-tree`、`mvs` |
| 日常工具 | Atuin、bottom、zoxide、tealdeer、Ringboard、Impression、Ventoy |
| 开发 | Rustup、Bun、uv、gh、OpenGrep、OmniDiff |

### Fresh 与 Zed

Nix、纯文本和 Markdown 默认用 Zed 打开。Fresh 是 `EDITOR`、`VISUAL`、Git 和 Pi 使用的终端编辑器。启用输入补全、系统剪贴板、相对行号、软换行、行内诊断和内联提示，状态栏分隔符设为 `""`。

| 语言 | 语言服务 | 保存时格式化 |
| --- | --- | --- |
| Nix | `tix lsp`，Zed 通过 `nil` 入口调用并禁用 `nixd` | `nixfmt` |
| Python | ty、Ruff | Ruff |
| Rust | rust-analyzer | Fresh 使用 rustfmt |
| TOML | Tombi | Tombi |
| JS、TS 和 Web 文件 | Zed 的 JS、JSX、TS、TSX 使用 Oxc 扩展 | Oxfmt，具体文件类型见 [Fresh](editor/fresh.nix) 和 [Zed](editor/zed.nix) |

Tix 使用 nixpkgs 原始包和默认配置。OmniDiff 是 `git difftool` 的默认工具。Git 启用 `rerere`、`fetch.prune`、`zdiff3` 和 `push.autoSetupRemote`。

## Agent 与会话工具

| 工具 | 配置与使用 |
| --- | --- |
| Herdr | nixpkgs 提供桌面应用 `herdr-app`、会话运行时 `hc` 和 TUI `herdr`。TUI 使用 `terminal` 主题，桌面应用使用自身默认外观，TUI 和 `hc` 均使用 Nushell。iOS 可经 SSH 接入 `herdr-core`。 |
| Codex | Home Manager 生成配置并启用 Herdr 会话钩子。 |
| Pi | 使用 `system` 主题，默认为 OpenRouter 的 `openrouter/free`，通过 Bun 安装声明的 npm 扩展，加载 Herdr 会话扩展。账号凭据由用户管理。 |
| Kitesurf | Codex 使用 `chrome-devtools-mcp` 连接 `wss://kitesurf.dev/devtools/browser`，可用 `/mcp` 查看。CLI 可用 `kitesurf --playground --mode=ansi https://example.com` 试用。Pi 可通过 `.pi/mcp.json` 或 `~/.pi/agent/mcp.json` 接入同一个桥接器。 |
| Vibex | 上游 Flake 提供的 Agent 工作台。 |
| Gas City | 安装 `pkgs.gascity`，命令为 `gc`。 |
| Delta | `pkgs.zed-delta` 提供 CLI 和桌面入口。 |

Herdr 开启 Agent 恢复、pane 历史和 Kitty 图片协议。退出客户端（`Ctrl+B` 后按 `Q`）保留后台进程，可恢复布局、受支持的 Agent 会话和屏幕历史。图片显示取决于 Agent 的终端识别。版本由 Nix 管理。[Herdr 会话恢复](https://herdr.dev/docs/session-state/)

## 网络与端口

NetworkManager 使用 iwd，DNS 由 systemd-resolved 管理。系统启用 BBR/FQ、OpenSSH 和 chrony。

| 服务 | 监听或用途 |
| --- | --- |
| Scrutiny | `127.0.0.1:8080`，使用 InfluxDB 保存 SMART 监测数据 |
| InfluxDB | `127.0.0.1:8086` |
| OpenSSH | 默认 `22/tcp`，由模块配置防火墙 |
| JustRay | 系统与用户服务共用软件包。TUN 启用时 dispatcher 为对应接口设置 `172.19.0.2` 和 `~.`，代理端口由订阅决定 |
| NetBird | 后台由 systemd 开机启动，托盘由 Home Manager 随图形会话启动 |

NetBird 开启 DNS、IPv6、客户端和服务端路由，按需连接关闭。内置 SSH 开启 JWT 验证、root、SFTP 和双向端口转发，访问权限及公网出口由管理后台分配。首次连接需要登录。NixOS 模块生成只读的 `50-nixos.json`，服务启动前将它合并到 NetBird 的可写运行配置中。

## 软件取舍

| 项目 | 暂缓原因 | 当前选择 |
| --- | --- | --- |
| Bcachefs | 现有磁盘的数据迁移待安排，暂不启用 | Btrfs |
| Open PDF Studio v3 | 仍在开发 | 目前采用 PdfCraft |
| CleanSys | 当前锁定的 nixpkgs 尚未收录 CleanSys，Mole 的 `mole-cleaner` 包仅支持 Darwin | Darwin 暂用 Mole，NixOS 暂不安装 |
| all-smi | 没有 nixpkgs 包，不自行打包 | nvtop |
| Glanvu | 暂无 nixpkgs 包 | Loupe |
| BetterOffice | 目前只有 SDK，没有桌面应用 | 暂不安装 |
| Home Assistant + SMART Sniffer | 可提供健康面板和通知，但需要额外平台与代理 | Scrutiny + InfluxDB（当前选择） |
| FluxDown | nixpkgs 与已知社区包均无可用版本，不自行打包 | 暂不安装 |
| 字体 | 方正可变悠黑的授权和可固定 Nix 来源尚未确认 | 思源黑体 VF → Chiron Hei HK VF；西文使用 Roboto Flex → Google Sans Flex → Inter |
| Hickory DNS | 虽有包，但接入 JustRay TUN/DNS 需要额外适配，完整递归功能仍不作为当前默认 | NetworkManager + systemd-resolved |
| Meta oomd / MetaOOM | 没有可用 Nix 包 | systemd-oomd + zram-generator |
| Cassotis、Rime 万象及独立语法模型 | 没有稳定 nixpkgs 来源；固定快照、模型和校验值需要额外维护 | Fcitx5 + Rime Ice |
| Spacedrive 2.x | nixpkgs 没有所需版本；独立封装的目录浏览和索引兼容性不足 | Luciole；终端保留 Yazi |
| mimalloc 全局替换 | 无法覆盖应用内分配器，混用可能导致崩溃 | 系统 libc 和应用默认分配器 |
| LLVM libc | 不能替换桌面、Steam 及依赖所需的 glibc | glibc |
| 替换 journald | journald 已与系统完整集成 | systemd-journald，并限制容量和保留时间 |
| mdevd | 不能替换桌面和硬件服务依赖的 udev | systemd-udevd |
| 替换 systemd | NixOS、登录会话和系统/用户服务都依赖 systemd | systemd |

mpv 暂缓配置额外的片头识别、字幕转写、翻译和下载、独立播放历史、手势、预加载与剪辑脚本。ModernGlass 需要配套兼容的缩略图脚本，目前使用 `uosc` 和 `thumbfast`。

## 打包与兼容

本仓库使用包参数和模块选项完成适配。nixpkgs 仍提供其自身的上游构建适配。

| 位置 | 用途 |
| --- | --- |
| [`flake.nix`](flake.nix) | JustRay 通过 `overrideModAttrs` 设置 Go 模块代理为 `goproxy.cn`，并以 `vendorHash` 固定依赖。[JustRay #43](https://github.com/luynrs/justray/issues/43) |
| [`flake.nix`](flake.nix) devShell | 使用 mold 链接器 |
| [`apps/desktop.nix`](apps/desktop.nix) | 为 Blender 启用 ROCm |
| [`system/input.nix`](system/input.nix) | 给 fcitx5-rime 提供 Rime Ice 数据并声明默认 schema |
| [`system/fonts.nix`](system/fonts.nix) | 固定上游字体文件 |

## 已知问题与排查

- **Noctalia**。旧用户状态可能覆盖声明项，Umbriel Companion 可能遇到 Shell API 版本差异。远程机器挂起后锁屏时钟偶尔消失，可热加载恢复。[Noctalia #5444](https://github.com/noctalia-dev/noctalia/issues/5444)
- **JustRay**。首次运行用 `a` 导入订阅、`m` 切换 TUN，回车连接。遇到 `tcp: unsupported header type: multi` 时可换用 sing-box JSON 或 Clash YAML。
- **GPU**。本机尚未声明 RX 9070 XT 的 PCI 地址。远程 Greeter 和 Umbriel 使用 Intel 渲染，应用可使用 NVIDIA offload。mpv 和视频壁纸由运行环境自动选择解码设备，Flatpak 和容器的设备访问需从实际运行环境核对。
- **Steam**。《艾尔登法环》的中文候选和大屏姓名框仍待定位。

## 部署与检查

先在仓库目录检查配置并构建。

```sh
nix flake check --all-systems --no-build
nix build --no-link .#checks.x86_64-linux.noctalia-config .#checks.x86_64-linux.umbriel-config
nixos-rebuild build --flake .#nixos
```

确认构建成功后执行 `nixos-rebuild switch --flake .#nixos --elevate=run0`。

显式构建两个检查项会生成 Noctalia TOML，并运行 Umbriel 的原生配置验证器。普通 Git flake 需要先 `git add` 新文件，工作树检查可使用 `path:.`。

需要更新锁定的输入时运行 `nix flake update`，回退系统代际用 `nixos-rebuild switch --rollback --no-reexec --elevate=run0`。更换机器时应重新生成并核对硬件配置和磁盘 UUID。远程笔记本保留自己的硬件、显示输出和显卡策略。

Rime 配置更新后可用 `systemctl --user restart app-org.fcitx.Fcitx5@autostart.service` 重载输入法。
