# Nix 配置规范

供维护者和协助修改配置的 AI 使用。修改前核对当前模块、锁定版本和上游选项，按目标平台验证结果。

## 写法

- 配置要现代、简洁且互不冲突。优先采用模块原生组合、当前字段和清晰的表达式。复用以便于阅读或减少维护分歧为限，避免为复用引入额外抽象、重复定义或相互覆盖。
- 按功能归组，同一组 `programs`、`services` 或 `settings` 放进一个属性集。块内使用短属性路径，例如 `programs = { foo.enable = true; bar.enable = true; };`。
- 包清单使用完整命名空间，例如 `[ pkgs.netbird pkgs.codex ]`。只安装软件使用 `home.packages`，让模块管理配置、集成或服务时使用 `programs.foo` 或对应模块。包清单禁用 `with pkgs;`。
- 同名赋值用 `inherit foo;`。从属性集取同名字段用 `inherit (source) foo;`，例如 `inherit (inputs.vibex.packages.${system}) vibex;`。
- 按引用范围放置 `let … in`。跨配置块复用的值放文件顶部，只在一个配置块复用的派生值在该块内定义。简短且只用一次的表达式直接写在使用处。每份终端配置在自己的文件定义 `fontFallbacks`。
- 手写的固定配置逐条展开。仅对来自输入的计算结果使用映射。独立维护的应用或平台配置各自展开。
- 多层嵌套的连续函数调用必须用正向管道 `|>` 展开，按数据流顺序阅读，例如 `file |> builtins.readFile |> builtins.fromJSON`。单次调用使用 `f x`，例如 `lib.getExe pkgs.nushell`。反向管道 `<|` 的语义见 Lix 参考手册。
- 普通条件值用 `if … then … else …`，条件列表用 `lib.optional` 或 `lib.optionals`，条件模块块用 `lib.mkIf`。仅明确需要改变模块优先级时使用 `lib.mkDefault` 或 `lib.mkForce`。
- 能在一个属性集内声明的配置直接写在一起。`//` 用于合并已有数据，`lib.mkMerge` 用于保留模块合并语义。
- 用 `lib.getExe pkgs.nushell` 获取包的主程序，用 `lib.getExe' pkgs.systemd "resolvectl"` 指定二进制名。系统提供的程序可以使用其标准绝对路径。禁止拼接 Nix 包的可执行文件路径。
- 禁止在 Nix 配置中内联大段文本或多条 Shell 命令，`text` 等字段只保留简短内容。多命令脚本放入独立文件，通过 `pkgs.writeShellApplication` 声明入口和 `runtimeInputs`。注释使用简短英文，独立成行，上方留空行。

## 配置、来源和验证

- 使用锁定版本支持的原生和现代字段。移除上游废弃、已删除的字段及被替代工具的配置，核对调用入口、文件关联、登录启动和文档。
- 优先用模块原生字段声明配置和登录启动。应用没有原生选项时，可用 `(pkgs.formats.toml { }).generate "config.toml" { … }` 生成配置文件，再由 Home Manager 管理。JSON 等格式按对应的 `pkgs.formats` 处理。
- 声明式配置优先只读。应用确实需要写回模型、配置或会话状态时，使用模块原生可变选项或上游支持的配置与状态分离，并记录具体例外。缺少原生支持且需要打补丁的功能暂缓。
- 软件包优先使用 nixpkgs。社区或非官方 Flake 输入在 `flake.nix` 声明、由 `flake.lock` 锁定，并统一通过 overlays 暴露软件包。外部模块使用上游提供的模块入口。`follows` 只用于已验证兼容的依赖，保留上游需要的独立锁定。
- 禁止添加或应用任何补丁，包括补丁文件、`patches`、`postPatch` 和通过 `sed` 等命令改写上游源码。使用模块原生字段、上游包参数和受支持的选项。查证时发现更现代且适用的工具或写法，记录出处和影响，交给用户决定是否替换。
- 用 `formatter.<system> = pkgs.nixfmt` 提供统一格式化入口，通过 `nix fmt` 格式化相关文件。用 `checks.<system>.<name>` 声明应用的原生配置验证，变更后检查 Flake 并按目标平台构建。
- 先验证受影响的入口和功能，再部署。同步远程主机时保留目标机的硬件配置、磁盘标识和显卡策略。保留用户未提交的修改。

语法和命令参考 [Lix 运算符](https://docs.lix.systems/manual/lix/stable/language/operators.html) · [Nix fmt](https://nix.dev/manual/nix/2.27/command-ref/new-cli/nix3-fmt.html) · [Flakes](https://nix.dev/concepts/flakes.html)。
