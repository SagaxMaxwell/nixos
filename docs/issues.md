# 问题记录

[返回 README](../README.md)

默认跟进上游最新版。因故障临时固定提交或版本时，记录原因、固定值和解除条件。常规 Flake 锁文件及发行包校验值由配置维护。

| 编号 | 问题 | 当前状态 | 待验证 |
| --- | --- | --- | --- |
| 01 | OmniDiff：主 nixpkgs 的 Cargo hook 强制链接系统 Oniguruma，上游 Flake 缺少构建依赖 `pkg-config` | [v0.7.0 · `1bbad2446059`](https://github.com/ivankovic/omnidiff/releases/tag/v0.7.0) 在 Linux 上无覆盖可构建并运行，overlay 的 `pkg-config` 与 `oniguruma` 已移除。macOS 上无覆盖仍失败。已报[上游 #136](https://github.com/ivankovic/omnidiff/issues/136) | 上游补齐 macOS 构建依赖后，darwin 仓库同样移除覆盖 |
| 02 | Anytype Heart 0.51.7 链接失败。cgo 拒绝 `libtantivy_go.a` 中的 `.llvmbc` 段。 [上游问题 #595725](https://github.com/NixOS/nixpkgs/issues/595725) | 修复已合并。本机 Anytype 单独锁定到修复提交 `67821ab60ed4`。 [修复 PR #594545](https://github.com/NixOS/nixpkgs/pull/594545) | 主 nixpkgs 包含修复后，验证其最新 Anytype 可构建并启动，再移除独立输入。 |
| 03 | 远程主机曾在开机时将系统时间设为 2021 年，随后网络不可用。时间偏差过大时，sing-box 的 TLS 连接可能失败。 | sing-box 先于 Chrony 完成校时，随后同步成功。启动顺序沿用现有配置，RTC 或直连 NTP 异常时仍可能复发。 | 复发时核对开机初始 RTC、Chrony 的直连 NTP 源和 sing-box 的 TLS 日志。 |
| 04 | Noctalia 锁屏 | 远程机器从挂起恢复后，锁屏时钟偶尔消失，热加载可恢复。[上游 #5444](https://github.com/noctalia-dev/noctalia/issues/5444) | 更新后复测挂起与恢复 |
| 06 | Steam · 艾尔登法环 | 中文候选和大屏姓名框仍待定位 | 分别复测输入法候选窗和姓名框 |
| 08 | sing-box 私有配置读取 | `system/sing-box.nix` 用 `builtins.fetchurl` 取 GitHub 私有仓库里的 `airport-linux.json`。未认证请求返回 404，只有固定输出路径已在 store 时才能求值；远程主机改为读取本地文件，与仓库写法不一致 | 改用可认证的 Flake 输入或本地声明后，统一两台的读取方式，并在干净机器上复测首次构建 |
| 09 | NetBird · iPhone 出口 | 此前 iPhone 选 NixOS 为出口时，Safari 域名查询曾经失败，其他流量仍可能可用 | 用当前 NetBird 和 sing-box 配置复测出口 DNS 与转发 |
| 10 | OpenGrep 2.1.0 的源码 Flake 在纯求值时报 `opam-nix` Git 依赖没有明确的提交 SHA。 | 暂用同版本的 [官方 Linux x86_64 发布文件](https://github.com/opengrep/opengrep/releases/tag/v2.1.0)，由 overlay 校验 SHA-256 并安装。 | 最新源码 Flake 能纯求值、构建并运行后，移除固定发行文件的包装。 |
| 11 | 旧根卷重置流程曾出现 Bcachefs `EBUSY` 和子卷删除阻塞 | 已改用 EYD 移动根卷文件，停用旧的子卷删除脚本。删除调用栈与 [上游 #1041](https://github.com/koverstreet/bcachefs-tools/issues/1041) 一致，见 [PR #724](https://github.com/koverstreet/bcachefs-tools/pull/724) | 实机验证挂载后清理根目录及状态保留。早先 `EBUSY` 与删除阻塞的因果关系仍未确认 |
| 12 | fcitx5 · 开机后无法切换输入法。`systemd-xdg-autostart-generator` 在 `WAYLAND_DISPLAY` 发布前执行 XDG 条目，报 `Failed to open wayland connection`，生成的单元没有 `Restart`，整个会话不再重试 | 关闭 XDG 自启动，桌面程序统一由 Umbriel `general.autostart` 启动 | 真实重启后确认 Wayland 输入法协议可用 |
| 13 | Ringboard · 开机时监听器报 `Could not find wayland compositor`。上游模块用 `BindsTo` 和 `WantedBy=graphical-session.target`，该目标先于合成器满足，默认 `RestartSec=100ms` 会在 5 次内撞上 `start-limit-hit` | 改绑 `umbriel-session.target`，清空 `bindsTo` 和指向 `graphical-session.target` 的排序，移除放宽重试的覆盖 | 真实重启后确认监听器一次启动成功，不再依赖重试 |
| 14 | Umbriel `general.autostart` 接受命令名，不接受 `.desktop` 路径。此前按路径配置的 Steam 自启动一直未生效，且没有任何报错 | `noctalia/umbriel.nix` 改用命令名。反转录后 `umbriel` 日志显示 `launch requested for 'steam' ... on WAYLAND_DISPLAY=wayland-0` | 上游支持路径或对无效条目报错后，按新写法调整 |
| 15 | 图形会话排序异常：`graphical-session.target` 比 `umbriel.service` 先激活约 761 ms。HyperColor 的 `Wants=graphical-session.target` 与 Ringboard 的 `WantedBy`、`BindsTo` 反向拉起该目标，绕过了 Umbriel 的 `Before=` 排序 | 所有会话单元改绑 `umbriel-session.target`，并从 HyperColor 的 `wants` 中移除 `graphical-session.target` | 重启后用 `systemctl --user show -p ActiveEnterTimestampMonotonic` 核对 `umbriel.service` 先于目标就绪 |

## 上游覆盖清单

规范禁止源码补丁。下表列出配置层对上游决定的覆盖、作用，以及解除条件。这类覆盖通过 NixOS 和 Home Manager 的模块选项完成，属于官方提供的组合机制，不是 `patches`、`postPatch` 或 `sed` 改写。上游声明的包参数不计入：`fcitx5-rime` 的 `rimeDataPkgs`、`google-fonts` 的 `fonts`、`cascadia-code` 的 `useVariableFont`、`blender` 的 `rocmSupport`。

| 位置 | 类型 | 作用 | 解除条件 |
| --- | --- | --- | --- |
| `flake.nix` · `opengrep` | `stdenvNoCC.mkDerivation` 安装发布二进制 | 源码 Flake 的 `opam-nix` 依赖没有固定 SHA，纯求值失败（见 10） | 源码可求值后改用 |
| `flake.nix` · `lapse` | `fetchurl` 取 musl 二进制，`writeShellApplication` 用 `musl` 的加载器引导 | nixpkgs 无此包 | 上游入库后改用 |
| `flake.nix` · `material-osc` | `fetchzip` 解上游发布包 | nixpkgs 无此包 | 上游入库后改用 |
| `flake.nix` · `anytype` | 独立 nixpkgs 输入 | 主 nixpkgs 的 Heart 链接修复未到（见 02） | 修复进入主 nixpkgs 后移除 |
| `noctalia/umbriel.nix` | `xdg.autostart.enable = lib.mkForce false` | 关闭 NixOS 默认开启的 XDG 自启动生成器，桌面程序只由 Umbriel 启动（见 12） | 保持，会话自启动始终由 Umbriel 负责 |
| `system/hardware.nix` | 覆盖 HyperColor 单元的 `wants`、`after`、`wantedBy`、`partOf` | 去掉对 `graphical-session.target` 的反向拉起（见 15） | 上游模块提供会话目标选项后移除 |
| `system/services.nix` | 覆盖 `ringboard-listener` 的 `after`、`bindsTo`、`partOf`、`wantedBy` | 改绑 `umbriel-session.target`，去掉重试配额（见 13） | 上游模块提供会话目标选项后移除 |

字体源固定在上游提交或发行版标签：`amstelvar` 用 `f44f670`，`google-sans-flex` 用 `7af0d90`，其余按标签取。这些仓库没有 nixpkgs 包，哈希由 `fetchurl` 保证。

已移除的覆盖：`omnidiff` 的 `overrideAttrs`，Linux 原生可构建；`system/persistence.nix` 的 `ExecCondition`，`bcachefs unlock -c` 的退出码已符合原生契约；`system/hardware.nix` 的 `swapDevices` 与手写 `services.zram-generator`，改回空声明和 `zramSwap.enable`。`decky-loader` 的 `overrideAttrs` 保留，只补 `meta.mainProgram`，用来消除 steamix 调用 `lib.getExe` 时的弃用告警。
