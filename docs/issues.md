# 问题记录

[返回 README](../README.md)

默认跟进上游最新版。因故障临时固定提交或版本时，记录原因、固定值和解除条件。常规 Flake 锁文件及发行包校验值由配置维护。

| 编号 | 问题 | 当前状态 | 待验证 |
| --- | --- | --- | --- |
| 01 | OmniDiff：主 nixpkgs 的 Cargo hook 强制链接系统 Oniguruma，上游 Flake 缺少 Linux 构建依赖 `pkg-config` | 旧提交 `b69f2313a1d5` 仍会失败。现用 [v0.7.0 · `1bbad2446059`](https://github.com/ivankovic/omnidiff/releases/tag/v0.7.0) 和它自带的 nixpkgs 锁定，overlay 补 `pkg-config` 和 `oniguruma`。已报[上游 #136](https://github.com/ivankovic/omnidiff/issues/136) | 在 Linux 单独构建并运行。上游补齐依赖后，移除 overlay 的构建输入并验证能否恢复共享 nixpkgs |
| 02 | Anytype Heart 0.51.7 链接失败。cgo 拒绝 `libtantivy_go.a` 中的 `.llvmbc` 段。 [上游问题 #595725](https://github.com/NixOS/nixpkgs/issues/595725) | 修复已合并。本机 Anytype 单独锁定到修复提交 `67821ab60ed4`。 [修复 PR #594545](https://github.com/NixOS/nixpkgs/pull/594545) | 主 nixpkgs 包含修复后，验证其最新 Anytype 可构建并启动，再移除独立输入。 |
| 03 | 远程主机曾在开机时将系统时间设为 2021 年，随后网络不可用。时间偏差过大时，sing-box 的 TLS 连接可能失败。 | sing-box 先于 Chrony 完成校时，随后同步成功。启动顺序沿用现有配置，RTC 或直连 NTP 异常时仍可能复发。 | 复发时核对开机初始 RTC、Chrony 的直连 NTP 源和 sing-box 的 TLS 日志。 |
| 04 | Noctalia 锁屏 | 远程机器从挂起恢复后，锁屏时钟偶尔消失，热加载可恢复。[上游 #5444](https://github.com/noctalia-dev/noctalia/issues/5444) | 更新后复测挂起与恢复 |
| 06 | Steam · 艾尔登法环 | 中文候选和大屏姓名框仍待定位 | 分别复测输入法候选窗和姓名框 |
| 08 | sing-box 私有配置冷下载 | 使用 `gh` 下载，校验哈希后加入 Nix store。已验证锁定文件在缓存中时，裸 URL 可以求值 | 在干净的 Linux 主机验证首次下载与构建 |
| 09 | NetBird · iPhone 出口 | 此前 iPhone 选 NixOS 为出口时，Safari 域名查询曾经失败，其他流量仍可能可用 | 用当前 NetBird 和 sing-box 配置复测出口 DNS 与转发 |
| 10 | OpenGrep 2.1.0 的源码 Flake 在纯求值时报 `opam-nix` Git 依赖没有明确的提交 SHA。 | 暂用同版本的 [官方 Linux x86_64 发布文件](https://github.com/opengrep/opengrep/releases/tag/v2.1.0)，由 overlay 校验 SHA-256 并安装。 | 最新源码 Flake 能纯求值、构建并运行后，移除固定发行文件的包装。 |
| 11 | 旧根卷重置流程曾出现 Bcachefs `EBUSY` 和子卷删除阻塞 | 已改用 EYD 移动根卷文件，停用旧的子卷删除脚本。删除调用栈与 [上游 #1041](https://github.com/koverstreet/bcachefs-tools/issues/1041) 一致，见 [PR #724](https://github.com/koverstreet/bcachefs-tools/pull/724) | 实机验证挂载后清理根目录及状态保留。早先 `EBUSY` 与删除阻塞的因果关系仍未确认 |
