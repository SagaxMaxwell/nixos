# Nix 配置规范

[返回 README](../README.md) · [Agent 工作指南](../AGENTS.md)

本规范适用于 Darwin 与 NixOS 两个系统仓库。主机配置、会话机制和维护命令见各仓库的
[系统配置](system.md)与[维护手册](maintenance.md)。

## 模块与依赖

- 先查 `flake.lock` 对应版本的 nixpkgs、Home Manager 或平台模块，优先采用已支持的
  原生选项。软件包列表用 `home.packages` 或 `environment.systemPackages`，
  配置、自启动和集成用对应模块。硬件特性按主机能力启用。
- 第三方源在 `flake.nix` 声明并由 `flake.lock` 锁定，自定义包和覆盖集中到
  `overlays.nix`。`flake = false` 用于仅提供源码或资源的仓库。`follows` 用于已确认
  兼容的输入。跟踪分支或标签的单项输入可用 `nix flake update <输入名>`。固定提交的输入
  先更新 `flake.nix` 中的引用，再刷新锁文件。两种情况都检查锁文件中的连带变化。
- 保持各仓库可独立检出和求值。跨模块传递配置用模块选项。包的定制使用上游公开参数，
  不在派生中用补丁或文本替换改写上游源码。
- 优先用声明式设置和应用支持的配置片段。缺少原生选项时，用 `pkgs.formats` 生成
  配置，通过 `xdg.configFile`、`home.file` 或对应系统配置选项安装。先核对加载顺序
  和列表合并行为。应用需要写入时，使用模块的可变设置选项或分离配置与状态。
- 用户状态与凭据在运行时管理。Nix 表达式只引用密钥文件路径或环境变量名。缓存只登记
  已核实的地址和签名公钥，保持签名验证与默认的 daemon 权限边界。
- 每个组件只选一套自启动机制，以运行作用域和生命周期决定配置位置。登录服务、会话
  服务和系统服务各自使用平台的原生入口，依赖用就绪条件表达。

## 编写配置

- 按功能组织模块。固定选项就地声明，派生配置用清晰的局部绑定或映射。属性集合并用
  `//`，模块定义按需要用 `lib.mkMerge`。保留同一值的主要来源，跨平台差异留在对应
  的主机模块内。
- 使用 `nixfmt`、带引号的 URL、显式的 `pkgs.*` 和 `inherit`。用 `let … in`
  为复用的值命名。多步转换可用已启用的正向管道。
- 用 `if … then … else …` 处理普通条件，用 `lib.optional` 或 `lib.optionals` 组装列表，用
  `lib.mkIf` 合并按条件启用的模块。`mkDefault` 和 `mkForce` 只用于有明确所有权
  或兼容需求的优先级调整。
- 主程序用 `lib.getExe`，包内指定程序用 `lib.getExe'`。原生选项能表达的配置
  直接声明。应用脚本用 `pkgs.writeShellApplication` 和 `runtimeInputs`，
  明确依赖和失败处理。注释用简短英文解释非显然的约束。

## 文档与验证

- 文档使用中文，保留软件名、配置键、命令和报错原文。README 提供入口和目录导航，
  详细步骤和版本说明各自保留一个权威位置。涉及配置文件迁移时，同步更新链接与运行手册。
- 新增、替换或移除应用时，同步更新 `docs/apps.md`。用当前主机的系统包、Home Manager
  软件包和服务，以及平台的软件清单核对已启用的应用。写明安装来源、必要的启动方式和
  平台限制。待评估或未启用的应用写入「软件取舍」。
- `docs/system.md` 记录系统配置和服务边界，`docs/maintenance.md` 记录操作步骤，
  `docs/issues.md` 记录待复核的问题。其他页面链接到对应段落。
- 验证使用当前 flake 固定的工具。先检查格式和链接，再对改动涉及的目标主机和模块求值。
  修改运行行为时构建对应产物，并在可用的目标平台验证运行。将求值、构建和运行结果
  分开记录。已有 flake 检查继续沿用现有入口。
- 按维护手册切换系统，保留可回滚的 generation。依据已部署的版本与对应迁移说明
  处理弃用项。保留用于数据迁移的 `stateVersion`，升级软件包时沿用现有值。

参考 [nix.dev 最佳实践](https://nix.dev/guides/best-practices.html)、
[Nix 模块系统](https://nix.dev/tutorials/module-system/index.html)与
[nixfmt](https://github.com/NixOS/nixfmt)。
