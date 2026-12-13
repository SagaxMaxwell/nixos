# 问题记录

[返回 README](../README.md)

## 待验证与限制

| 问题 | 当前状态与复核 |
| --- | --- |
| Steam · 艾尔登法环 | 中文候选窗和大屏模式姓名框分别复测。 |
| sing-box 私有配置 | 匿名构建读取私有配置可能返回 HTTP 404。需要时按[维护步骤](maintenance.md#私有配置下载失败)导入固定哈希的文件。 |
| NetBird · iPhone 出口 | iPhone 选 NixOS 为出口时，Safari 曾出现 DNS 查询失败。用当前 NetBird 和 sing-box 配置复测 DNS 与转发。 |
| OpenGrep | 源码 Flake 曾因 `opam-nix` 的 Git 依赖缺少明确提交而无法纯求值，当前安装固定哈希的官方 Linux 二进制。源码通过纯求值、构建和运行验证后再切换。[打包配置](../overlays.nix) · [OpenGrep v2.1.0](https://github.com/opengrep/opengrep/releases/tag/v2.1.0) |
| Irlume | 官方模块缺少指纹登录后的 GNOME Keyring 令牌交接，服务保持关闭。上游接通会话规则后，复测 `greetd` 冷登录。[上游 NixOS 指南](https://github.com/archledger/irlume/blob/55b972e35d23fc942459209c31594c65a78889fb/docs/user/NIXOS.md#keyring-unlock) · [PR #849](https://github.com/archledger/irlume/pull/849) |

## 图形会话启动

| 现象 | 当前配置与复核 |
| --- | --- |
| Fcitx5 在 Wayland 显示变量发布前启动，无法切换输入法 | [Umbriel 模块](../noctalia/umbriel.nix)关闭 XDG 自启动生成器，将桌面应用交给 `general.autostart`。Steam 用 `steam` 命令启动，已有日志确认时序。冷启动后复核输入法切换。 |
| Ringboard 在合成器就绪前重试，HyperColor 和 Ringboard 过早拉起 `graphical-session.target` | [Ringboard](../noctalia/ringboard.nix) 和 [HyperColor](../system/hardware.nix) 改用 `umbriel-session.target`。Ringboard 服务端随 `default.target` 启动，监听器直接运行。冷启动后检查用户服务日志。上游提供会话目标和直接启动选项后复核这些覆盖。 |

## 持久化迁移

旧根卷重置流程曾遇到 Bcachefs `EBUSY` 和子卷删除阻塞。现用 EYD 移动根卷文件，实机复核挂载和状态保留。两次故障的因果关系仍未确认。[Bcachefs #1041](https://github.com/koverstreet/bcachefs-tools/issues/1041) · [PR #724](https://github.com/koverstreet/bcachefs-tools/pull/724)
