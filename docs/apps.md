# 应用与工具

[返回 README](../README.md)

应用由 [Home Manager](../home.nix)、[NixOS](../configuration.nix) 和
[Flatpak](../system/flatpak.nix)
声明。[软件取舍](#软件取舍)记录待评估的工具和平台限制。

## 桌面应用与日常工具

  | 应用                | 用途                                  | 配置与取舍                                                                                           |
  | ---                 | ---                                   | ---                                                                                                  |
  | Kitab Reader        | 阅读 PDF、电子书、DjVu、XPS 和漫画    | 已关联的文档和漫画格式默认用它打开。                                                                 |
  | ibisOffice          | 编辑文档、表格和演示文稿              | 默认打开 DOCX、XLSX 和 PPTX。                                                                        |
  | Flectar Mail        | 收发与管理邮件                        | 通过 Flatpak 安装。                                                                                  |
  | Loupe               | 查看图片                              | 默认打开常见图片格式。                                                                               |
  | Open PDF Studio     | 编辑和批注 PDF                        | 使用官方 Flake。                                                                                     |
  | Luciole             | 浏览和管理文件                        | 终端文件管理使用 Yazi。                                                                              |
  | Tabularis           | 连接数据库、浏览数据和执行 SQL        | Home Manager 将系统主题偏好合并到可写的 `$XDG_CONFIG_HOME/tabularis/config.json`，应用自行保存会话。 |
  | Anytype             | 管理笔记和个人知识库                  | 账户与同步在应用内管理，软件包来自主 nixpkgs。                                                       |
  | Mission Center      | 查看进程和系统资源占用                | —                                                                                                    |
  | Blender             | 三维建模、动画和渲染                  | 启用 ROCm，Cycles 设备在应用内选择 HIP。                                                             |
  | Steam               | 购买、管理与运行游戏                  | 集成 GameMode、Gamescope 和 MangoHud。                                                               |
  | Epic Games Launcher | 管理与运行 Epic 游戏                  | 使用 nixpkgs 的 `x86_64-linux` 软件包。                                                              |
  | Faugus Launcher     | 使用 Wine 或 Proton 管理与运行游戏    | —                                                                                                    |
  | ProtonUp-rs         | 安装和管理兼容层版本                  | —                                                                                                    |
  | GameMode            | 为游戏动态调整系统性能设置            | —                                                                                                    |
  | Gamescope           | 为游戏提供独立的合成环境              | —                                                                                                    |
  | MangoHud            | 在游戏中显示帧率和资源占用            | —                                                                                                    |
  | Umbriel             | 管理 Wayland 窗口和工作区             | —                                                                                                    |
  | Noctalia            | 提供桌面面板和系统界面                | —                                                                                                    |
  | Noctalia Greeter    | 提供图形登录界面                      | —                                                                                                    |
  | Ringboard           | 保存和检索 Wayland 剪贴板历史         | —                                                                                                    |
  | Fcitx5              | 管理输入法                            | —                                                                                                    |
  | Rime Ice            | 提供 Rime 中文输入方案                | —                                                                                                    |
  | GPU Screen Recorder | 使用 GPU 录制桌面或游戏               | —                                                                                                    |
  | mpvpaper            | 使用视频作为桌面壁纸                  | —                                                                                                    |
  | Bitwarden CLI       | 供 Noctalia 集成访问 Bitwarden 密码库 | —                                                                                                    |
  | Slurp               | 在 Wayland 上选择屏幕区域             | —                                                                                                    |

Noctalia 的启用项和运行时见[插件配置](../desktop/plugins.nix)。

### Steam 与 Decky 插件

Steamix 提供可在登录界面选择的 Steam Gaming Mode，并通过
`steamix.decky-loader.enable` 启用自带的 Decky Loader。Steam 和 Decky 插件均使用
`maxwell`。进入 Gaming Mode 后，在 Decky 的 **Settings → General → Store Channel
→ Custom** 填入
`http://127.0.0.1:8737/plugins`。代理只在本机监听，额外来源只登记 Store Proxy
自己的仓库。 [Steamix](https://github.com/arunoruto/steamix) · [Decky Store
Proxy](https://github.com/paulmiro/decky-store-proxy)

[MAKO](https://github.com/eugeniosegala/MAKO) 等可选插件在 Decky
中安装，仓库管理加载器和商店代理。

### AMD 图像锐化

[图形模块](../system/graphics.nix)安装 vkBasalt 的 32 位和 64 位 Vulkan 层，
默认锐化强度为 `0.4`。需要锐化的 Vulkan 游戏（包括通过 DXVK 运行的 Proton 游戏）
可以在 Steam 启动选项中填写 `ENABLE_VKBASALT=1 %command%`。
[vkBasalt](https://github.com/DadSchoorse/vkBasalt)

## Zen Beta

通过上游 Home Manager 模块安装 Zen Beta，并设为系统默认浏览器。

策略禁用应用内更新和默认浏览器检查，将 Google 设为默认搜索引擎，通过 Mozilla
Add-ons 自动安装 AdGuard AdBlocker，并阻止安装 uBlock Origin。

Home Manager 管理 `profiles.ini`，默认档和目录均为 `zen-nix`。页面间距由只读的
`user.js` 设为 0，外部链接进入最近使用的工作区。Zen
重新启动时恢复上次打开的窗口与标签页。外链路由由上游模块在激活时写入 Zen
自己维护的 `zen-space-routing.jsonlz4`。

## mpv 与媒体播放

mpv 是已声明视频格式的默认应用。使用
`hwdec = "auto"`、`vo = "gpu-next"`、`gpu-api = "auto"`，视频外背景不透明度为
0.8。关闭内置 OSC，由 Material OSC 提供播放界面。

  | 功能             | 软件包                                                    |
  | ---              | ---                                                       |
  | 界面与缩略图     | Material OSC、`thumbfast`                                 |
  | 跳过赞助片段     | Material OSC 内置 SponsorBlock，自动跳过 YouTube 赞助片段 |
  | 片头、回顾与片尾 | JumpSkip                                                  |
  | 静音跳过与加速   | mpv-skipsilence（`pkgs.mpvScripts.skipsilence`）          |
  | 同步观影         | `syncplay`                                                |
  | 超分着色器       | ArtCNN C4F16                                              |
  | 桌面媒体控制     | `mpris`                                                   |

JumpSkip 按章节和在线时间戳跳过片头、回顾与片尾。切换后重启 mpv，必要时检查
`mpv/scripts/jumpskip.lua` 是否已部署到 XDG 配置目录。用
`mpv --profile=artcnn 文件` 启用 ArtCNN。

Material OSC 使用官方 Flake，通过 `programs.mpv.scripts` 加载。inotify-tools 为
Material OSC 提供配置热重载。JumpSkip 和 ArtCNN 使用 Flake 锁定的上游原文件。
JumpSkip 通过 mpv 的运行时依赖调用 curl 查询时间戳。

## 终端与开发工具

Ghostty 和 Zed 的内置终端默认使用 Nushell。Ghostty 允许应用写入剪贴板，
读取前询问，启用粘贴保护。Nushell 采用内置 Vi 键位和模糊补全。Ghostty 与 Zed 使用浅色 GitHub Dark
Dimmed、深色 IR Black，背景不透明度为 0.8，开启背景模糊。Fresh 的 `terminal`
主题跟随终端前景、背景和 ANSI 色板。

Ghostty 和 Zed 的终端共用[系统等宽字体列表](../system/fonts.nix)。当前顺序为
Monaspace Neon Var → Cascadia Code NF → Maple Mono NF → Maple Mono NF CN → Recursive → Sarasa Mono SC → Sarasa
Term SC。

  | 工具                         | 用途                                                    |
  | ---                          | ---                                                     |
  | Ghostty                      | 终端模拟器                                              |
  | Nushell                      | 使用 Vi 模式、模糊补全和 SQLite 历史，zoxide 管理目录跳转                            |
  | Bash                         | 执行 Shell 脚本与交互命令                               |
  | Starship                     | 渲染跨 Shell 提示符                                     |
  | devenv                       | 声明开发环境，启用 Nushell 自动激活，见[兼容说明][dev] |
  | Carapace | 为 Nushell 提供外部命令补全 |
  | Vykar | 每日加密备份 Documents，见[本地备份](maintenance.md#vykar-本地备份) |
  | Atuin                        | 默认模糊检索当前目录历史，选中命令后先编辑再执行                                   |
  | bottom                       | 在终端查看系统资源与进程                                |
  | zoxide                       | 按访问历史快速切换目录                                  |
  | zmx                          | 分离、恢复和保留终端会话                                |
  | Hunk                         | 在终端或浏览器中审查改动，保留独立的 Git Diff 审查入口  |
  | Gitlogue                     | 在终端动画回放 Git 提交                                 |
  | rgx                          | 在终端交互测试正则表达式                                |
  | OxSSH                        | 默认 SSH 客户端。Nushell 的 `scp` 和 `sftp` 通过 `-S oxssh` 建立连接                     |
  | DNSGlobe                     | 在终端观察 DNS 记录在各地解析器的传播                   |
  | tealdeer                     | 在终端查看命令用法示例                                  |
  | broot                        | 浏览和检索目录树                                        |
  | mcat                         | 在终端预览文件                                          |
  | ast-grep                     | 按语法树搜索和重写代码                                  |
  | fd                           | 搜索文件和目录                                          |
  | lsr                          | 用 Linux `io_uring` 列出目录内容                        |
  | ripgrep                      | 搜索文件内容                                            |
  | Yazi                         | 在终端浏览和管理文件                                    |
  | resterm                      | 在终端构造和测试 HTTP 请求                              |
  | sendme                       | 通过点对点连接传输文件                                  |
  | zstd                         | 压缩和解压数据                                          |
  | nix-output-monitor           | 显示 Nix 构建进度                                       |
  | nix-tree                     | 浏览 Nix 闭包依赖和大小                                 |
  | mvs                          | 查找和选取 nixpkgs 中的历史软件包版本                   |
  | CleanSys                     | 扫描并按需清理缓存和构建产物                            |
  | Git                          | 管理版本历史和代码变更                                  |
  | gh                           | 在终端操作 GitHub                                       |
  | OmniDiff                     | 通过官方 Flake 安装，按内容比较文件并提供 Git diff 视图 |
  | rust-overlay | 提供稳定版 Rust、Cargo、Clippy、rustfmt、rust-src 和 rust-analyzer |
  | Bun                          | 运行 JavaScript 和管理 npm 依赖                         |
  | uv                           | 管理 Python 项目、虚拟环境和包                          |
  | Shuck | 通过[官方 Flake](https://github.com/ewhauser/shuck)安装，为 Bash、Zsh 提供语言服务、检查和格式化。 |
  | nu-lint、nufmt | 来自 Nixpkgs，分别检查和格式化 Nushell 脚本。 |
  | BugStalker | 来自 Nixpkgs，命令为 `bs`。为 Mitos 和 Zed 提供 Rust 调试适配器。 |
  | Oxlint                       | 检查 JavaScript 和 TypeScript 代码                      |
  | Oxfmt                        | 格式化 JavaScript、TypeScript 和受支持的配置文件        |
  | Ruff                         | 检查并格式化 Python                                     |
  | ty                           | 检查 Python 类型并提供语言服务                          |
  | nixfmt                       | 格式化 Nix 代码                                         |
  | nix-init | 为自行维护的软件生成 Nix 包草稿，预取哈希并推断依赖 |
  | Fresh                        | 在终端编辑代码和文本                                    |
  | Mitos                        | 默认终端编辑器，命令为 `ms`                             |
  | Zed                          | 在图形界面编辑代码并使用语言服务                        |
  | Tix                          | 提供 Nix 语言服务                                       |
  | VS Code JSON Language Server | 校验 JSON、JSONC 及其 schema                            |
  | rust-analyzer                | 提供 Rust 语言服务                                      |
  | rustfmt                      | 格式化 Rust 代码                                        |
  | Tombi                        | 校验、补全和格式化 TOML                                 |
  | Impression                   | 将系统映像写入可移动磁盘                                |
  | Ventoy | 制作多映像启动盘。`1.1.18` 使用[单版本安装例外](../system/nix.nix)，升级时复核。 |
  | Python                       | 运行 Python 脚本                                        |
  | socat                        | 连接和转发套接字或其他数据流                            |
  | nvtop                        | 在终端查看 GPU 负载                                     |
  | ddcutil                      | 通过 DDC/CI 调整外接显示器                              |
  | libva-utils                  | 检查 VA-API 硬件加速能力                                |
  | Mesa demos                   | 验证 OpenGL 等图形功能                                  |
  | pciutils                     | 列出和检查 PCI 设备                                     |
  | Vulkan Tools                 | 查询和测试 Vulkan 设备                                  |
  | Vulkan Validation Layers     | 检查 Vulkan API 调用                                    |
  | HyperColor                   | 管理受支持设备的显示设置                                |
  | libinput                     | 检查和调试输入设备                                      |

zmx、Hunk、Gitlogue 和 rgx 使用 Nixpkgs 的包。OxSSH 由上游 Flake 的系统模块管理，DNSGlobe 使用上游 Flake 的包。

Python 项目的 uv2nix 与 pyproject.nix 模板用法见[维护手册](maintenance.md#python-项目模板)。

### Mitos、Fresh 与 Zed

Nix、纯文本和 Markdown 默认用 Zed 打开。`EDITOR` 和 `VISUAL` 都设为 `ms`，供
Codex 的终端外部编辑功能使用。Git 和 Pi 直接调用 Mitos。Mitos
使用 `base16_terminal` 跟随终端配色，手动保存时运行配置的格式化与 LSP
代码动作。Fresh
启用输入补全、系统剪贴板、相对行号、软换行、行内诊断和内联提示，状态栏分隔符设为
`""`。

Mitos 高亮当前行，按嵌套层级为括号着色，打开多个缓冲区时显示标签栏。
自动补全延迟为 150 毫秒。持久撤销会在本机保留已保存文件的编辑历史。

  | 语言                  | 语言服务                                                                    | 保存时格式化                                                         |
  | ---                   | ---                                                                         | ---                                                                  |
  | Nix                   | `tix lsp`，Zed 通过 `nil` 入口调用并禁用 `nixd`                             | `nixfmt`                                                             |
  | JSON、JSONC           | VS Code JSON Language Server                                                | Mitos 和 Zed 使用 Prettier，Fresh 使用 Oxfmt                         |
  | Python                | ty、Ruff                                                                    | Ruff                                                                 |
  | Rust                  | rust-analyzer                                                               | Mitos 和 Zed 通过 rust-analyzer 调用 rustfmt，Fresh 直接调用 rustfmt |
  | TOML                  | Tombi                                                                       | Tombi                                                                |
  | JS、JSX、TS、TSX | 三个编辑器使用 vtsls 和 Oxlint。Mitos 和 Zed 应用安全修复，Zed 同时整理导入 | Oxfmt |
  | Bash、Zsh | Mitos 和 Fresh 的 `bash` 以及 Zed 的 `Shell Script` 由 `shuck server` 提供服务 | Shuck |
  | Nushell | 三个编辑器使用 `nu --lsp` 和 `nu-lint --lsp` | `nufmt --stdin` |
  | Markdown              | Fresh、Zed 和 Mitos 使用 `panache lsp`                                      | Panache                                                              |
  | HTML、CSS、SCSS、YAML | 沿用对应编辑器的语言支持                                                    | Mitos 使用 Prettier，Fresh 使用 Oxfmt                                |

Mitos 和 Zed 使用 Clippy 检查 Rust。Zed 的任务面板提供工作区检查、测试和 Flake 求值。
Zed 通过内置的 `bash-language-server` 入口启动 Shuck。ast-grep 保留为独立的
结构化搜索和重写工具。Nushell 使用 Zed 的 `nu` 和 `nu-lint` 扩展。

Rust 调试使用 [BugStalker DAP](https://github.com/godzie44/BugStalker/blob/v0.4.7/doc/DAP.md)。
先用 `cargo build` 生成含调试信息的程序。Mitos 的 `binary` 模板选择该文件。
Zed 启用 `bugstalker-dap` 扩展，在项目的 `.zed/debug.json` 中按实际程序名配置启动目标。

```json
[
  {
    "label": "Debug Rust",
    "adapter": "bugstalker-dap",
    "request": "launch",
    "program": "$ZED_WORKTREE_ROOT/target/debug/my-app"
  }
]
```

各编辑器的语言覆盖见 [Mitos](../editor/mitos.nix)、[Fresh](../editor/fresh.nix)
和 [Zed](../editor/zed.nix)。

新仓库使用 `main`，分支按最近提交排序。`git pull` 只允许快进，分叉时手动选择合并或变基。
交互式变基启用 autosquash。Git 和 GitHub CLI 使用 Mitos，GitHub CLI 默认使用 HTTPS，已有的主机偏好和 Git 远程地址会保留。
Git 通过 OmniDiff 执行 `git difftool`。Git 启用
`rerere`、`fetch.prune`、`zdiff3` 和 `push.autoSetupRemote`。

Home Manager 安装 `gh`，由 `programs.gh.gitCredentialHelper` 为 GitHub 和 Gist
的 HTTPS 连接配置凭据助手。首次登录运行 `gh auth login`。若提示是否由 `gh` 配置
Git，选择跳过。Wayland 会话通过 `wl-clipboard-rs` 的 `wl-copy`
复制设备代码。[Git 模块](../apps/git.nix)

## AI 与会话工具

  | 工具                | 配置与使用                                                                                                                                                |
  | ---                 | ---                                                                                                                                                       |
  | Herdr               | 安装桌面端、TUI 和会话运行时 `herdr-core`（`hc`）。TUI 使用 `terminal` 主题，TUI 与运行时均使用 Nushell。                                                 |
  | Codex               | 编程 Agent。Home Manager 生成配置并启用 Herdr 会话钩子。                                                                                                  |
  | Antigravity CLI     | Google 的终端编程 Agent。首次运行 `agy` 按提示登录，`Ctrl+G` 调出 Mitos。 [CLI 设置](https://antigravity.google/docs/cli/using/)                          |
  | Pi                  | 可扩展的终端编程 Agent。使用 `system` 主题，默认为 OpenRouter 的 `openrouter/free`，通过 Bun 安装声明的 npm 扩展。账号凭据由用户管理。                    |
  | Agent Browser | 由 `llm-agents` 提供命令行工具，供 Pi 的独立浏览器扩展调用。 |
  | Chrome DevTools MCP | 将浏览器调试接口提供给 Agent。用于 Kitesurf 桥接，关闭使用统计、CrUX 查询和更新检查。                                                                                                  |
  | Kitesurf            | 为 Agent 提供浏览器自动化。Codex、Antigravity CLI 和 Pi 共用 Home Manager 声明的 MCP 服务，Pi 由 MCP Adapter 读取 `~/.config/mcp/mcp.json`。 |
  | Vibex               | 上游 Flake 提供的 Agent 工作台。                                                                                                                          |
  | Gas City            | 编排和管理多个 Agent。安装 `pkgs.gascity`，命令为 `gc`。                                                                                                  |
  | Delta               | 提供代码审阅和 Agent 协作工作台。`pkgs.zed-delta` 提供 CLI 和桌面入口。                                                                                   |

Herdr 开启 Agent 恢复、pane 历史和 Kitty 图片协议。退出客户端（`Ctrl+B` 后按
`Q`）保留后台进程。Herdr 服务重启后按已保存的会话引用接续对话，也可回放 pane 的
屏幕历史。图片显示取决于 Agent 的终端识别。[Herdr
会话恢复](https://herdr.dev/docs/session-state/)

Home Manager 随 Herdr 安装 Codex 的会话钩子、Pi 的扩展，并把
Antigravity CLI 的 `PreInvocation` 钩子合并到全局
`hooks.json`，保留其他命名钩子。 切换配置后在 Herdr pane 里重新打开
Agent。Antigravity CLI 需发送第一条提示， Herdr 才会记录对话 ID。可在 `agy` 中用
`/hooks` 查看已加载的钩子。 [Herdr
集成文档](https://herdr.dev/tui/docs/integrations/)

### Agent 工具

执行[系统切换](maintenance.md#后续构建)时，Home Manager 会注册用户级 skills 和
MCP 服务。切换完成后，新会话即可读取配置。

[Skills 模块](../apps/agent-skills.nix) 使用由 `flake.lock` 锁定的来源，
为 Codex、Antigravity CLI 和 Pi 安装同一份清单。清单来自
kusold、Agent Browser、Compound Engineering 和 iuliandita。
不同来源的技能重名时，求值会报错。Compound Engineering 的目录按 `SKILL.md` 发现，其余来源显式选择。

[MCP 模块](../apps/agent-mcp.nix) 通过 `programs.mcp.servers` 声明
Nia、[MCP-NixOS](issues.md#mcp-nixos-的-fastmcp-测试失败)、Parallel、GitHub MCP Server 和 Kitesurf。
Nia 和 GitHub 使用 stdio 代理，
优先读取 `NIA_API_KEY` 和 `GITHUB_MCP_TOKEN`，未设置时分别读取[用户凭据文件](maintenance.md#mcp-凭据)。
Codex 的配置显式将这两个环境变量分别传给对应代理。Parallel 可以匿名连接。

### Pi 扩展

  | 扩展                               | 用途                                                                                                                                 |
  | ---                                | ---                                                                                                                                  |
  | `billion-context`                  | 长会话上下文管理                                                                                                                     |
  | `pi-observational-memory`          | 将会话内容整理为可延续的记忆                                                                                                         |
  | `pi-lens`                          | 提供语言服务、诊断和代码反馈                                                                                                         |
  | `pi-subagents@0.90.0`              | 调用子 Agent，配置位于 `~/.pi/agent/pi-subagents/config.json`。[nicobailon/pi-subagents](https://github.com/nicobailon/pi-subagents) |
  | `pi-web-access@0.48.0`             | 搜索和获取网页资料。[nicobailon/pi-web-access](https://github.com/nicobailon/pi-web-access)                                          |
  | `@juicesharp/rpiv-todo`            | 管理会话待办                                                                                                                         |
  | `pi-mcp-adapter`                   | 加载 MCP 服务并提供 `/mcp-adapter`                                                                                                   |
  | `@narumitw/pi-starship`            | 使用 Starship 渲染 Pi 状态栏                                                                                                         |
  | `pi-agent-browser-native`          | 使用 `agent-browser` 操作独立浏览器会话，配置位于 `~/.pi/config/pi-agent-browser-native/config.json`                                 |
  | `pi-control-surfbird-for-kitesurf` | 使用 Kitesurf 的 Surfbird 浏览器会话，配置位于 `~/.pi/agent/surfbird.json`                                                           |

[Pi 模块](../apps/pi.nix)声明扩展清单和核心设置。可用 `pi list`
查看启用及固定版本的包，仓库来源可在
`~/.pi/agent/npm/node_modules/pi-subagents/package.json` 的 `repository`
核对。扩展各自读取独立配置。激活时把仓库的信任声明合并到 Pi 的
`trust.json`，保留用户已有的其他条目。Pi Starship 的覆盖文件是
`~/.pi/agent/pi-starship.toml`。CometAPI 模型目录由用户维护在
`~/.pi/agent/models.json`，凭据由 Pi 的登录流程管理。支持推理的模型逐项声明
`reasoning: true`，Pi 默认从 `medium` 开始。[Pi
模型配置](https://docs.pi.dev/latest/models)

## 系统与网络工具

  | 工具                         | 用途                                                                                             |
  | ---                          | ---                                                                                              |
  | NetBird                      | 连接私有组网并管理路由，提供桌面托盘                                                             |
  | sing-box                     | 提供 TUN 代理、DNS 和分流，按流量类别选择对应分组                                                |
  | OxSSH | 由 `oxsshd` 提供远程登录，见[网络与端口](system.md#网络与端口) |
  | NetworkManager、iwd          | 分别管理网络连接和 Wi-Fi                                                                         |
  | systemd-resolved、Chrony     | 分别提供系统 DNS 解析和网络校时                                                                  |
  | nftables                     | 管理防火墙规则                                                                                   |
  | HushMic、LSP Plugins | [原生音频图](system.md#音频处理)使用 DPDFNet LADSPA、压缩器和限幅器，按应用选择设备 |
  | PipeWire、WirePlumber、rtkit | 分别提供音视频服务、会话路由和实时调度权限                                                       |
  | GVFS、GNOME Keyring          | 分别接入文件系统后端和保存会话密钥                                                               |
  | fwupd                        | 管理设备固件更新                                                                                 |
  | run0                         | 以授权身份运行系统管理命令                                                                       |
  | Flatpak                      | 管理沙箱化桌面应用                                                                               |
  | Scrutiny、InfluxDB 2         | 分别监控磁盘 SMART 健康和存储时序数据。见[监听地址](system.md#网络与端口)                        |
  | Podman、containerd           | Podman 使用普通用户的 API 套接字，见[容器开发](maintenance.md#容器开发)，containerd 配置了 gVisor 的 `runsc` 运行时                            |
  | BuildKit                     | 提供 `buildctl` 和 `buildkitd`，需要时启动构建守护进程                                           |
  | gVisor                       | 为容器提供隔离运行时                                                                             |
  | Cloud Hypervisor             | 运行轻量虚拟机                                                                                   |
  | systemd-oomd、zram-generator | 分别处理内存压力和配置压缩内存交换空间                                                           |
  | Home Manager                 | 声明和管理用户应用与配置                                                                         |
  | Disko                        | 声明磁盘布局                                                                                     |
  | EYD                          | 开机按清单保留根卷文件，将其余内容移到 `/oldroot`。见 [根目录与持久化](system.md#根目录与持久化) |
  | Tribuchet | 通过 Determinate Nix 的外部构建器分发 Linux 构建任务。见[部署与排查](maintenance.md#tribuchet) |
  | Determinate Nix、nix-ld      | 分别管理 Nix 软件环境和运行需要通用动态链接器的程序                                              |

### 功耗管理

system76-power 管理 CPU 功耗，通过 `org.freedesktop.UPower.PowerProfiles` 接入
Noctalia 的省电、平衡和性能档位。`power-profiles-daemon` 已关闭。 [Noctalia
功耗档位](https://docs.noctalia.dev/noctalia/v5.6.0/ipc/system-controls/#power-profile)

RX 9070 XT 启用 AMD OverDrive，LACT 可读取和调整显卡功耗设置。CoolerControl
管理受支持的机箱和 CPU 风扇，显卡风扇使用固件默认曲线。[CoolerControl GPU
文档](https://docs.coolercontrol.org/devices/gpus)

## 软件取舍

桌面工具缺少可用 Nix 包时，也核对 Flathub 和上游发行的 x86_64 Flatpak。
接入后将应用移到对应的已安装清单。

  | 项目                              | 取舍                                                                                                                                                                                                                                                                                     |
  | ---                               | ---                                                                                                                                                                                                                                                                                      |
  | Ki / Helix 编辑范式               | 编辑上更偏好 Ki 的范式。由于支持 Ki 模式的应用很少，Zed 保留 Helix 模式，Nushell 使用内置 Vi 模式，不额外绑定按键。                                                                                                                                                                                       |
  | OMG                               | 目前没有 nixpkgs 包，也没有可用的 Flake，Rust 工具链由 rust-overlay 提供。                                                                                                                                                                                                                               |
  | d4s                               | Docker 和 Compose 的终端管理器。当前未找到可用的 Nixpkgs 包或 Flake，暂不安装。[上游](https://github.com/jr-k/d4s)                                                                                                                                                                       |
  | fsend                             | 点对点文件传输。当前未找到可用的 Nixpkgs 包或 Flake，暂不安装。[上游](https://github.com/polius/fsend)                                                                                                                                                                                   |
  | Wakezilla                         | Wake-on-LAN 工具。当前未找到可用的 Nixpkgs 包或 Flake，暂不安装。包可用后只安装工具。[上游](https://github.com/guibeira/wakezilla)                                                                                                                                                       |
  | Markraft                          | 轻量 Markdown 便签，上游仅发布 macOS 版本。[官网](https://markraft.app/)                                                                                                                                                                                                                 |
  | LAPSE                             | 上游未提供 Flake，锁定的 Nixpkgs 未收录，暂不安装。[上游](https://github.com/Schwponaco-org/lapse)                                                                                                                                                                                       |
  | OpenGrep                          | 锁定的 Nixpkgs 未收录。官方 `v2.2.0` Flake 在 Apple Silicon 上求值失败。OPAM 引用了未固定提交的 Git 依赖，且锁定的 OPAM 源缺少所需的 `ocaml-base-compiler.5.5.1`，使用 `--impure` 仍无法完成依赖解算。暂不安装。[官方 Flake](https://github.com/opengrep/opengrep/blob/v2.2.0/flake.nix) |
  | Sidelight                         | 目前没有可用的 Flake，暂不安装。                                                                                                                                                                                                                                                         |
  | nix-grpc-store                    | 当前采用 Tribuchet 分发构建任务，未部署额外的 store 服务。                                                                                                                                                          |
  | Snix / Determinate Nix            | 使用 Determinate Nix 管理 Nix CLI 和 daemon。Snix 仍在开发，暂不能接管 Flake 构建、系统切换和 daemon。 [Snix 项目状态](https://snix.dev/about/)                                                                                                                                          |
  | Watt / system76-power             | 当前用 system76-power。Watt 提供 Noctalia 所需 D-Bus 接口的 PR 仍待合入。 [Watt PR #138](https://github.com/NotAShelf/watt/pull/138)                                                                                                                                                     |
  | EYD、Preservation                 | 采用 EYD 的原生 initrd 模块自动清理 Bcachefs 根目录。Preservation 管理指定路径的持久化，自动清理根卷需要另配重置机制                                                                                                                                                                     |
  | Open PDF Studio v3                | 目标是使用 v3。v3 仍在开发，当前用官方 Flake 提供的 Open PDF Studio。 [v3 上游仓库](https://github.com/OpenAEC-Foundation/open-pdf-studio-v3)                                                                                                                                            |
  | Hyperjump JSON Language Server    | 使用 VS Code JSON Language Server，等待锁定的 nixpkgs 提供 Hyperjump                                                                                                                                                                                                                     |
  | all-smi                           | 未找到可用的 Nixpkgs 包或 Flake，继续使用 nvtop。[all-smi](https://github.com/lablup/all-smi)                                                                                                                                                                                            |
  | Glanvu                            | 暂无 nixpkgs 包，当前采用 Loupe                                                                                                                                                                                                                                                          |
  | BetterOffice                      | 目前只有 SDK，没有桌面应用，暂不安装                                                                                                                                                                                                                                                     |
  | Home Assistant + SMART Sniffer    | Home Assistant 已在 Nixpkgs，SMART Sniffer 集成与代理仍缺可用的 Nixpkgs 包或 Flake，继续使用 Scrutiny + InfluxDB 2。[SMART Sniffer](https://github.com/DAB-LABS/smart-sniffer)                                                                                                           |
  | FluxDown | 上游提供 Linux AppImage、DEB、Arch 包和归档，当前无 Flake、Nixpkgs 或可用 Flatpak，NixOS 暂不安装。Darwin 使用 brew-nix。[上游发行](https://github.com/zerx-lab/FluxDown/releases) |
  | 字体                              | 方正可变悠黑的授权和可固定 Nix 来源尚未确认，当前采用 思源黑体 VF → Chiron Hei HK VF；西文使用 Roboto Flex → Google Sans Flex → Inter                                                                                                                                                    |
  | Hickory DNS                       | 当前由 NetworkManager 与 systemd-resolved 管理系统 DNS，代理流量按 sing-box 的 DNS 规则处理                                                                                                                                                                                              |
  | Meta oomd / MetaOOM               | 没有可用 Nix 包，当前采用 systemd-oomd + zram-generator                                                                                                                                                                                                                                  |
  | Cassotis、Rime 万象及独立语法模型 | `rime-wanxiang` 已入库，仍需独立语法模型。当前采用 Fcitx5 + Rime Ice，等待可复现的模型来源                                                                                                                                                                                               |
  | Spacedrive 2.x                    | 当前用 Luciole 和 Yazi，待验证 2.x 的目录浏览和索引                                                                                                                                                                                                                                      |
  | 系统基础组件                      | 沿用 glibc、应用默认分配器、systemd、journald 和 udev，保持桌面、Steam 和系统服务兼容                                                                                                                                                                                                    |
  | Lumi                              | 暂未找到 Nixpkgs 包、官方 Flake 或可直接引入的社区包，暂不安装。[Lumi](https://letlumi.com/)                                                                                                                                                                                             |
  | Fono                              | 暂未找到 Nixpkgs 包、官方 Flake 或可直接引入的社区包，暂不安装。[Fono](https://fono.page/)                                                                                                                                                                                               |
  | Screenpipe                        | 锁定的 Nixpkgs 中，`screen-pipe` 0.1.48 标记为 `broken`。暂未找到可引入的新版官方或社区 Flake，暂不安装。将来采用时默认手动启动。[Nixpkgs 包定义](https://github.com/NixOS/nixpkgs/blob/08188e72276848880a783b2a36619fe3766f3173/pkgs/by-name/sc/screen-pipe/package.nix)                |
  | AMD Radeon Image Sharpening       | AMDGPU 与 Mesa RADV 提供 Linux 图形驱动，Vulkan 游戏的对比度自适应锐化由 [vkBasalt CAS](#amd-图像锐化) 提供。[AMD RIS](https://www.amd.com/en/products/software/adrenalin/radeon-image-sharpening.html)                                                                                  |
  | NVIDIA RTX Video                  | 本机使用 AMD RX 9070 XT，RTX Video 需要 NVIDIA RTX GPU。视频超分可用已有的 [mpv ArtCNN](#mpv-与媒体播放)。[RTX Video SDK](https://developer.nvidia.com/rtx-video-sdk)                                                                                                                    |

### SotF 校准与原生 PipeWire 音频图

SotF Systemwide v0.7.23 已发布 Linux x86_64 和 ARM64 版本。x86_64 归档包含
`10-sotf-virtual-sink.conf`、`sotf-daemon` 和 systemd 用户服务。选择 **SotF
Virtual** 作为输出后，daemon 通过 PipeWire 读取该 sink 的 monitor，应用 SotF
插件图，再送到物理设备。目标主机上的延迟、设备切换和恢复行为仍待验证。
当前锁定的 Nixpkgs、两个 SotF 上游仓库和 Flathub 未找到合适的声明式安装入口。
暂不安装 Systemwide 守护进程。输入增强和输出限幅由[原生音频图](system.md#音频处理)提供。
[Systemwide 发布](https://github.com/pierreaubert/sotf-systemwide/releases/tag/v0.7.23) ·
[Linux 后端](https://github.com/pierreaubert/sotf-systemwide/tree/v0.7.23#platform-support)

- **输出**。用 SotF RoomEQ 或 AutoEQ 离线生成校准结果。RoomEQ CLI 的
  `--export-format pipewire` 可生成 `filter-chain` 配置。FIR 卷积使用导出的
  脉冲响应 WAV，纳入声明时一并固定文件，并核对采样率和通道映射。日常图在校准后
  接 LSP Limiter，需要空间音频时再加入 SOFA 节点。 [RoomEQ
  CLI](https://github.com/pierreaubert/sotf/blob/v0.7.23/site/src/content/docs/guides/roomeq-cli.md#export-formats)
  · [PipeWire
  filter-chain](https://docs.pipewire.org/page_module_filter_chain.html)

[dev]: issues.md#devenv-的-nix-git-api-构建回归
