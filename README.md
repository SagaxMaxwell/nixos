# NixOS 配置

这套配置提供 `nixosConfigurations.maxwells-nixos`（`x86_64-linux`），使用 NixOS
unstable、CachyOS 内核、Umbriel 和 Noctalia。

## 文档

  | 文件                              | 用途                                                                                                             |
  | ---                               | ---                                                                                                              |
  | [维护](docs/maintenance.md)       | [首次安装](docs/maintenance.md#安装)、[后续构建](docs/maintenance.md#后续构建)和[排查](docs/maintenance.md#排查) |
  | [系统与网络](docs/system.md)      | 系统、桌面、网络和软件来源                                                                                       |
  | [应用与工具](docs/apps.md)        | 应用清单、配置与取舍                                                                                             |
  | [问题记录](docs/issues.md)        | 已知问题、状态与待验证事项                                                                                       |
  | [Nix 配置规范](docs/nix-style.md) | 开发与维护规则                                                                                                   |

## 仓库结构

  | 路径                                                                             | 用途                                           |
  | ---                                                                              | ---                                            |
  | [`flake.nix`](flake.nix)、[`flake.lock`](flake.lock)                             | 主机与安装镜像入口、输入锁定、格式化与配置检查 |
  | [`configuration.nix`](configuration.nix)、[`home.nix`](home.nix)                 | 系统和 Home Manager 模块的入口                 |
  | [`hardware-configuration.nix`](hardware-configuration.nix)、[`system/`](system/) | 硬件、启动、存储、网络和系统服务               |
  | [`desktop/`](desktop/)                                                           | Umbriel、Noctalia、Wayland 会话和桌面服务      |
  | [`apps/`](apps/)、[`editor/`](editor/)                                           | 应用、用户级 Agent 与编辑器                    |
  | [`overlays.nix`](overlays.nix)                                                   | 接入上游软件包                                 |

自动化修改入口见 [AGENTS.md](AGENTS.md)。
