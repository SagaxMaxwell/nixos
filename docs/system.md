# 系统与网络

[返回 README](../README.md)

## 系统与桌面

本机使用 AMD Ryzen 9 9950X3D 与 RX 9070 XT，配置输出为
`maxwells-nixos`。显卡由[图形模块](../system/graphics.nix)设置，[游戏锐化](apps.md#amd-图像锐化)
按游戏启用。显示输出由 [Umbriel 模块](../desktop/umbriel.nix)设置。

NixOS 管理系统服务和硬件，Home Manager 管理用户环境。两者的 `stateVersion` 均为
`26.11`，用于确定数据兼容行为。

Home Manager 声明 XDG 用户目录，激活时补建缺失的目录，并写入
`user-dirs.dirs`。Mitos、Fresh、Zed、Herdr、Codex 和 Pi 的声明式设置由 Nix
生成。Tabularis 的主题偏好合并到应用的可写配置。

Antigravity CLI 通过 Home Manager 将 Mitos 和共享 MCP 设置合并到可写配置。
模型、工作区和账号偏好由应用保存。[Agent 模块](../apps/agents.nix)

  | 范围         | 当前配置                                                                                                                                                                                                        |
  | ------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
  | 主机名称     | 显示名称为 `Maxwell's NixOS`，网络主机名为 `maxwells-nixos`                                                                                                                                                     |
  | Nix          | 桌面和安装镜像使用 Determinate Nix。桌面启用管道运算符、nix-ld、XDG 基础目录和 HTTP/2、HTTP/3。下载与并发参数见 [Nix 模块](../system/nix.nix)                                        |
  | Store 与缓存 | 每周删除超过 30 天的旧代际并回收无引用的路径，随机延迟最多 1 小时，周三 03:15 优化 store。Nix daemon 通过 `system/nix.nix` 配置 Lantian、nix-community 和 Numtide 缓存并校验签名                                                         |
  | 启动         | [CachyOS 内核](#内核)，`systemd-boot` 保留最多 10 代，开机清理临时目录                                                                                                                                          |
  | 磁盘         | 本机数据分区统一使用 Bcachefs，四个系统挂载点使用子卷，采用 `zstd:1`，每月 scrub。桌面与安装镜像均关闭 Btrfs 文件系统支持。UEFI 启动分区为 FAT32                                                                |
  | 内存         | [内存模块](../system/memory.nix)启用 zram 和 systemd-oomd，沿用 nixpkgs 的 50% 内存和 `zstd` 默认值                                                                                                             |
  | 启动压缩     | 系统和安装镜像的 initrd 使用 nixpkgs 默认 Zstd，安装镜像的 SquashFS 使用默认 Zstd 19 级                                                                                                                         |
  | 系统服务     | PipeWire、GVFS、GNOME Keyring、fwupd、rtkit、nftables 和 run0。fwupd 随原生定时器刷新固件数据库。journald 持久化，最多 1 GiB，保留 30 天                                                                        |
  | 输入法与字体 | Fcitx5 + Rime Ice。词库更新后若未生效，在 Fcitx5 中选择「重新部署」。[`system/fonts.nix`](../system/fonts.nix) 管理字体、回退和 Fontconfig。Google Sans Flex 来自 nixpkgs，额外字体按文件或发行归档取源并校验哈希 |
  | 硬件与虚拟化 | 使用 AMDGPU initrd/OpenCL 和 `ddcutil`，启用 HyperColor、libva-utils、Mesa demos、nvtop、pciutils 和 Vulkan 工具。Podman、containerd、buildkit、cloud-hypervisor 和 gVisor                                      |

桌面的 `sudo` 命令由 [run0 的兼容入口](../system/users.nix)提供。
`auto-allocate-uids` 和 `cgroups` 仅列入 Nix 实验特性，本仓库未显式开启
`auto-allocate-uids` 和 `use-cgroups` 两项运行设置。

CPU 功耗策略由 system76-power 管理，GPU 功耗由 LACT 管理，机箱和 CPU 散热风扇由
CoolerControl 管理。工具适用范围见 [应用清单](apps.md#功耗管理)。

### 根目录与持久化

  | 位置       | 重启行为                                          |
  | ---------- | ------------------------------------------------- |
  | `/`        | EYD 在启动时将未列入保留清单的内容移到 `/oldroot` |
  | `/nix`     | 保留 Nix store、系统代际和数据库                  |
  | `/home`    | 保留完整用户目录，包括应用资料和个人文件          |
  | `/persist` | 保留登录密码哈希、Tribuchet 凭据及旧版持久化数据  |
  | `/boot`    | EFI 系统分区，保留引导文件                        |

安装后可用 `cat /sys/fs/bcachefs/*/options/compression` 查看 Bcachefs
的写入压缩策略，用 `zramctl` 查看交换空间算法。

网络设置、日志、容器状态、`/etc/ssh`、InfluxDB 的 `/var/lib/influxdb2` 和 Scrutiny 的真实状态目录
`/var/lib/private/scrutiny` 见 [EYD
保留清单](../system/persistence.nix)。密码哈希位于
`/persist/secrets/maxwell-password`。`retain = 0` 保留 `/oldroot` 中的全部旧档。

启用 Decky Loader 时，EYD 按 Steamix 的 `stateDir` 保留插件、设置和数据。
Tribuchet 只跨重启复用 Hub 与 Worker 的分块缓存，分别位于
`/var/cache/tribuchet/chunks` 和 `/var/lib/private/tribuchet/worker/chunks`。
Worker 使用 `DynamicUser`，因此保留实际目录。临时构建和 Agent 工作目录仍随旧根归档。

EYD 负责重启后保留状态。需要取回误删文件时，查看
[Vykar 本地备份](maintenance.md#vykar-本地备份)的覆盖范围和恢复步骤。

### Umbriel 与 Noctalia

Umbriel 提供 Wayland 会话，Noctalia 提供桌面面板和锁屏。
启动顺序见[会话启动](#会话启动)，故障与复核方法见[图形会话启动](issues.md#图形会话启动)。

  | 项目         | 设置                                                                                                                                                                                          |
  | ------------ | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
  | 快捷键       | 继承 Umbriel 起始键位。`Super+Enter` 启动 Ghostty，`Super` 打开启动器，`Super+Q` 关闭窗口，`Super+数字` 切换工作区，`Ctrl+Space` 切换 US 与 Rime                                              |
  | 布局         | `scrolling`，默认宽度比例 `0.7`，预设 `[0.5, 0.7, 0.9]`，窗口间距 `8px`，边框 `0px`，四侧外边距以 `-8` 抵消                                                                                   |
  | 显示输出     | 台式机 Philips 32M2N8900X 使用 `3840x2160@240`、全屏 VRR、HDR、EDID 色彩配置和 sRGB SDR                                                                                                       |
  | 状态栏       | 顶部、智能隐藏、不占位，开启接触阴影。时钟居中，控制中心在最右侧。支持 `peek` 的组件悬停展开，托盘悬停显示图标。 [Noctalia Peek](https://docs.noctalia.dev/noctalia/v5.8.0/bar/widgets/#peek) |
  | Dock         | 右侧、智能隐藏、不占位                                                                                                                                                                        |
  | 主题与透明度 | 壁纸取色，自动切换主题，深色使用纯黑，面板使用玻璃效果，背景不透明度 0.8                                                                                                                      |
  | 登录与锁屏   | Noctalia Greeter 和锁屏使用密码                                                                                                                                                               |
  | 闲置         | 15 分钟锁屏，20 分钟熄屏，25 分钟锁定并挂起                                                                                                                                                   |
  | 壁纸         | 启动时播放过渡动画，图片每 15 分钟随机轮换并递归读取目录                                                                                                                                      |
  | 小组件       | 桌面与锁屏小组件均关闭。激活时清除 Noctalia 已保存的这两类小组件设置                                                                                                                          |
  | Luciole      | Umbriel 的文件选择器，也是目录和回收站的默认应用。浏览器和选择器均开启预览，缩略图策略为 `local`                                                                                              |

[Umbriel 模块](../desktop/umbriel.nix)通过原生 `include.files`
加载锁定版本的起始配置，并在同一份声明中覆盖本机的显示输出、布局、外观、自启动和
Ghostty 快捷键。

插件只启用 Noctalia 官方 Git 源并跟随官方更新。当前启用的插件与对应运行时见
[`desktop/plugins.nix`](../desktop/plugins.nix)，录屏使用 GPU 编码。

Translator 可从启动器运行 `/tr`，Bitwarden 需要登录，深度壁纸需要模型。Video
Wallpaper 支持 MOV、MP4、MKV、WebM 和 GIF。

### 会话启动

Umbriel 会话按进程的生命周期选择入口。Ghostty、Zen、Fcitx5、Steam 和 NetBird
托盘随桌面启动。Noctalia、Ringboard 监听器和 HyperColor 随会话目标启动，
Ringboard 服务端随用户的 `default.target` 启动。

  | 类别           | 入口                                                   |
  | ---            | ---                                                    |
  | 桌面应用与托盘 | Umbriel `general.autostart`                            |
  | 会话后台服务   | `systemd.user.services`，绑定 `umbriel-session.target` |
  | 普通用户服务   | `systemd.user.services`，绑定 `default.target`         |
  | 系统服务       | NixOS 原生服务模块或 `systemd.services`                |

- 桌面应用的命令与参数按 shell 语法写入 `general.autostart`。关闭
  `xdg.autostart` 生成器，不用
  `xdg.autostart.entries`，不用应用自身的自启动字段，也不从包内桌面文件里取启动项。
- 会话服务同时声明 `wantedBy`、`after` 和 `partOf`，三者都指向
  `umbriel-session.target`。Umbriel 先发布显示变量，再通过 `Type=notify`
  上报就绪，之后才带起这些单元。
- 不要写 `after = [ "graphical-session.target" ]`，也不要用 `wants`、`wantedBy`
  或 `bindsTo`
  指向它。该目标先于合成器满足，指向它的单元会在显示环境就绪前运行。
- 需要重启策略、就绪通知或 `systemctl --user` 管理的进程才写成服务；能由 Umbriel
  直接拉起的程序不额外包一层服务。
- 上游模块把某项配置当作自启动处理时，用它的原生开关关掉，自己再按上面的类别声明。
- 修改会话配置后重新登录或重启，用 `journalctl --user -b`
  核对启动顺序和显示环境。

## 内核

系统软件沿用 Nixpkgs 默认编译目标。全局启用 x86-64-v3 或 v4
会降低二进制缓存命中率，重编代价过高，暂不配置。CachyOS 内核为 Ryzen 9 9950X3D
使用 `x86_64-v4`、Clang/LLD、`-O2` 和 Distributed ThinLTO。
[内核模块](../system/kernel.nix) · [CachyOS 打包配置](../system/cachyos.nix)

桌面使用 `nix-cachyos-kernel` 的 `linux-cachyos-latest`，启用 Rust 和 CFI。
`latest` 取自 `flake.lock` 锁定的上游提交，更新方法见[内核更新](maintenance.md#内核更新)。
安装镜像沿用 Nixpkgs 内核的 Rust 支持。
Bcachefs 外部模块和工具跟随主 Nixpkgs，不单独固定版本。

内核保留 IA32 兼容并安装 32 位图形库。少数程序依赖 32 位组件或本身是 32
位应用，例如 Steam 启动程序。x32 ABI 关闭。
[图形兼容配置](../system/graphics-tools.nix)

  | 范围       | 配置                                                                                                                                                    |
  | ---------- | ------------------------------------------------------------------------------------------------------------------------------------------------------- |
  | 调度       | SCX Loader 启动 `scx_lavd`，保留 EEVDF。启用动态抢占、完整抢占及 1000 Hz，编译支持 `NO_HZ_FULL`，开机不隔离 CPU                                         |
  | 内存       | MGLRU 默认开启，64 KiB 匿名 mTHP 按 `madvise` 启用，2 MiB 页继承全局策略。关闭 KSM、KFENCE 和自动 NUMA 平衡。DAMON 及回收、排序保留编译支持，默认不运行 |
  | I/O 与网络 | NVMe 整盘采用 `none`，Btrfs 在桌面内核中禁用。网络启用 BBRv3、FQ 和 MPTCP                                                                               |
  | 安全       | 启用 KCFI，初始化 Lockdown、Landlock 和 BPF LSM。FineIBT 与 Shadow Stack 取决于 CPU 能力，Secure Boot 仍需签名和密钥注册                                |

内核与模块均启用 BTF。CachyOS 内核使用独立的工具链覆盖，见
[pahole 临时修复](issues.md#pahole-132-与-rust-模块的-btf-生成)。
Propeller 暂无 Flake 原生入口，AutoFDO 需要匹配的采样文件。

### CPU 与设备电源

- 启用 AMD 微码和 AMD P-State Active（CPPC、EPP、Preferred Core）。编译支持
  CPUFreq、CPUIdle、ACPI Idle 和 AMD 3D V-Cache Optimizer。X3D 驱动依赖固件，CCD
  调度由 `scx_lavd` 决定。CPU 能耗由支持 AMD 的 `intel_rapl_msr` 提供。 [RAPL
  驱动源码](https://github.com/torvalds/linux/blob/master/drivers/powercap/intel_rapl_msr.c)
- PCIe ASPM 使用 `powersupersave`，NVMe APST 延迟上限为 100 ms，USB
  自动挂起延时为 2 秒。AMDGPU DPM 已声明启用，Runtime PM 和 D3
  由各设备驱动管理。
- Precision Boost、C-State、PBO、Curve Optimizer 和功耗电流限制沿用 UEFI
  策略。桌面档位由 system76-power 管理。 [功耗管理](apps.md#功耗管理)

## 音频处理

[PipeWire 模块](../system/audio.nix)保留硬件默认设备。按应用选择虚拟设备，
避免把处理过的信号再次送回同一条链。耳机和外放由用户切换。

| 设备 | 处理顺序 |
| --- | --- |
| Voice · Headphones | 麦克风 → HushMic DPDFNet → LSP 单声道压缩器 → 限幅器 |
| Voice · Speakers | 麦克风 → WebRTC 回声消除 → 同一套语音处理。参考信号取自默认输出的监听流 |
| Stereo · Limiter | 立体声输出 → LSP 双声道限幅器 → 默认输出 |

[HushMic 社区 Flake](https://github.com/crowquillx/hushmic-nix)提供 LADSPA 插件和模型，
无需启动托盘或单独的降噪服务。输入链使用 48 kHz，未锁定系统时钟。
回声消除关闭自带降噪，避免重复处理。压缩比 2:1，限制峰值约为 −1 dBFS。
未提供设备校准曲线，保留[SotF 取舍](apps.md#sotf-校准与原生-pipewire-音频图)。

## 网络与端口

NetworkManager 使用 iwd，DNS 由 systemd-resolved 管理。系统启用 BBR/FQ、OxSSH
和 chrony。

  | 服务              | 监听或用途                                                                                                                             |
  | ----------------- | ------------------------------------------------------------------------------------------------------------------                     |
  | Scrutiny          | `127.0.0.1:8082`，使用 InfluxDB 2 保存 SMART 监测数据                                                                                  |
  | Decky Store Proxy | `127.0.0.1:8737/plugins`。Steam CEF 调试保留本机 `8080` 端口                                                                           |
  | InfluxDB 2        | `127.0.0.1:8086`                                                                                                                       |
  | OxSSH             | 模块放行 `22/tcp`（SSHv2）和 `22/udp`（QUIC）。EYD 保留 `/etc/ssh` 和 `/var/lib/oxssh`。见[切换检查](maintenance.md#oxssh-远程登录) |
  | sing-box          | systemd 开机启动。按提交和哈希读取私有 airport 仓库的 Linux 配置，内核由 Nixpkgs 提供。见[更新配置](maintenance.md#更新-sing-box-配置) |
  | NetBird           | 后台由 systemd 开机启动，托盘由 Umbriel 会话自启动                                                                                     |
  | Tribuchet         | 基线仅在 NetBird 接口放行 `7437/tcp`。Hub 根据已连接的 Worker 动态配置构建器和提交并发。Worker 使用 mTLS。指标仅监听 `127.0.0.1:7438`。见[部署步骤](maintenance.md#tribuchet) |

NetBird 开启 DNS、IPv6、客户端和服务端路由，按需连接关闭。内置 SSH 开启 JWT
验证、root、SFTP
和双向端口转发，访问权限及公网出口由管理后台分配。首次连接从托盘点击「连接」，认证页在
Zen 打开。NixOS 模块生成只读的 `50-nixos.json`，服务启动前将它合并到 NetBird
的可写运行配置中。

## 软件来源

软件包来源按[NixOS 配置规范](nix-style.md#通用包来源)选择。外部 Flake 在 [`flake.nix`](../flake.nix)
声明，由 [`flake.lock`](../flake.lock) 锁定，通过 overlay 提供给 NixOS 和 Home
Manager。外部模块也在 `flake.nix` 接入。

  | 输入或来源                                    | 用途                                                                                                   |
  | --------------------------------------------- | ------------------------------------------------------------------------------------------------------ |
  | 社区 Flake | rust-overlay 提供用户工具链，不改变内核编译器。hushmic-nix 提供音频插件及模型 |
  | `nix-cachyos-kernel` | [内核专用包集](../system/cachyos.nix)使用该输入自己的 Nixpkgs 和上游 overlay |
  | `umbriel`、`steamix` | 主系统使用上游 overlay |
  | `nixpkgs-compat`                              | 提供 [devenv 和 MCP-NixOS 兼容包](issues.md#nixpkgs-兼容包)                                            |
  | `tribuchet`                                   | 提供上游 NixOS 模块和命令行工具                                                                        |
  | Steamix、Decky Store Proxy                    | Steamix 提供 Gaming Mode 和 Decky Loader，Decky Store Proxy 提供本机代理模块                           |
  | `llm-agents`、`mcp-servers-nix`、`multiverse` | 提供 `pi`、`agent-browser`、`gascity`、`kitesurf`、`chrome-devtools-mcp`、`mvs`                        |
  | `luciole`、`omnidiff`、`vibex`                | overlay 提供同名包                                                                                     |
  | `delta`、`zen-browser`                        | 提供 `zed-delta` 和 Zen Beta 的 Home Manager 模块                                                      |
  | 官方 Flake                                    | CleanSys、Material OSC、Mitos、Open PDF Studio、OxSSH、DNSGlobe、Shuck、Vykar                                        |
  | Flake 锁定的上游源码                          | JumpSkip 和 ArtCNN                                                                                     |
  | nix-flatpak                                   | 安装 Kitab Reader、ibisOffice 和 Flectar Mail 的官方 x86_64 bundle                                     |

Flatpak 配置了 Flathub Stable、Flathub Beta 和 GNOME Nightly，启用每周自动更新和
闲置运行时清理。三个官方 bundle 的版本由 Flake 输入固定，按[维护手册](maintenance.md#更新官方-flatpak-bundle)手动更新。
