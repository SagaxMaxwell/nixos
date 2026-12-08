# 问题记录

[返回 README](../README.md)

| 编号 | 问题 | 当前状态 | 待验证 |
| --- | --- | --- | --- |
| 01 | OmniDiff 0.6.0 在 `x86_64-linux` 上构建失败。启用 `RUSTONIG_SYSTEM_LIBONIG` 后，`onig_sys` 找不到 `pkg-config`。 | 本机锁定到上一次使用的提交 `b69f2313a1d5`。上游修复尚未确认。 | 使用当前 nixpkgs 在 Linux 上单独构建锁定的版本。 |
| 02 | Anytype Heart 0.51.7 链接失败。cgo 拒绝 `libtantivy_go.a` 中的 `.llvmbc` 段。 [上游问题 #595725](https://github.com/NixOS/nixpkgs/issues/595725) | 修复已合并。本机 Anytype 单独锁定到修复提交 `67821ab60ed4`。 [修复 PR #594545](https://github.com/NixOS/nixpkgs/pull/594545) | 在 Linux 上构建当前锁定的版本。系统的 nixpkgs 包含修复且验证通过后，移除独立锁定。 |
| 03 | 远程主机曾在开机时将系统时间设为 2021 年，随后网络不可用。时间偏差过大时，sing-box 的 TLS 连接可能失败。 | 暂不调整启动顺序。最近一次开机中，sing-box 在 Chrony 完成首次校时前已启动，随后时钟同步成功。RTC 时间异常或直连 NTP 不可达时，故障仍可能复发。 | 复发时核对开机初始 RTC、Chrony 的直连 NTP 源和 sing-box 的 TLS 日志。 |
| 04 | Noctalia 锁屏 | 远程机器从挂起恢复后，锁屏时钟偶尔消失，热加载可恢复。[上游 #5444](https://github.com/noctalia-dev/noctalia/issues/5444) | 更新后复测挂起与恢复 |
| 05 | Noctalia 用户状态、Umbriel Companion | 旧用户状态可能覆盖声明配置，Companion 可能遇到 Shell API 版本差异 | 区分本地状态覆盖和版本兼容问题 |
| 06 | Steam · 艾尔登法环 | 中文候选和大屏姓名框仍待定位 | 分别复测输入法候选窗和姓名框 |
| 07 | RX 9070 XT | 本机配置仍未声明显卡 PCI 地址 | 核对实际 PCI 地址和应用渲染设备 |
| 08 | sing-box 私有配置冷下载 | 远程 Nix 求值下载私有 `airport-linux.json` 超时。当前锁定快照可从远程 Nix store 读取 | 更新快照后验证从空缓存直接认证下载 |
| 09 | NetBird · iPhone 出口 | 此前 iPhone 选 NixOS 为出口时，Safari 域名查询曾经失败，其他流量仍可能可用 | 用当前 NetBird 和 sing-box 配置复测出口 DNS 与转发 |
| 10 | OpenGrep 2.1.0 的源码 Flake 在纯求值时报 `opam-nix` Git 依赖没有明确的提交 SHA。 | 暂用同版本的 [官方 Linux x86_64 发布文件](https://github.com/opengrep/opengrep/releases/tag/v2.1.0)，由 overlay 校验 SHA-256 并安装。 | 上游修复后确认源码 Flake 能纯求值并构建，再考虑恢复。 |
