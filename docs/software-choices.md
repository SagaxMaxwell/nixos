# 软件取舍

[返回 README](../README.md)

| 项目 | 取舍 |
| --- | --- |
| Bcachefs | 现有磁盘的数据迁移待安排，暂不启用。当前选择为 Btrfs |
| Open PDF Studio v3 | 仍在开发。当前选择为 目前采用 PdfCraft |
| Hyperjump JSON Language Server | 当前锁定的 nixpkgs 暂无可用包。当前选择为 VS Code JSON Language Server |
| CleanSys | 当前锁定的 nixpkgs 尚未收录 CleanSys，Mole 的 `mole-cleaner` 包仅支持 Darwin。当前选择为 Darwin 暂用 Mole，NixOS 暂不安装 |
| all-smi | 没有 nixpkgs 包，不自行打包。当前选择为 nvtop |
| Glanvu | 暂无 nixpkgs 包。当前选择为 Loupe |
| BetterOffice | 目前只有 SDK，没有桌面应用。当前选择为 暂不安装 |
| Home Assistant + SMART Sniffer | 可提供健康面板和通知，但需要额外平台与代理。当前选择为 Scrutiny + InfluxDB（当前选择） |
| FluxDown | nixpkgs 与已知社区包均无可用版本，不自行打包。当前选择为 暂不安装 |
| 字体 | 方正可变悠黑的授权和可固定 Nix 来源尚未确认。当前选择为 思源黑体 VF → Chiron Hei HK VF；西文使用 Roboto Flex → Google Sans Flex → Inter |
| Hickory DNS | 虽有包，但接入 JustRay TUN/DNS 需要额外适配，完整递归功能仍不作为当前默认。当前选择为 NetworkManager + systemd-resolved |
| Meta oomd / MetaOOM | 没有可用 Nix 包。当前选择为 systemd-oomd + zram-generator |
| Cassotis、Rime 万象及独立语法模型 | 没有稳定 nixpkgs 来源；固定快照、模型和校验值需要额外维护。当前选择为 Fcitx5 + Rime Ice |
| Spacedrive 2.x | nixpkgs 没有所需版本；独立封装的目录浏览和索引兼容性不足。当前选择为 Luciole；终端保留 Yazi |
| mimalloc 全局替换 | 无法覆盖应用内分配器，混用可能导致崩溃。当前选择为 系统 libc 和应用默认分配器 |
| LLVM libc | 不能替换桌面、Steam 及依赖所需的 glibc。当前选择为 glibc |
| 替换 journald | journald 已与系统完整集成。当前选择为 systemd-journald，并限制容量和保留时间 |
| mdevd | 不能替换桌面和硬件服务依赖的 udev。当前选择为 systemd-udevd |
| 替换 systemd | NixOS、登录会话和系统/用户服务都依赖 systemd。当前选择为 systemd |

mpv 暂缓配置额外的片头识别、字幕转写、翻译和下载、独立播放历史、手势、预加载与剪辑脚本。ModernGlass 需要配套兼容的缩略图脚本，目前使用 `uosc` 和 `thumbfast`。
