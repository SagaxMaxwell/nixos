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
| [`system/sing-box.nix`](system/sing-box.nix) | sing-box 开机启动，从私有 airport 仓库读取配置 |
| [`apps/`](apps/) | 桌面、终端、开发和 Agent 应用 |
| [`editor/`](editor/) | Fresh、Zed、格式化器和语言服务 |
| [`noctalia/`](noctalia/) | Umbriel、Noctalia、Luciole、Greeter 和插件 |

NixOS 管理系统服务和硬件，Home Manager 管理用户环境。两者的 `stateVersion` 均为 `26.11`，用于确定数据兼容行为。

Fresh、Zed、Herdr、Codex、Pi 和 Tabularis 的设置文件由 Nix 生成，并以只读文件链接到 Nix store。持久修改写回对应模块。

首次切换时，Home Manager 把冲突的本地文件备份为 `*.hm-backup`。仅存在于备份里的设置需要按需补入 Nix。此仓库启用了 `overwriteBackup`，同名旧备份会被覆盖。

## 文档

修复问题后，检查仓库中同类配置及对应的平台配置是否存在相同问题。发现后同步修复，并验证各处受影响的功能。

| 文件 | 用途 |
| --- | --- |
| [`docs/system.md`](docs/system.md) | 软件来源、系统与桌面、网络与端口 |
| [`docs/applications.md`](docs/applications.md) | 桌面应用、Shell、终端、编辑器及语言工具 |
| [`docs/ai-tools.md`](docs/ai-tools.md) | Agent、会话管理和工具集成 |
| [`docs/software-choices.md`](docs/software-choices.md) | 暂缓采用的软件及当前选项 |
| [`docs/maintenance.md`](docs/maintenance.md) | 打包兼容、故障排查、构建及部署 |
| [`docs/issues.md`](docs/issues.md) | 问题记录模板与示例 |
| [`docs/nix-style.md`](docs/nix-style.md) | 维护者和 AI 共用的 Nix 配置规范 |
