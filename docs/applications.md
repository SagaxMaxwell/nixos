# 应用与开发环境

[返回 README](../README.md)

## 桌面应用

| 应用 | 当前配置 |
| --- | --- |
| Kitab Reader | 默认打开 PDF、EPUB、FB2、MOBI、DjVu、XPS/OXPS 和已关联的漫画格式 |
| ibisOffice / Flectar Mail | ibisOffice 默认打开 DOCX、XLSX 和 PPTX。Flectar Mail 提供邮件客户端 |
| Loupe / PdfCraft | Loupe 打开常见图片格式，PdfCraft 用于 PDF 编辑和批注 |
| Tabularis | nixpkgs 安装。Home Manager 生成 `$XDG_CONFIG_HOME/tabularis/config.json`，启用 `followSystemTheme` |
| Anytype / Mission Center | Anytype 的账户与同步在应用内管理，Mission Center 用于系统监控 |
| Blender | 启用 ROCm，Cycles 设备在应用内选择 HIP |
| Steam / Epic Games Launcher | Steam 启用 GameMode、Gamescope、MangoHud，另装 Faugus Launcher 和 ProtonUp-rs。Epic Games Launcher 由 nixpkgs 安装，包支持 `x86_64-linux` |

### Zen Beta

通过上游 Home Manager 模块安装 Zen Beta，并设为系统默认浏览器。

策略禁用应用内更新和默认浏览器检查，安装 AdGuard AdBlocker，将 Google 设为默认搜索引擎。

Home Manager 管理 `profiles.ini`，默认档和目录均为 `zen-nix`。页面间距由只读的 `user.js` 设为 0，外部链接进入最近使用的工作区。外链路由由上游模块在激活时写入 Zen 自己维护的 `zen-space-routing.jsonlz4`。

### mpv

mpv 是已声明视频格式的默认应用。使用 `hwdec = "auto"`、`vo = "gpu-next"`、`gpu-api = "auto"`，视频外背景不透明度为 0.8。关闭内置 OSC，由 `uosc` 提供播放界面。

| 功能 | 软件包 |
| --- | --- |
| 界面与缩略图 | `uosc`、`thumbfast` |
| 跳过赞助片段 | `sponsorblock-minimal` |
| 片头、回顾与片尾 | `smartskip` |
| 静音跳过与加速 | `skipsilence` |
| 字幕同步 | `autosubsync-mpv` |
| 同步观影 | `syncplay` |
| 超分着色器 | `anime4k` |
| 桌面媒体控制 | `mpris` |

Anime4K 提供可用的着色器资源，实际启用取决于播放器配置。

## 终端与开发工具

Ghostty 默认打开 Nushell。Ghostty 与 Zed 使用浅色 GitHub Dark Dimmed、深色 IR Black，背景不透明度为 0.8，开启背景模糊。Fresh 的 `terminal` 主题跟随终端前景、背景和 ANSI 色板。

Ghostty 和 Zed 各自声明终端字体回退顺序，当前均为 Monaspace Neon Var → Cascadia Code NF → Maple Mono NF → Maple Mono NF CN → Recursive → Sarasa Mono SC → Sarasa Term SC。

| 类别 | 软件和集成 |
| --- | --- |
| Shell | Nushell、Bash、Starship、devenv（Nushell 集成） |
| 文件与文本 | `lsr`、`broot`、`mcat`、`ast-grep`、`fd`、`ripgrep`、Yazi |
| 网络与 Nix | `resterm`、`sendme`、`zstd`、`nix-output-monitor`、`nix-tree`、`mvs` |
| 日常工具 | Atuin、bottom、zoxide、tealdeer、Ringboard、Impression、Ventoy |
| 开发 | Rustup、Bun、uv、gh、OpenGrep、OmniDiff |

### Fresh 与 Zed

Nix、纯文本和 Markdown 默认用 Zed 打开。Fresh 是 `EDITOR`、`VISUAL`、Git 和 Pi 使用的终端编辑器。启用输入补全、系统剪贴板、相对行号、软换行、行内诊断和内联提示，状态栏分隔符设为 `""`。

| 语言 | 语言服务 | 保存时格式化 |
| --- | --- | --- |
| Nix | `tix lsp`，Zed 通过 `nil` 入口调用并禁用 `nixd` | `nixfmt` |
| JSON、JSONC | Fresh 自动启动 VS Code JSON Language Server，启用语法和 schema 校验 | Fresh 使用 Oxfmt |
| Python | ty、Ruff | Ruff |
| Rust | rust-analyzer | Fresh 使用 rustfmt |
| TOML | Tombi | Tombi |
| JS、TS 和 Web 文件 | Zed 的 JS、JSX、TS、TSX 使用 Oxc 扩展 | Oxfmt，具体文件类型见 [Fresh](../editor/fresh.nix) 和 [Zed](../editor/zed.nix) |

Tix 使用 nixpkgs 原始包和默认配置。OmniDiff 是 `git difftool` 的默认工具。Git 启用 `rerere`、`fetch.prune`、`zdiff3` 和 `push.autoSetupRemote`。
