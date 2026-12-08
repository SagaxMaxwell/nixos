# NixOS 配置

这套配置面向 AMD Ryzen + RX 9070 XT 台式机，提供 `nixosConfigurations.maxwells-nixos`（`x86_64-linux`），运行 NixOS unstable、CachyOS 内核、Umbriel 和 Noctalia。Intel + NVIDIA 笔记本的远程配置位于 `~/Downloads/nixos`，硬件文件、显示输出和显卡策略独立维护。

## 结构

| 路径 | 用途 |
| --- | --- |
| [`flake.nix`](flake.nix) | Flake 输入、软件源、检查项及预安装和完整系统输出 |
| [`configuration.nix`](configuration.nix) | 完整系统模块、内核与用户 Shell |
| [`system/base.nix`](system/base.nix) | 完整系统和预安装共用的启动、账号、网络和 Nix 设置 |
| [`hardware-configuration.nix`](hardware-configuration.nix) | 当前主机的 initrd 驱动和硬件探测结果 |
| [`home.nix`](home.nix) | maxwell 的 Home Manager 入口 |
| [`system/`](system/) | Disko 与持久化、字体、硬件、输入法、服务、监控、游戏和虚拟化 |
| [`system/sing-box.nix`](system/sing-box.nix) | sing-box 开机启动，从私有 airport 仓库读取配置 |
| [`apps/`](apps/) | 桌面、终端、开发和 Agent 应用 |
| [`editor/`](editor/) | Fresh、Zed、格式化器和语言服务 |
| [`noctalia/`](noctalia/) | Umbriel、Noctalia、Luciole、Greeter 和插件 |

NixOS 管理系统服务和硬件，Home Manager 管理用户环境。两者的 `stateVersion` 均为 `26.11`，用于确定数据兼容行为。

Fresh、Zed、Herdr、Codex、Pi 和 Tabularis 的设置文件由 Nix 生成，并以只读文件链接到 Nix store。持久修改写回对应模块。

系统采用 Disko、Bcachefs 和 Impermanence。先部署命令行版 `preinstall`，从内置盘启动后再构建完整系统。操作见 [安装指南](docs/maintenance.md#安装)。

首次切换时，Home Manager 把冲突的本地文件备份为 `*.hm-backup`。仅存在于备份里的设置需要按需补入 Nix。此仓库启用了 `overwriteBackup`，同名旧备份会被覆盖。

## 文档

修复问题后，检查仓库中同类配置及对应的平台配置是否存在相同问题。发现后同步修复，并验证各处受影响的功能。

| 文件 | 用途 |
| --- | --- |
| [`docs/system.md`](docs/system.md) | 软件来源、系统与桌面、网络与端口 |
| [`docs/apps.md`](docs/apps.md) | 已安装的应用与工具、用途、配置及软件取舍 |
| [`docs/maintenance.md`](docs/maintenance.md) | 打包兼容、故障排查、构建及部署 |
| [`docs/issues.md`](docs/issues.md) | 已知问题、修复状态及待验证事项 |
| [`docs/nix-style.md`](docs/nix-style.md) | 维护者和 AI 共用的 Nix 配置规范 |
