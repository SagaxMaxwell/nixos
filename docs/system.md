# 系统与网络

[返回 README](../README.md)

## 系统与桌面

同一份配置用于两台机器：AMD Ryzen + RX 9070 XT 台式机，以及 Intel Lunar Lake + Arc 集显的笔记本。两台的硬件、显卡和显示输出分别设置，其余配置共用。

NixOS 管理系统服务和硬件，Home Manager 管理用户环境。两者的 `stateVersion` 均为 `26.11`，用于确定数据兼容行为。

Home Manager 声明 XDG 用户目录，激活时补建缺失的目录，例如 `~/Downloads`，并用 `user-dirs.dirs` 标记位置。Fresh、Zed、Herdr、Codex、Pi 和 Tabularis 的设置文件由 Nix 生成，并以只读文件链接到 Nix store。持久修改写回对应模块。

| 范围 | 当前配置 |
| --- | --- |
| 主机名称 | 显示名称为 `Maxwell's NixOS`，网络主机名为 `maxwells-nixos` |
| Nix | Lix，启用 `nix-command`、`flakes`、`pipe-operator`、`auto-allocate-uids`、`cgroups` 和 `daemon-trust-override`。默认拒绝裸 URL，启用 `nix-ld`、XDG 基础目录、HTTP/2 和 HTTP/3。下载重试 10 次，首次连接超时 5 秒，最长连接超时 60 秒，停滞 300 秒后重试，构建失败后继续其余任务 |
| Store 清理 | 每周清理超过 30 天的旧内容，随机延迟最多 1 小时，每周优化 store |
| 启动 | CachyOS 内核，`systemd-boot` 保留最多 10 代，开机清理临时目录 |
| 磁盘 | Disko 创建 Bcachefs，四个子卷共用全文件系统 `zstd:1` 策略，每月 scrub。UEFI 启动分区为 FAT32 |
| 内存 | 交换空间为内存一半的 zram，压缩算法为 `zstd`，启用 systemd-oomd |
| 启动压缩 | 系统和安装镜像的 initrd 使用 nixpkgs 默认 Zstd，安装镜像的 SquashFS 使用默认 Zstd 19 级 |
| 系统服务 | PipeWire、GVFS、GNOME Keyring、fwupd、rtkit、nftables 和 run0。journald 持久化，最多 1 GiB，保留 30 天 |
| 输入法与字体 | Fcitx5 + Rime Ice。词库更新后若未生效，在 Fcitx5 中选择「重新部署」。[`system/fonts.nix`](../system/fonts.nix) 管理字体、回退和 Fontconfig |
| 硬件与虚拟化 | 台式机使用 AMDGPU initrd/OpenCL 和 `ddcutil`，笔记本使用 Intel media driver 与 `vpl-gpu-rt`。两者都启用 HyperColor、libva-utils、Mesa demos、nvtop、pciutils 和 Vulkan 工具。Podman、containerd、buildkit、cloud-hypervisor 和 gVisor |

台式机的 CPU 功耗策略由 Watt 管理，GPU 功耗使用 LACT；笔记本使用 `power-profiles-daemon`，没有独立 GPU 调节。两台的机箱和 CPU 散热风扇由 CoolerControl 管理。工具适用范围见 [应用清单](apps.md#功耗管理)。

### 根目录与持久化

| 位置 | 重启行为 |
| --- | --- |
| `/` | EYD 在启动时将未列入保留清单的内容移到 `/oldroot` |
| `/nix` | 保留 Nix store、系统代际和数据库 |
| `/home` | 保留完整用户目录，包括应用资料和个人文件 |
| `/persist` | 保留登录密码哈希及旧版持久化数据 |
| `/boot` | EFI 系统分区，保留引导文件 |

安装后可用 `cat /sys/fs/bcachefs/*/options/compression` 查看 Bcachefs 的写入压缩策略，用 `zramctl` 查看交换空间算法。

机器 ID、SSH 主机密钥、网络设置、日志和容器状态由 [EYD 保留清单](../system/persistence.nix) 保留。密码哈希仍位于 `/persist/secrets/maxwell-password`。`retain = 0` 保留所有旧档，暂不自动删除 `/oldroot` 里的历史内容。

### Umbriel 与 Noctalia

Umbriel 使用 Wayland，以其上游起始文件为基础配置窗口布局和显示输出，并开启跟随应用装饰偏好的标题栏。Noctalia Greeter 默认进入 Umbriel。Ghostty、Zen 和 fcitx5 由 Umbriel 在会话环境发布后启动，NetBird 托盘通过 XDG 自启动。fcitx5 的桌面文件用 `Hidden=true` 覆盖丢弃自动生成的会话单元，原因见[问题 12](issues.md)。Noctalia 服务跟随 `umbriel-session.target`，与合成器同时发布显示变量。HyperColor 使用官方 NixOS 模块管理用户服务与设备权限。

| 项目 | 设置 |
| --- | --- |
| 快捷键 | `Super+Enter` 启动 Ghostty；`Super` 启动器；`Ctrl+Space` 切换 US 与 Rime |
| 布局 | `scrolling`，默认宽度比例 `0.7`，预设 `[0.5, 0.7, 0.9]`，窗口间距 `8px`，边框 `0px`，四侧外边距以 `-8` 抵消 |
| 显示输出 | 台式机 Philips 32M2N8900X 使用 `3840x2160@240`、全屏 VRR、HDR、EDID 色彩配置和 sRGB SDR；笔记本 `eDP-1` 为 `1920x1200@120`，使用 EDID 色彩配置 |
| 状态栏 | 顶部、智能隐藏、不占位，开启接触阴影。控制中心在最右侧 |
| Dock | 右侧、智能隐藏、不占位 |
| 主题与透明度 | 壁纸取色，自动切换主题，深色使用纯黑，面板使用玻璃效果，背景不透明度 0.8 |
| 闲置 | 15 分钟锁屏，20 分钟熄屏，25 分钟锁定并挂起 |
| 壁纸 | 启动过渡动画；图片每 15 分钟随机轮换并递归读取目录 |
| 小组件 | 桌面与锁屏小组件均关闭。位置字段是固定像素坐标，不随分辨率换算 |
| Luciole | Umbriel 的文件选择器，也是目录和回收站的默认应用。浏览器和选择器均开启预览，缩略图策略为 `local` |

插件只启用 Noctalia 官方 Git 源并跟随官方更新。当前启用的插件与对应运行时见 [`noctalia/plugins.nix`](../noctalia/plugins.nix)，录屏使用 GPU 编码。

Translator 可从启动器运行 `/tr`，Bitwarden 需要登录，深度壁纸需要模型。Video Wallpaper 支持 MOV、MP4、MKV、WebM 和 GIF。

## 网络与端口

NetworkManager 使用 iwd，DNS 由 systemd-resolved 管理。系统启用 BBR/FQ、OpenSSH 和 chrony。

| 服务 | 监听或用途 |
| --- | --- |
| Scrutiny | `127.0.0.1:8082`，使用 InfluxDB 保存 SMART 监测数据 |
| Decky Store Proxy | `127.0.0.1:8737/plugins`。Steam CEF 调试保留本机 `8080` 端口 |
| InfluxDB | `127.0.0.1:8086` |
| OpenSSH | 默认 `22/tcp`，由模块配置防火墙 |
| sing-box | systemd 开机启动。TUN、代理与分流按私有 airport 仓库的 Linux 配置运行，分组选用、健康检查地址和规则集都在该配置文件内 |
| NetBird | 后台由 systemd 开机启动，托盘由 Home Manager 随图形会话启动 |

NetBird 开启 DNS、IPv6、客户端和服务端路由，按需连接关闭。内置 SSH 开启 JWT 验证、root、SFTP 和双向端口转发，访问权限及公网出口由管理后台分配。首次连接需要登录。NixOS 模块生成只读的 `50-nixos.json`，服务启动前将它合并到 NetBird 的可写运行配置中。

## 软件来源

软件包优先使用 nixpkgs 或上游 Flake。社区输入在 [`flake.nix`](../flake.nix) 声明，由 [`flake.lock`](../flake.lock) 锁定，通过 overlay 提供给 NixOS 和 Home Manager。外部模块也在 `flake.nix` 接入。

| 输入或来源 | 用途 |
| --- | --- |
| `nix-cachyos-kernel`、`umbriel` | 使用上游 overlays |
| Steamix、Jovian、Decky Store Proxy | Steamix 提供 Gaming Mode 模块与 overlay，Jovian 提供 Decky Loader 3.3.1，Decky Store Proxy 提供本机代理模块 |
| `llm-agents`、`mcp-servers-nix`、`multiverse` | 提供 `gascity`、`kitesurf`、`chrome-devtools-mcp`、`mvs` |
| `luciole`、`omnidiff`、`vibex` | overlay 提供同名包 |
| `delta`、`zen-browser` | 提供 `zed-delta` 和 Zen Beta 的 Home Manager 模块 |
| 官方发行包，固定哈希 | Material OSC、LAPSE 2.6.0 |
| Flake 锁定的上游源码 | JumpSkip 和 ArtCNN |
| OpenGrep | overlay 使用 [官方 v2.1.0 Linux 二进制](https://github.com/opengrep/opengrep/releases/tag/v2.1.0)，校验 SHA-256 |
| nix-flatpak | 安装 Kitab Reader 1.11.0、ibisOffice 0.8.9 和 Flectar Mail 0.1.0-alpha.7 的官方 bundle，均固定 SHA-256 |

Flatpak 配置了 Flathub Stable、Flathub Beta 和 GNOME Nightly，每周自动更新并清理闲置运行时。
