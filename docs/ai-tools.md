# Agent 与会话工具

[返回 README](../README.md)

| 工具 | 配置与使用 |
| --- | --- |
| Herdr | nixpkgs 提供桌面应用 `herdr-app`、会话运行时 `hc` 和 TUI `herdr`。TUI 使用 `terminal` 主题，桌面应用使用自身默认外观，TUI 和 `hc` 均使用 Nushell。iOS 可经 SSH 接入 `herdr-core`。 |
| Codex | Home Manager 生成配置并启用 Herdr 会话钩子。 |
| Pi | 使用 `system` 主题，默认为 OpenRouter 的 `openrouter/free`，通过 Bun 安装声明的 npm 扩展，加载 Herdr 会话扩展。账号凭据由用户管理。 |
| Kitesurf | Codex 使用 `chrome-devtools-mcp` 连接 `wss://kitesurf.dev/devtools/browser`，可用 `/mcp` 查看。CLI 可用 `kitesurf --playground --mode=ansi https://example.com` 试用。Pi 可通过 `.pi/mcp.json` 或 `~/.pi/agent/mcp.json` 接入同一个桥接器。 |
| Vibex | 上游 Flake 提供的 Agent 工作台。 |
| Gas City | 安装 `pkgs.gascity`，命令为 `gc`。 |
| Delta | `pkgs.zed-delta` 提供 CLI 和桌面入口。 |

Herdr 开启 Agent 恢复、pane 历史和 Kitty 图片协议。退出客户端（`Ctrl+B` 后按 `Q`）保留后台进程，可恢复布局、受支持的 Agent 会话和屏幕历史。图片显示取决于 Agent 的终端识别。版本由 Nix 管理。[Herdr 会话恢复](https://herdr.dev/docs/session-state/)
