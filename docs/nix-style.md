# Nix 配置规范

[返回 README](../README.md)

供维护者和协助修改配置的 AI 使用。

## 模块与来源

- 优先用 nixpkgs 包和锁定版本支持的原生选项。按上游迁移说明替换过时或弃用的字段、特性和写法。仅安装用户软件用 `home.packages`，配置、集成和自启动用对应模块。包列表写 `[ pkgs.netbird pkgs.codex ]`，禁用 `with pkgs;`。
- 支持当前硬件时，启用原生 GPU 加速和性能选项，按主机选择 GPU 后端。
- 社区输入在 `flake.nix` 声明，由 `flake.lock` 锁定。社区包经 `overlays.nix` 提供，外部模块用上游入口。仅对已验证兼容的依赖用 `follows`。
- 禁止补丁，包括 `patches`、`postPatch` 和用 `sed` 改写上游源码。需要调整打包时用上游支持的包参数。
- 配置由 Nix 声明，默认只读。应用需要写入时，优先使用模块原生的可变选项或上游支持的配置与状态分离，记录例外。缺少配置字段时用 `pkgs.formats` 生成文件。
- 上游默认配置较多、本地只改少量字段时，若软件原生支持加载配置片段或分层覆盖，可让软件加载默认值，并仅声明本地差异。优先写模块的 `settings` 等原生选项；需要单独的覆盖文件时，用 `pkgs.formats` 生成，并通过 `xdg.configFile` 或 `home.file` 放到软件实际读取的位置。核对加载顺序和合并规则，尤其是列表会追加还是替换。
- 遵循最小权限。缓存只登记已核实的地址和公钥，保持签名校验，日常账号沿用 Nix daemon 默认权限。

### 构建架构降级

1. 保持系统目标，先修复软件包在该架构上的构建问题。
2. 仍失败时，通过 overlay 或包参数只降级失败的 derivation，依次试 `x86-64-v3`、`x86-64-v2`、`x86-64`。保留现有依赖的架构。降级后的产物仍可能因 v4 依赖而要求 v4 CPU。
3. 单包降级均失败时，按相同顺序尝试独立架构的软件包集合，由该集合提供软件包及其依赖。
4. 前述方法均不可行时，才下调全局 `nixpkgs.hostPlatform`。某一步验证通过后即停止，并记录原因与范围。

## 表达式与文件

- 按功能集中设置，例如 `programs = { foo.enable = true; bar.enable = true; };`。能用一个属性集时直接合并，合并已有数据用 `//`，合并模块定义用 `lib.mkMerge`。
- 固定配置逐项写，派生数据可映射。需要复用时，跨块值放文件顶部，块内值用局部 `let … in`，单次短表达式就地写。独立配置各自展开，终端各自声明 `fontFallbacks`。
- 一个目录一个职责，一个文件一个配置主题，一个模块只管理自己负责的配置。派生值、读取逻辑和配置样例写在使用它的文件里，不定义成跨文件变量，也不通过 `specialArgs` 传给别的文件；确需共享时用 Nix 模块选项。一个文件里出现两项互不相关的配置时拆成两个文件。
- 同名赋值用 `inherit foo;` 或 `inherit (source) foo;`。
- 多层连续调用用正向管道，如 `file |> builtins.readFile |> builtins.fromJSON`。单次调用用 `f x`。
- 普通条件用 `if … then … else …`，条件列表用 `lib.optional` 或 `lib.optionals`，条件模块用 `lib.mkIf`。仅在需要调整优先级时用 `lib.mkDefault` 或 `lib.mkForce`。
- 主程序用 `lib.getExe`，指定包内程序用 `lib.getExe'`，系统程序可用标准绝对路径。禁止拼接包内的可执行文件路径。
- 注释用简短英文，在对应代码上一行写单行 `#`。紧接上一段代码时先留空行，文件、属性集或列表开头可直接写。

## 自启动

Darwin 的图形登录项使用 Home Manager 的 `launchd.agents`。NixOS 的 Umbriel 会话按下表选择入口，每个应用只声明一套自启动机制。

| 类别           | 入口                                                   | 当前对象                                  |
| -------------- | ------------------------------------------------------ | ----------------------------------------- |
| 桌面应用与托盘 | Umbriel `general.autostart`                            | Ghostty、Zen、Fcitx5、Steam、NetBird 托盘 |
| 会话后台服务   | `systemd.user.services`，绑定 `umbriel-session.target` | Noctalia、Ringboard 监听器、HyperColor    |
| 普通用户服务   | `systemd.user.services`，绑定 `default.target`         | Ringboard 服务端                          |
| 系统服务       | NixOS 原生服务模块或 `systemd.services`                | NetBird 守护进程、sing-box、containerd    |

- 桌面应用的命令与参数按 shell 语法写入 `general.autostart`。关闭 `xdg.autostart` 生成器，不用 `xdg.autostart.entries`，不用应用自身的自启动字段，也不从包内桌面文件里取启动项。
- 会话服务同时声明 `wantedBy`、`after` 和 `partOf`，三者都指向 `umbriel-session.target`。Umbriel 先发布显示变量，再通过 `Type=notify` 上报就绪，之后才带起这些单元。
- 不要写 `after = [ "graphical-session.target" ]`，也不要用 `wants`、`wantedBy` 或 `bindsTo` 指向它。该目标先于合成器满足，指向它的单元会在显示环境就绪前运行。
- 需要重启策略、就绪通知或 `systemctl --user` 管理的进程才写成服务；能由 Umbriel 直接拉起的程序不额外包一层服务。
- 上游模块把某项配置当作自启动处理时，用它的原生开关关掉，自己再按上面的类别声明。
- 修改会话配置后重新登录或重启，用 `journalctl --user -b` 核对启动顺序和显示环境。

## Shell 命令与脚本

- 优先用原生字段，省略无实际作用的长文本和脚本。确需长文本或多命令脚本时独立存放。应用脚本用 `pkgs.writeShellApplication` 和 `runtimeInputs` 声明。
- 文档和脚本按执行顺序逐行写命令，长命令按参数换行。禁止用 `&&` 或分号串接多个步骤。失败时需要停止或分支的地方显式处理退出状态。

## Markdown 文档

- 标题、正文、表头和说明用中文。软件名、命令、字段和报错保留原文。
- 按使用场景组织，合并重复内容，其他位置用链接引用。应用清单记录用法与选型，问题记录保留故障、限制、复核方式和临时处理的解除条件。比较用表格，步骤用列表。
- 新增、迁移或删除配置文件时，同步更新 README 的仓库结构和相关文档链接。已失效的配置说明一并清理。

## 验证与部署

- 新增 Flake 输出优先沿用已有模块和文件，改动限于该输出所需范围。
- 工具或用途变化时更新 `docs/apps.md` 和相关文档，核对调用、文件关联和自启。修复后检查同类及对应平台配置。
- 用 `formatter.<system> = pkgs.nixfmt` 提供 `nix fmt`，用 `checks.<system>.<name>` 声明原生验证。按目标平台求值、构建并验证入口后再部署。
- 保留用户未提交的修改。
- 发现适用的现代工具或写法时，提供出处与影响，由用户决定是否采用。

参考 [Nix 管道运算符](https://nix.dev/manual/nix/stable/language/operators.html) · [Nix fmt](https://nix.dev/manual/nix/2.27/command-ref/new-cli/nix3-fmt.html) · [Flakes](https://nix.dev/concepts/flakes.html)。
