# Nix 配置规范

供维护者和协助修改配置的 AI 使用。

## 模块与来源

- 优先使用锁定版本支持的原生选项和软件包。仅安装用户软件时使用 `home.packages`，需要模块管理配置、集成或启动时使用对应模块。软件包清单使用完整命名空间，例如 `[ pkgs.netbird pkgs.codex ]`，禁用 `with pkgs;`。
- 优先使用 nixpkgs。社区 Flake 输入统一在 `flake.nix` 声明，由 `flake.lock` 锁定。社区包集中通过 overlays 暴露，外部模块使用上游模块入口。仅对已验证兼容的依赖使用 `follows`。
- 禁止添加或应用补丁，包括补丁文件、`patches`、`postPatch` 和用 `sed` 等命令改写上游源码。使用原生字段和受支持的包参数。
- 配置由 Nix 声明，默认只读。应用需要写入模型、会话或配置时，优先使用模块原生可变选项或上游支持的配置与状态分离。记录必要的例外。应用没有原生配置字段时，用 `pkgs.formats` 生成 TOML、JSON 等配置，再由模块管理。

## 表达式与文件

- 配置保持现代、简洁且互不冲突。按功能组织属性，在相关块内使用短路径，例如 `programs = { foo.enable = true; bar.enable = true; };`。能合并到同一属性集的直接合并，已有数据用 `//` 合并，需要模块合并语义时用 `lib.mkMerge`。
- 同名赋值用 `inherit foo;` 或 `inherit (source) foo;`。按引用范围放置 `let … in`，跨配置块复用的值放文件顶部，块内复用的值在该块定义。单次短表达式直接写在使用处，各终端文件各自定义 `fontFallbacks`。
- 手写固定配置逐项展开，映射用于输入派生的数据。独立维护的应用或平台配置各自展开，复用以提高可读性或避免分歧为限。
- 多层嵌套的连续调用必须用正向管道 `|>` 展开，例如 `file |> builtins.readFile |> builtins.fromJSON`。单次调用用 `f x`，例如 `lib.getExe pkgs.nushell`。
- 普通条件值用 `if … then … else …`，条件列表用 `lib.optional` 或 `lib.optionals`，条件模块块用 `lib.mkIf`。只有确实需要改变模块优先级时才用 `lib.mkDefault` 或 `lib.mkForce`。
- 用 `lib.getExe` 获取主程序，用 `lib.getExe'` 指定其他二进制。系统提供的程序可用标准绝对路径。禁止拼接 Nix 包的可执行文件路径。
- 需要长文本或额外脚本时，先确认它是否影响所需功能。无实际影响的直接省略，能用原生 Nix 字段或模块选项解决的优先采用原生方案。确实需要时，将长文本或多命令脚本放进独立文件。应用脚本用 `pkgs.writeShellApplication` 和 `runtimeInputs` 声明入口及依赖。注释使用简短英文，独立成行，上方留空行。

## Markdown 文档

- 按使用场景划分文件、章节和内容，避免分类过细。重复内容合并到最相关的位置，其他位置需要时用链接引用。
- 描述简洁、易懂。按主题拆分长段落，比较和查找用表格，并列事项和步骤用列表。

## 验证与部署

- 变更前核对锁定版本和上游选项。替换工具或废弃项时一并检查调用入口、文件关联、登录启动和文档。修复问题后检查同类和对应平台配置，发现同类问题一并修复并验证。
- 使用 `formatter.<system> = pkgs.nixfmt` 提供 `nix fmt` 入口。用 `checks.<system>.<name>` 声明应用的原生验证，按目标平台检查 Flake 并构建。部署前验证受影响的入口和行为。
- 同步远程主机时保留目标机的硬件配置、磁盘标识和显卡策略。保留用户未提交的修改。
- 发现更现代且适用的工具或写法时，记录出处和影响，由用户决定是否采用。

参考 [Lix 运算符（含 `<|`）](https://docs.lix.systems/manual/lix/stable/language/operators.html) · [Nix fmt](https://nix.dev/manual/nix/2.27/command-ref/new-cli/nix3-fmt.html) · [Flakes](https://nix.dev/concepts/flakes.html)。
