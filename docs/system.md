# 系统与网络

[返回 README](../README.md)

## 系统与桌面

本机使用 AMD Ryzen 与 RX 9070 XT，配置输出为 `maxwells-nixos`。显卡由[硬件模块](../system/hardware.nix)设置，显示输出由 [Umbriel 模块](../noctalia/umbriel.nix)设置。

NixOS 管理系统服务和硬件，Home Manager 管理用户环境。两者的 `stateVersion` 均为 `26.11`，用于确定数据兼容行为。

Home Manager 声明 XDG 用户目录，激活时补建缺失的目录，例如 `~/Downloads`，并用 `user-dirs.dirs` 标记位置。Fresh、Zed、Herdr、Codex、Pi 和 Tabularis 的设置文件由 Nix 生成，并以只读文件链接到 Nix store。持久修改写回对应模块。

| 范围 | 当前配置 |
| --- | --- |
| 主机名称 | 显示名称为 `Maxwell's NixOS`，网络主机名为 `maxwells-nixos` |
| Nix | 桌面和安装镜像使用 Determinate Nix 官方 NixOS 模块。桌面启用 `pipe-operators`、`auto-allocate-uids` 和 `cgroups`。启用 `nix-ld`、XDG 基础目录、HTTP/2 和 HTTP/3。下载重试 10 次，连接超时 60 秒，停滞 300 秒后重试，构建失败后继续其余任务 |
| Store 与缓存 | 每周清理超过 30 天的旧内容，随机延迟最多 1 小时，每周优化 store。Nix daemon 通过 `system/nix.nix` 配置 Lantian、nix-community 和 Numtide 缓存并校验签名 |
| 启动 | [CachyOS 内核](#内核)，`systemd-boot` 保留最多 10 代，开机清理临时目录 |
| 磁盘 | Disko 创建 Bcachefs，四个子卷共用全文件系统 `zstd:1` 策略，每月 scrub。UEFI 启动分区为 FAT32 |
| 内存 | [内存模块](../system/memory.nix)启用 zram 和 systemd-oomd，沿用 nixpkgs 的 50% 内存和 `zstd` 默认值 |
| 启动压缩 | 系统和安装镜像的 initrd 使用 nixpkgs 默认 Zstd，安装镜像的 SquashFS 使用默认 Zstd 19 级 |
| 系统服务 | PipeWire、GVFS、GNOME Keyring、fwupd、rtkit、nftables 和 run0。fwupd 随原生定时器刷新固件数据库。journald 持久化，最多 1 GiB，保留 30 天 |
| 输入法与字体 | Fcitx5 + Rime Ice。词库更新后若未生效，在 Fcitx5 中选择「重新部署」。[`system/fonts.nix`](../system/fonts.nix) 管理字体、回退和 Fontconfig。Google Sans Flex 来自 nixpkgs，自建字体按提交或发行版取源并校验哈希 |
| 硬件与虚拟化 | 使用 AMDGPU initrd/OpenCL 和 `ddcutil`，启用 HyperColor、libva-utils、Mesa demos、nvtop、pciutils 和 Vulkan 工具。Podman、containerd、buildkit、cloud-hypervisor 和 gVisor |

CPU 功耗策略由 system76-power 管理，GPU 功耗由 LACT 管理，机箱和 CPU 散热风扇由 CoolerControl 管理。工具适用范围见 [应用清单](apps.md#功耗管理)。

### 根目录与持久化

| 位置 | 重启行为 |
| --- | --- |
| `/` | EYD 在启动时将未列入保留清单的内容移到 `/oldroot` |
| `/nix` | 保留 Nix store、系统代际和数据库 |
| `/home` | 保留完整用户目录，包括应用资料和个人文件 |
| `/persist` | 保留登录密码哈希及旧版持久化数据 |
| `/boot` | EFI 系统分区，保留引导文件 |

安装后可用 `cat /sys/fs/bcachefs/*/options/compression` 查看 Bcachefs 的写入压缩策略，用 `zramctl` 查看交换空间算法。

机器 ID、SSH 主机密钥、网络设置、指纹模板、日志和容器状态由 [EYD 保留清单](../system/persistence.nix) 保留。密码哈希仍位于 `/persist/secrets/maxwell-password`。`retain = 0` 保留所有旧档，暂不自动删除 `/oldroot` 里的历史内容。

### Umbriel 与 Noctalia

Umbriel 使用 Wayland，并统一管理会话自启动。桌面应用和托盘写进 `general.autostart`，由 Umbriel 发布显示变量并上报就绪后拉起，XDG 自启动生成器已关闭。需要重启策略或就绪通知的会话服务（Noctalia、Ringboard 监听器、HyperColor）写成用户服务，绑定 `umbriel-session.target`。Ringboard 服务端随 systemd 用户的 `default.target` 启动。分类规则见[规范](nix-style.md#自启动)，故障与复核方法见[图形会话启动](issues.md#图形会话启动)。

| 项目 | 设置 |
| --- | --- |
| 快捷键 | 恢复 Umbriel 的完整起始键位。`Super+Enter` 启动 Ghostty，`Super` 打开启动器，`Super+Q` 关闭窗口，`Super+数字` 切换工作区，`Ctrl+Space` 切换 US 与 Rime |
| 布局 | `scrolling`，默认宽度比例 `0.7`，预设 `[0.5, 0.7, 0.9]`，窗口间距 `8px`，边框 `0px`，四侧外边距以 `-8` 抵消 |
| 显示输出 | 台式机 Philips 32M2N8900X 使用 `3840x2160@240`、全屏 VRR、HDR、EDID 色彩配置和 sRGB SDR |
| 状态栏 | 顶部、智能隐藏、不占位，开启接触阴影。控制中心在最右侧 |
| Dock | 右侧、智能隐藏、不占位 |
| 主题与透明度 | 壁纸取色，自动切换主题，深色使用纯黑，面板使用玻璃效果，背景不透明度 0.8 |
| 闲置 | 15 分钟锁屏，20 分钟熄屏，25 分钟锁定并挂起 |
| 壁纸 | 启动时播放过渡动画，图片每 15 分钟随机轮换并递归读取目录 |
| 小组件 | 桌面与锁屏小组件均关闭。激活时清除 Noctalia 已保存的这两类小组件设置 |
| Luciole | Umbriel 的文件选择器，也是目录和回收站的默认应用。浏览器和选择器均开启预览，缩略图策略为 `local` |

[Umbriel 模块](../noctalia/umbriel.nix)通过原生 `include.files` 加载锁定版本的起始配置，并在同一份声明中覆盖本机的显示输出、布局、外观、自启动和 Ghostty 快捷键。

Noctalia Greeter 和锁屏均启用指纹认证。首次使用时运行 `run0 fprintd-enroll maxwell` 录入指纹。

插件只启用 Noctalia 官方 Git 源并跟随官方更新。当前启用的插件与对应运行时见 [`noctalia/plugins.nix`](../noctalia/plugins.nix)，录屏使用 GPU 编码。

Translator 可从启动器运行 `/tr`，Bitwarden 需要登录，深度壁纸需要模型。Video Wallpaper 支持 MOV、MP4、MKV、WebM 和 GIF。

## 内核

[内核模块](../system/kernel.nix)沿用锁定的 `nix-cachyos-kernel`，设置 Clang/LLD ThinLTO、`-O2`、KCFI、1000 Hz、动态抢占、`NO_HZ_FULL`、`scx_lavd`、BBRv3 和 AMD P-State EPP。[网络模块](../system/network.nix)保留 BBR 和 FQ 的运行时设置。桌面默认不隔离 CPU。

MGLRU 默认开启。DAMON、DAMON_RECLAIM、DAMON_LRU_SORT 和 zram 多压缩保留编译支持，启动时不启用后台监控、回收、排序或二次压缩。关闭 KSM、KFENCE 和自动 NUMA 迁移，透明大页沿用 `madvise`。Bcachefs 写入保留 Zstd。

其余能力沿用 CachyOS 和 nixpkgs 的基础配置，包括 PSI、SLUB、mTHP、Per-VMA Locking、io_uring、NVMe multipath、PCIe ASPM、XDP、MPTCP、WireGuard、kTLS、Landlock、BPF LSM、IOMMU 和 TPM。FineIBT 取决于 KCFI、内核 IBT 和硬件支持。NVMe 队列调度器和网卡卸载使用驱动默认值。

锁定版本的 pahole 1.32 缺少 Rust 与 ThinLTO 共用所需的 BTF 支持。处理器使用通用目标，本机配置尚未采用 `znver5`、分布式 ThinLTO、AutoFDO 或 Propeller。Lockdown 加入 LSM 初始化顺序，Secure Boot 需另外配置签名与密钥注册。 [上游自定义选项](https://github.com/xddxdd/nix-cachyos-kernel/blob/6ee6809bdeb4bd0d6692c2f5cbb33f4846528edf/docs/customize.md)

## 网络与端口

NetworkManager 使用 iwd，DNS 由 systemd-resolved 管理。系统启用 BBR/FQ、OpenSSH 和 chrony。

| 服务 | 监听或用途 |
| --- | --- |
| Scrutiny | `127.0.0.1:8082`，使用 InfluxDB 保存 SMART 监测数据 |
| Decky Store Proxy | `127.0.0.1:8737/plugins`。Steam CEF 调试保留本机 `8080` 端口 |
| InfluxDB | `127.0.0.1:8086` |
| OpenSSH | 默认 `22/tcp`，由模块配置防火墙 |
| sing-box | systemd 开机启动。读取私有 airport 仓库的 Linux 配置 |
| NetBird | 后台由 systemd 开机启动，托盘由 Umbriel 会话自启动 |

NetBird 开启 DNS、IPv6、客户端和服务端路由，按需连接关闭。内置 SSH 开启 JWT 验证、root、SFTP 和双向端口转发，访问权限及公网出口由管理后台分配。首次连接从托盘点击「连接」，认证页在 Zen 打开。NixOS 模块生成只读的 `50-nixos.json`，服务启动前将它合并到 NetBird 的可写运行配置中。

## 软件来源

软件包优先使用 nixpkgs 或上游 Flake。社区输入在 [`flake.nix`](../flake.nix) 声明，由 [`flake.lock`](../flake.lock) 锁定，通过 overlay 提供给 NixOS 和 Home Manager。外部模块也在 `flake.nix` 接入。

| 输入或来源 | 用途 |
| --- | --- |
| `nix-cachyos-kernel`、`umbriel` | 使用上游 overlays |
| Steamix、Jovian、Decky Store Proxy | Steamix 提供 Gaming Mode 模块与 overlay，Jovian 提供 Decky Loader 3.3.1，Decky Store Proxy 提供本机代理模块 |
| `llm-agents`、`mcp-servers-nix`、`multiverse` | 提供 `pi`、`agent-browser`、`gascity`、`kitesurf`、`chrome-devtools-mcp`、`mvs` |
| `irlume` | 导入官方 NixOS 模块，启用状态和密钥环限制见[软件取舍](apps.md#软件取舍) |
| `luciole`、`omnidiff`、`vibex` | overlay 提供同名包 |
| `delta`、`zen-browser` | 提供 `zed-delta` 和 Zen Beta 的 Home Manager 模块 |
| 官方发行包，固定哈希 | [LAPSE](../overlays.nix) 使用 musl 发布二进制，安装时设置 ELF 加载器和库路径。nixpkgs 提供软件包后改用 |
| 官方 Flake | CleanSys、Material OSC、Open PDF Studio |
| Flake 锁定的上游源码 | JumpSkip 和 ArtCNN |
| nix-flatpak | 安装 Kitab Reader 1.11.0、ibisOffice 0.8.9 和 Flectar Mail 0.1.0-alpha.7 的官方 bundle，均固定 SHA-256 |

Flatpak 配置了 Flathub Stable、Flathub Beta 和 GNOME Nightly，每周自动更新并清理闲置运行时。
