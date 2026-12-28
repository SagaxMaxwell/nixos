# NixOS 仓库工作指南

本仓库管理 `x86_64-linux` 主机 `maxwells-nixos` 和 `bcachefs-installer`
安装镜像。Home Manager 用户配置随系统部署。

## 仓库入口

  | 路径                                          | 用途                                                         |
  | --------------------------------------------- | ------------------------------------------------------------ |
  | `flake.nix`、`configuration.nix`、`home.nix`  | 主机、安装镜像、系统和用户模块入口                           |
  | `hardware-configuration.nix`、`system/`       | 硬件、启动、存储和系统服务                                   |
  | `desktop/`                                    | [Umbriel 会话启动](docs/system.md#会话启动)与桌面服务        |
  | `apps/`、`editor/`                            | 用户应用、Agent 与编辑器                                     |
  | `apps/agent-mcp.nix`、`apps/agent-skills.nix` | [Home Manager 管理的 MCP 与 skills](docs/apps.md#agent-工具) |
  | `system/sing-box.nix`                         | 私有 Airport Linux 配置的固定提交和文件哈希                  |

## 工作流程

1. 从仓库根目录检查 `git status --short` 和已有
   diff。根据仓库入口表定位配置，涉及运行行为时先读对应的系统或维护文档。
2. 按 [Nix 配置规范](docs/nix-style.md) 修改。选项、包和上游模块以 `flake.lock`
   的版本为准。需要查选项时可用 MCP-NixOS，需要核对上游迁移说明时可用
   Parallel。用本地锁定源码确认最终写法。
3. 公共规范或模块改动后，按[维护手册](docs/maintenance.md#检查公共配置)对照另一套系统仓库。平台专有配置按各自仓库维护。
4. 修改应用前按本仓库规范的包来源顺序选型，并用主机配置核对[应用清单](docs/apps.md)。缺少适用包或无法正常编译、安装的工具，
   按规范停用并在[软件取舍](docs/apps.md#软件取舍)记录具体原因。交付前检查配置入口、源文件和文档链接。文档变更用
   `update-docs` 核对。不要把凭据、完整私有配置或未脱敏的日志发给外部工具。

## 验证与交付

从仓库根目录执行适用的检查。对新增的 Nix 文件额外运行 `nixfmt --check <文件>`。
Git flake 的文件选择和检查方式见[维护手册](docs/maintenance.md#后续构建)。

```sh
git diff --check
git ls-files -z '*.nix' | xargs -0 nixfmt --check
nix eval --raw .#nixosConfigurations.maxwells-nixos.config.system.build.toplevel.drvPath
```

- 私有 Airport 文件返回 `404`
  时，采用[固定哈希文件的导入流程](docs/maintenance.md#私有配置下载失败)。验收其他模块时可以单独求值，并把私有输入阻塞记为整机检查未通过。
- 在 `x86_64-linux` 上按 [维护手册](docs/maintenance.md#后续构建) 构建并运行
  `nix flake check`。桌面变更优先验证关联的 `umbriel-config` 或
  `noctalia-config`。存储与启动变更同时检查桌面和安装镜像。
- `disko-layout`
  的产物是磁盘操作脚本。验证只构建产物。运行磁盘脚本、重置状态或切换系统需任务明确授权。
- 交付时区分求值、构建、激活和实机运行的结果。未执行的检查说明平台、权限或依赖限制。
