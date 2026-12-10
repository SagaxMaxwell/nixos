# NixOS 配置

这套配置提供 `nixosConfigurations.maxwells-nixos`（`x86_64-linux`），运行 NixOS unstable、CachyOS 内核、Umbriel 和 Noctalia。同一份配置部署在两台机器上：AMD Ryzen + RX 9070 XT 台式机，以及 Intel Lunar Lake + Arc 集显的笔记本。硬件、显卡和显示输出相关的模块按机器分别设置，其余配置共用。

## 文档

| 文件 | 用途 |
| --- | --- |
| [维护](docs/maintenance.md) | [首次安装](docs/maintenance.md#安装)、[后续构建](docs/maintenance.md#后续构建)和[排查](docs/maintenance.md#排查) |
| [系统与网络](docs/system.md) | 系统、桌面、网络和软件来源 |
| [应用与工具](docs/apps.md) | 应用清单、配置与取舍 |
| [问题记录](docs/issues.md) | 已知问题、状态与待验证事项 |
| [Nix 配置规范](docs/nix-style.md) | 开发与维护规则 |

## 仓库结构

| 路径 | 用途 |
| --- | --- |
| [`flake.nix`](flake.nix) | Flake 输入、软件源、检查项、系统配置与安装镜像 |
| [`configuration.nix`](configuration.nix) | 完整系统模块、内核与用户 Shell |
| [`system/base.nix`](system/base.nix) | 启动、账号、网络和 Nix 设置 |
| [`hardware-configuration.nix`](hardware-configuration.nix) | 当前主机的 initrd 驱动和硬件探测结果 |
| [`home.nix`](home.nix) | maxwell 的 Home Manager 入口 |
| [`system/`](system/) | Disko 与持久化、字体、硬件、输入法、服务、监控、游戏和虚拟化 |
| [`system/sing-box.nix`](system/sing-box.nix) | sing-box 开机启动，从私有 airport 仓库读取配置 |
| [`apps/`](apps/) | 桌面、终端、开发和 Agent 应用 |
| [`editor/`](editor/) | Fresh、Zed、格式化器和语言服务 |
| [`noctalia/`](noctalia/) | Umbriel、Noctalia、Luciole、Greeter 和插件 |
