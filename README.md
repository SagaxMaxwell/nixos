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
| [`configuration.nix`](configuration.nix) | 系统模块导入 |
| [`system/base.nix`](system/base.nix) | 硬件配置、Disko、持久化与 `stateVersion` |
| [`system/nix.nix`](system/nix.nix) | Lix、GC、远程缓存、nixpkgs 与 `nix-ld` |
| [`system/boot.nix`](system/boot.nix) | systemd-boot 与临时目录 |
| [`system/kernel.nix`](system/kernel.nix) | CachyOS 内核 |
| [`system/locale.nix`](system/locale.nix) | 时区与区域设置 |
| [`system/network.nix`](system/network.nix) | 主机名、NetworkManager 与 nftables |
| [`system/shell.nix`](system/shell.nix) | Nushell |
| [`system/users.nix`](system/users.nix) | 用户账号、run0 与 sudo |
| [`hardware-configuration.nix`](hardware-configuration.nix) | 当前主机的 initrd 驱动和硬件探测结果 |
| [`home.nix`](home.nix) | maxwell 的 Home Manager 入口 |
| [`system/`](system/) | 字体、输入、硬件、服务、监控、游戏、虚拟化和 sing-box |
| [`system/sing-box.nix`](system/sing-box.nix) | sing-box 开机启动，从私有 airport 仓库读取配置 |
| [`apps/`](apps/) | 桌面、终端、开发和 Agent 应用 |
| [`editor/`](editor/) | Fresh、Zed、格式化器和语言服务 |
| [`noctalia/`](noctalia/) | Umbriel、Noctalia、Luciole、Greeter 和插件 |
