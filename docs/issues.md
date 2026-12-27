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

## Bcachefs 与 CachyOS 内核

锁定的 CachyOS `latest` 为 7.4.0，当前 Nixpkgs 的 Bcachefs 1.39.7 外部模块 将
7.4 及以上标记为 `broken`。桌面主机使用 Bcachefs
根卷，求值时必须有受支持的内核模块。 单独停用 sing-box
做诊断时，桌面整机求值停在此处。保留 CachyOS 7.4.0， 等待 Nixpkgs 中的 Bcachefs
模块支持后再复测整机和 initrd。 安装镜像使用 6.18.68，求值已通过。

## 上游维护状态

- vkBasalt 仍用于 Vulkan 画面后处理。截至 2026-12-27，GitHub 仓库未归档，
  最新发行版仍是 2023 年 7 月的 v0.3.2.10。维护状态待上游确认。
  [发行记录](https://github.com/DadSchoorse/vkBasalt/releases/tag/v0.3.2.10)
