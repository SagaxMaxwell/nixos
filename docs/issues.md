# 问题记录

[返回 README](../README.md)

## 待验证与限制

  | 问题               | 当前状态与复核                                                                                                 |
  | ---                | ---                                                                                                            |
  | Steam · 艾尔登法环 | 中文候选窗和大屏模式姓名框分别复测。                                                                           |
  | sing-box 私有配置  | 匿名构建读取私有配置可能返回 HTTP 404。需要时按[维护步骤](maintenance.md#私有配置下载失败)导入固定哈希的文件。 |

## 图形会话启动

  | 现象                                                                                      | 当前配置与复核                                                                                                                                                                                                                                     |
  | ---                                                                                       | ---                                                                                                                                                                                                                                                |
  | Fcitx5 在 Wayland 显示变量发布前启动，无法切换输入法                                      | [Umbriel 模块](../desktop/umbriel.nix)关闭 XDG 自启动生成器，将桌面应用交给 `general.autostart`。Steam 用 `steam` 命令启动，已有日志确认时序。冷启动后复核输入法切换。                                                                             |
  | Ringboard 在合成器就绪前重试，HyperColor 和 Ringboard 过早拉起 `graphical-session.target` | [Ringboard](../desktop/ringboard.nix) 和 [HyperColor](../desktop/hypercolor.nix) 改用 `umbriel-session.target`。Ringboard 服务端随 `default.target` 启动，监听器直接运行。冷启动后检查用户服务日志。上游提供会话目标和直接启动选项后复核这些覆盖。 |

## 持久化迁移

旧根卷重置流程曾遇到 Bcachefs `EBUSY` 和子卷删除阻塞。现用 EYD
移动根卷文件，实机复核挂载和状态保留。两次故障的因果关系仍未确认。[Bcachefs
#1041](https://github.com/koverstreet/bcachefs-tools/issues/1041) · [PR
#724](https://github.com/koverstreet/bcachefs-tools/pull/724)

## pahole 1.32 与 Rust 模块的 BTF 生成

Claw 的 CachyOS 7.3.9 先后在 `rnull_mod.ko` 和 `rcpufreq_dt.ko` 上报错，
`resolve_btfids` 找不到 `.BTF.1`。Clang LTO 合并编译单元时，原版 pahole 1.32
可能因首个单元是 Rust 而过滤整组调试信息，连同应保留的 C 类型一起丢弃。
参见 [nix-cachyos-kernel #115](https://github.com/xddxdd/nix-cachyos-kernel/issues/115)。

[内核配置](../system/cachyos.nix)仅对 CachyOS 工具链中的 pahole 1.32 应用
[CachyOS 的 0002、0003 补丁](https://github.com/CachyOS/CachyOS-PKGBUILDS/tree/59206964dfd738385e689716ac7da1f0ee75a336/pahole)，
修复合并单元的语言选择和跨单元类型引用。保留 Rust、Distributed ThinLTO、
CFI 和模块 BTF，两个驱动均按模块启用。

Claw 的混合语言最小样本和两项补丁回归测试已通过。2026-12-29 确认 Claw 已启动
`7.4.0-cachyos-lto`，根卷使用 Bcachefs 1.40.2。`rnull_mod` 和 `rcpufreq_dt`
两个模块都包含 `.BTF` 节，未测试加载这两个驱动。
升级 pahole 后不会自动沿用这两份补丁。待锁定版本包含等效修复，移除临时覆盖，
确认两个模块都能生成 BTF、Bcachefs 能加载且根卷正常启动后关闭此项。

## Nixpkgs 兼容包

[overlay](../overlays.nix) 从 `nixpkgs-compat` 取 devenv 和 MCP-NixOS，
共用提交 `1e69be93f90631933f1b6cb823bc985c152d2575`。更新主 Nixpkgs 后，
逐项移除覆盖并在 x86_64-linux 验证。最后一项通过后删除兼容输入并刷新锁文件。

### devenv 的 Nix Git API 构建回归

主 Nixpkgs 的 devenv 2.4.0 依赖 `nix-fetchers` 2.35。使用 libgit2 2.0.0
编译时，`git-utils.cc` 找不到 `git_status_list`、`git_status_foreach_ext` 等接口。
兼容包沿用 devenv 2.4.0 和 libgit2 1.9.7。复核 Home Manager 构建和 Nushell 自动激活。

### MCP-NixOS 的 FastMCP 测试失败

MCP Python SDK 1.30.0 的 OAuth 客户端数据新增 `issuer` 字段。FastMCP 3.4.7
的 `test_storage_data_structure` 快照缺少 `issuer: None`，导致 MCP-NixOS
及引用它的客户端配置构建失败。兼容包保留 MCP-NixOS 3.0.2 和 FastMCP 3.4.7，
使用 SDK 1.29.0。复核主源的 FastMCP 测试、MCP-NixOS 构建和客户端工具发现。

## 上游维护状态

- vkBasalt 仍用于 Vulkan 画面后处理。截至 2026-12-27，GitHub 仓库未归档，
  最新发行版仍是 2023 年 7 月的 v0.3.2.10。维护状态待上游确认。
  [发行记录](https://github.com/DadSchoorse/vkBasalt/releases/tag/v0.3.2.10)
