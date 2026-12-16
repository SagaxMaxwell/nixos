# 系统与网络

[返回 README](../README.md)

## 系统与桌面

本机使用 AMD Ryzen 9 9950X3D 与 RX 9070 XT，配置输出为 `maxwells-nixos`。显卡由[硬件模块](../system/hardware.nix)设置，显示输出由 [Umbriel 模块](../noctalia/umbriel.nix)设置。

NixOS 管理系统服务和硬件，Home Manager 管理用户环境。两者的 `stateVersion` 均为 `26.11`，用于确定数据兼容行为。

Home Manager 声明 XDG 用户目录，激活时补建缺失的目录，例如 `~/Downloads`，并用 `user-dirs.dirs` 标记位置。Fresh、Zed、Herdr、Codex、Pi 和 Tabularis 的设置文件由 Nix 生成，并以只读文件链接到 Nix store。持久修改写回对应模块。

| 范围         | 当前配置                                                                                                                                                                                                                                   |
| ------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| 主机名称     | 显示名称为 `Maxwell's NixOS`，网络主机名为 `maxwells-nixos`                                                                                                                                                                                |
| Nix          | 桌面和安装镜像使用 Determinate Nix 官方 NixOS 模块。桌面启用 `pipe-operators`、`auto-allocate-uids` 和 `cgroups`。启用 `nix-ld`、XDG 基础目录、HTTP/2 和 HTTP/3。下载重试 10 次，连接超时 60 秒，停滞 300 秒后重试，构建失败后继续其余任务 |
| Store 与缓存 | 每周清理超过 30 天的旧内容，随机延迟最多 1 小时，每周优化 store。Nix daemon 通过 `system/nix.nix` 配置 Lantian、nix-community 和 Numtide 缓存并校验签名                                                                                    |
| 启动         | [CachyOS 内核](#内核)，`systemd-boot` 保留最多 10 代，开机清理临时目录                                                                                                                                                                     |
| 磁盘         | 本机数据分区统一使用 Bcachefs，四个系统挂载点使用子卷，采用 `zstd:1`，每月 scrub。桌面与安装镜像均关闭 Btrfs 文件系统支持。UEFI 启动分区为 FAT32                                                                                                                                               |
| 内存         | [内存模块](../system/memory.nix)启用 zram 和 systemd-oomd，沿用 nixpkgs 的 50% 内存和 `zstd` 默认值                                                                                                                                        |
| 启动压缩     | 系统和安装镜像的 initrd 使用 nixpkgs 默认 Zstd，安装镜像的 SquashFS 使用默认 Zstd 19 级                                                                                                                                                    |
| 系统服务     | PipeWire、GVFS、GNOME Keyring、fwupd、rtkit、nftables 和 run0。fwupd 随原生定时器刷新固件数据库。journald 持久化，最多 1 GiB，保留 30 天                                                                                                   |
| 输入法与字体 | Fcitx5 + Rime Ice。词库更新后若未生效，在 Fcitx5 中选择「重新部署」。[`system/fonts.nix`](../system/fonts.nix) 管理字体、回退和 Fontconfig。Google Sans Flex 来自 nixpkgs，自建字体按提交或发行版取源并校验哈希                            |
| 硬件与虚拟化 | 使用 AMDGPU initrd/OpenCL 和 `ddcutil`，启用 HyperColor、libva-utils、Mesa demos、nvtop、pciutils 和 Vulkan 工具。Podman、containerd、buildkit、cloud-hypervisor 和 gVisor                                                                 |

CPU 功耗策略由 system76-power 管理，GPU 功耗由 LACT 管理，机箱和 CPU 散热风扇由 CoolerControl 管理。工具适用范围见 [应用清单](apps.md#功耗管理)。

### 根目录与持久化

| 位置       | 重启行为                                          |
| ---------- | ------------------------------------------------- |
| `/`        | EYD 在启动时将未列入保留清单的内容移到 `/oldroot` |
| `/nix`     | 保留 Nix store、系统代际和数据库                  |
| `/home`    | 保留完整用户目录，包括应用资料和个人文件          |
| `/persist` | 保留登录密码哈希、Tribuchet 凭据及旧版持久化数据                  |
| `/boot`    | EFI 系统分区，保留引导文件                        |

安装后可用 `cat /sys/fs/bcachefs/*/options/compression` 查看 Bcachefs 的写入压缩策略，用 `zramctl` 查看交换空间算法。

机器 ID、SSH 主机密钥、网络设置、日志和容器状态由 [EYD 保留清单](../system/persistence.nix) 保留。密码哈希仍位于 `/persist/secrets/maxwell-password`。`retain = 0` 保留所有旧档，暂不自动删除 `/oldroot` 里的历史内容。

### Umbriel 与 Noctalia

Umbriel 使用 Wayland，并统一管理会话自启动。桌面应用和托盘写进 `general.autostart`，由 Umbriel 发布显示变量并上报就绪后拉起，XDG 自启动生成器已关闭。需要重启策略或就绪通知的会话服务（Noctalia、Ringboard 监听器、HyperColor）写成用户服务，绑定 `umbriel-session.target`。Ringboard 服务端随 systemd 用户的 `default.target` 启动。分类规则见[规范](nix-style.md#自启动)，故障与复核方法见[图形会话启动](issues.md#图形会话启动)。

| 项目         | 设置                                                                                                                                                   |
| ------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------ |
| 快捷键       | 恢复 Umbriel 的完整起始键位。`Super+Enter` 启动 Ghostty，`Super` 打开启动器，`Super+Q` 关闭窗口，`Super+数字` 切换工作区，`Ctrl+Space` 切换 US 与 Rime |
| 布局         | `scrolling`，默认宽度比例 `0.7`，预设 `[0.5, 0.7, 0.9]`，窗口间距 `8px`，边框 `0px`，四侧外边距以 `-8` 抵消                                            |
| 显示输出     | 台式机 Philips 32M2N8900X 使用 `3840x2160@240`、全屏 VRR、HDR、EDID 色彩配置和 sRGB SDR                                                                |
| 状态栏       | 顶部、智能隐藏、不占位，开启接触阴影。控制中心在最右侧                                                                                                 |
| Dock         | 右侧、智能隐藏、不占位                                                                                                                                 |
| 主题与透明度 | 壁纸取色，自动切换主题，深色使用纯黑，面板使用玻璃效果，背景不透明度 0.8                                                                               |
| 登录与锁屏   | Noctalia Greeter 和锁屏使用密码                                                                                                                         |
| 闲置         | 15 分钟锁屏，20 分钟熄屏，25 分钟锁定并挂起                                                                                                            |
| 壁纸         | 启动时播放过渡动画，图片每 15 分钟随机轮换并递归读取目录                                                                                               |
| 小组件       | 桌面与锁屏小组件均关闭。激活时清除 Noctalia 已保存的这两类小组件设置                                                                                   |
| Luciole      | Umbriel 的文件选择器，也是目录和回收站的默认应用。浏览器和选择器均开启预览，缩略图策略为 `local`                                                       |

[Umbriel 模块](../noctalia/umbriel.nix)通过原生 `include.files` 加载锁定版本的起始配置，并在同一份声明中覆盖本机的显示输出、布局、外观、自启动和 Ghostty 快捷键。

插件只启用 Noctalia 官方 Git 源并跟随官方更新。当前启用的插件与对应运行时见 [`noctalia/plugins.nix`](../noctalia/plugins.nix)，录屏使用 GPU 编码。

Translator 可从启动器运行 `/tr`，Bitwarden 需要登录，深度壁纸需要模型。Video Wallpaper 支持 MOV、MP4、MKV、WebM 和 GIF。

## 内核

系统软件和 CachyOS 内核都采用 x86-64-v4 目标。系统软件使用 `gcc.arch = "x86-64-v4"`，调优为 `generic`。内核使用 flake 的 `x86_64-v4` 预设、Clang/LLD ThinLTO 和 `-O2`。专用目标会减少通用二进制缓存命中，单包构建失败时按[架构降级](nix-style.md#构建架构降级)处理。 [内核模块](../system/kernel.nix) · [上游选项](https://github.com/xddxdd/nix-cachyos-kernel/blob/6ee6809bdeb4bd0d6692c2f5cbb33f4846528edf/docs/customize.md)

| 范围 | 配置 |
| --- | --- |
| 调度 | SCX Loader 启动 `scx_lavd`，保留 EEVDF。启用动态抢占、完整抢占及 1000 Hz，编译支持 `NO_HZ_FULL`，开机不隔离 CPU |
| 内存 | MGLRU 默认开启，64 KiB 匿名 mTHP 按 `madvise` 启用，2 MiB 页继承全局策略。关闭 KSM、KFENCE 和自动 NUMA 平衡。DAMON 及回收、排序保留编译支持，默认不运行 |
| I/O 与网络 | NVMe 整盘采用 `none`，Btrfs 在桌面内核中禁用。网络启用 BBRv3、FQ 和 MPTCP |
| 安全 | 启用 KCFI，初始化 Lockdown、Landlock 和 BPF LSM。FineIBT 与 Shadow Stack 取决于 CPU 能力，Secure Boot 仍需签名和密钥注册 |

优先保留 ThinLTO。锁定工具链的 pahole 1.32 缺少与 Rust 共用所需的 BTF 支持，因此当前关闭 Rust for Linux。分布式 ThinLTO 与 Propeller 暂无 flake 原生入口，AutoFDO 需要匹配的采样文件。

### CPU 与设备电源

- 启用 AMD 微码和 AMD P-State Active（CPPC、EPP、Preferred Core）。编译支持 CPUFreq、CPUIdle、ACPI Idle 和 AMD 3D V-Cache Optimizer。X3D 驱动依赖固件，CCD 调度由 `scx_lavd` 决定。CPU 能耗由支持 AMD 的 `intel_rapl_msr` 提供。 [RAPL 驱动源码](https://github.com/CachyOS/linux/blob/cachyos-7.3.8-1/drivers/powercap/intel_rapl_msr.c)
- PCIe ASPM 使用 `powersupersave`，NVMe APST 延迟上限为 100 ms，USB 自动挂起延时为 2 秒。AMDGPU DPM 已声明启用，Runtime PM 和 D3 由各设备驱动管理。
- Precision Boost、C-State、PBO、Curve Optimizer 和功耗电流限制沿用 UEFI 策略。桌面档位由 system76-power 管理。 [功耗管理](apps.md#功耗管理)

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
| Tribuchet | 本机运行 hub 和 worker，`7437/tcp` 仅在 NetBird 接口放行。worker 使用 mTLS。见[部署步骤](maintenance.md#tribuchet) |

NetBird 开启 DNS、IPv6、客户端和服务端路由，按需连接关闭。内置 SSH 开启 JWT 验证、root、SFTP 和双向端口转发，访问权限及公网出口由管理后台分配。首次连接从托盘点击「连接」，认证页在 Zen 打开。NixOS 模块生成只读的 `50-nixos.json`，服务启动前将它合并到 NetBird 的可写运行配置中。

## 软件来源

软件包优先使用 nixpkgs 或上游 Flake。社区输入在 [`flake.nix`](../flake.nix) 声明，由 [`flake.lock`](../flake.lock) 锁定，通过 overlay 提供给 NixOS 和 Home Manager。外部模块也在 `flake.nix` 接入。

| 输入或来源 | 用途 |
| --- | --- |
| `nix-cachyos-kernel`、`umbriel` | 使用上游 overlays |
| `tribuchet` | 提供上游 NixOS 模块和命令行工具 |
| Steamix、Jovian、Decky Store Proxy | Steamix 提供 Gaming Mode 模块与 overlay，Jovian 提供 Decky Loader 3.3.1，Decky Store Proxy 提供本机代理模块 |
| `llm-agents`、`mcp-servers-nix`、`multiverse` | 提供 `pi`、`agent-browser`、`gascity`、`kitesurf`、`chrome-devtools-mcp`、`mvs` |
| `luciole`、`omnidiff`、`vibex` | overlay 提供同名包 |
| `delta`、`zen-browser` | 提供 `zed-delta` 和 Zen Beta 的 Home Manager 模块 |
| 官方发行包，固定哈希 | [LAPSE](../overlays.nix) 使用 musl 发布二进制，安装时设置 ELF 加载器和库路径。nixpkgs 提供软件包后改用 |
| 官方 Flake | CleanSys、Material OSC、Open PDF Studio |
| Flake 锁定的上游源码 | JumpSkip 和 ArtCNN |
| nix-flatpak | 安装 Kitab Reader 1.11.0、ibisOffice 0.8.9 和 Flectar Mail 0.1.0-alpha.7 的官方 bundle，均固定 SHA-256 |

Flatpak 配置了 Flathub Stable、Flathub Beta 和 GNOME Nightly，每周自动更新并清理闲置运行时。
