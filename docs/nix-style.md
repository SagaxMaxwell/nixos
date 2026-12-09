# Nix 配置规范

[返回 README](../README.md)

供维护者和协助修改配置的 AI 使用。

## 模块与来源

- 优先用 nixpkgs 包和锁定版本支持的原生选项。按上游迁移说明替换过时或弃用的字段、特性和写法。仅安装用户软件用 `home.packages`，配置、集成和自启动用对应模块。包列表写 `[ pkgs.netbird pkgs.codex ]`，禁用 `with pkgs;`。
- 支持当前硬件时，启用原生 GPU 加速和性能选项，按主机选择 GPU 后端。
- 社区输入在 `flake.nix` 声明，由 `flake.lock` 锁定。社区包经 overlay 提供，外部模块用上游入口。仅对已验证兼容的依赖用 `follows`。
- 禁止补丁，包括 `patches`、`postPatch` 和用 `sed` 改写上游源码。需要调整打包时用上游支持的包参数。
- 配置由 Nix 声明，默认只读。应用需要写入时，优先使用模块原生的可变选项或上游支持的配置与状态分离，记录例外。缺少配置字段时用 `pkgs.formats` 生成文件。
- 遵循最小权限。缓存只登记已核实的地址和公钥，保持签名校验，日常账号沿用 Nix daemon 默认权限。

## 表达式与文件

- 按功能集中设置，例如 `programs = { foo.enable = true; bar.enable = true; };`。能用一个属性集时直接合并，合并已有数据用 `//`，合并模块定义用 `lib.mkMerge`。
- 固定配置逐项写，派生数据可映射。需要复用时，跨块值放文件顶部，块内值用局部 `let … in`，单次短表达式就地写。独立配置各自展开，终端各自声明 `fontFallbacks`。
- 同名赋值用 `inherit foo;` 或 `inherit (source) foo;`。
- 多层连续调用用正向管道，如 `file |> builtins.readFile |> builtins.fromJSON`。单次调用用 `f x`。
- 普通条件用 `if … then … else …`，条件列表用 `lib.optional` 或 `lib.optionals`，条件模块用 `lib.mkIf`。仅在需要调整优先级时用 `lib.mkDefault` 或 `lib.mkForce`。
- 主程序用 `lib.getExe`，指定包内程序用 `lib.getExe'`，系统程序可用标准绝对路径。禁止拼接包内的可执行文件路径。
- 注释用简短英文，在对应代码上一行写单行 `#`。紧接上一段代码时先留空行，文件、属性集或列表开头可直接写。

## Shell 命令与脚本

- 优先用原生字段，省略无实际作用的长文本和脚本。确需长文本或多命令脚本时独立存放。应用脚本用 `pkgs.writeShellApplication` 和 `runtimeInputs` 声明。
- 文档和脚本按执行顺序逐行写命令，长命令按参数换行。禁止用 `&&` 或分号串接多个步骤。失败时需要停止或分支的地方显式处理退出状态。

## Markdown 文档

- 标题、正文、表头和说明用中文。软件名、命令、字段和报错保留原文。
- 按使用场景组织，合并重复内容，其他位置用链接引用。描述简短，长段落按主题拆分，比较用表格，步骤用列表。

## 验证与部署

- 新增 Flake 输出优先沿用已有模块和文件，改动限于该输出所需范围。
- 工具或用途变化时更新 `docs/apps.md` 和相关文档，核对调用、文件关联和自启。修复后检查同类及对应平台配置。
- 用 `formatter.<system> = pkgs.nixfmt` 提供 `nix fmt`，用 `checks.<system>.<name>` 声明原生验证。按目标平台求值、构建并验证入口后再部署。
- 同步远程时保留目标机的硬件、磁盘标识和显卡策略。保留用户未提交的修改。
- 发现适用的现代工具或写法时，提供出处与影响，由用户决定是否采用。

参考 [Lix 运算符](https://docs.lix.systems/manual/lix/stable/language/operators.html) · [Nix fmt](https://nix.dev/manual/nix/2.27/command-ref/new-cli/nix3-fmt.html) · [Flakes](https://nix.dev/concepts/flakes.html)。
