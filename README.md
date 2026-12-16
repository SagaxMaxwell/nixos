# NixOS 配置

这套配置提供 `nixosConfigurations.maxwells-nixos`（`x86_64-linux`），使用 NixOS unstable、CachyOS 内核、Umbriel 和 Noctalia。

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
| [`flake.nix`](flake.nix) / [`flake.lock`](flake.lock) | 本机、`installer` 镜像与 `bcachefs-installer` 配置、检查项及输入锁定 |
| [`overlays.nix`](overlays.nix) | 软件包来源与打包配置 |
| [`configuration.nix`](configuration.nix) / [`home.nix`](home.nix) | NixOS 系统模块和 Home Manager 用户模块的入口 |
| [`hardware-configuration.nix`](hardware-configuration.nix) | 本机硬件探测结果和 initrd 驱动 |
| [`system/base.nix`](system/base.nix) / [`system/disk.nix`](system/disk.nix) / [`system/persistence.nix`](system/persistence.nix) | 系统兼容基线、Disko 布局与 NVMe 调度器、EYD 持久化和密码哈希路径 |
| [`system/boot.nix`](system/boot.nix) / [`system/kernel.nix`](system/kernel.nix) | systemd-boot、开机清理临时目录和 CachyOS 内核 |
| [`system/nix.nix`](system/nix.nix) | Determinate Nix、Store 清理、二进制缓存和 nix-ld |
| [`system/tribuchet.nix`](system/tribuchet.nix) | Tribuchet hub、worker 和 NetBird 接入 |
| [`system/network.nix`](system/network.nix) / [`system/sing-box.nix`](system/sing-box.nix) | 主机名、网络与 DNS、OpenSSH、NetBird 和 sing-box |
| [`system/hardware.nix`](system/hardware.nix) / [`system/monitoring.nix`](system/monitoring.nix) | GPU、功耗、固件刷新、Scrutiny、InfluxDB 和日志 |
| [`system/memory.nix`](system/memory.nix) | zram、THP、NUMA 平衡与 systemd-oomd |
| [`system/audio.nix`](system/audio.nix) / [`system/flatpak.nix`](system/flatpak.nix) | PipeWire 与实时调度、Flatpak 软件源和应用 |
| [`system/locale.nix`](system/locale.nix) / [`system/input.nix`](system/input.nix) | 时区与区域设置、Fcitx5 和 Rime |
| [`system/fonts.nix`](system/fonts.nix) / [`system/54-font-families.conf`](system/54-font-families.conf) | 系统字体与 Fontconfig 字体回退 |
| [`system/shell.nix`](system/shell.nix) / [`system/users.nix`](system/users.nix) | 默认登录 Shell、用户账号和 run0 |
| [`system/gaming.nix`](system/gaming.nix) / [`system/virtualisation.nix`](system/virtualisation.nix) | Steam、Gaming Mode 和虚拟化 |
| [`apps/desktop.nix`](apps/desktop.nix) / [`apps/terminal.nix`](apps/terminal.nix) | 通用桌面应用、图片及文档关联、Wayland 剪贴板工具、Ghostty 和终端工具 |
| [`apps/zen.nix`](apps/zen.nix) / [`apps/mpv.nix`](apps/mpv.nix) / [`apps/tabularis.nix`](apps/tabularis.nix) | Zen 浏览器、mpv 与视频关联、Tabularis 外观 |
| [`apps/development.nix`](apps/development.nix) / [`apps/git.nix`](apps/git.nix) | 开发工具、Bun、Git 和 GitHub CLI 凭据助手 |
| [`apps/pi.nix`](apps/pi.nix) / [`apps/agents.nix`](apps/agents.nix) / [`apps/herdr.nix`](apps/herdr.nix) | Pi 与扩展、Codex、Claude Code、gptme、Gas City、共享 MCP 和 Herdr 会话集成 |
| [`editor/fresh.nix`](editor/fresh.nix) / [`editor/zed.nix`](editor/zed.nix) | 编辑器、主题、语言工具和 Zed 文本关联 |
| [`noctalia/default.nix`](noctalia/default.nix) / [`noctalia/umbriel.nix`](noctalia/umbriel.nix) | 桌面模块入口、门户、Umbriel 布局、输出和会话自启 |
| [`noctalia/shell.nix`](noctalia/shell.nix) / [`noctalia/plugins.nix`](noctalia/plugins.nix) | Noctalia 外观、状态栏、锁屏和插件 |
| [`noctalia/greeter.nix`](noctalia/greeter.nix) / [`noctalia/luciole.nix`](noctalia/luciole.nix) / [`noctalia/ringboard.nix`](noctalia/ringboard.nix) | 登录界面、文件管理与选择器、剪贴板服务 |
