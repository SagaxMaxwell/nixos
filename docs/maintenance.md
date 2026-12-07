# 维护与部署

[返回 README](../README.md)

## 打包与兼容

本仓库使用包参数和模块选项完成适配。nixpkgs 仍提供其自身的上游构建适配。

| 位置 | 用途 |
| --- | --- |
| [`flake.nix`](../flake.nix) devShell | 使用 mold 链接器 |
| [`apps/desktop.nix`](../apps/desktop.nix) | 为 Blender 启用 ROCm |
| [`system/input.nix`](../system/input.nix) | 给 fcitx5-rime 提供 Rime Ice 数据并声明默认 schema |
| [`system/fonts.nix`](../system/fonts.nix) | 固定上游字体文件 |

## 排查

远程 Greeter 和 Umbriel 使用 Intel 渲染，应用可使用 NVIDIA offload。mpv 和视频壁纸由运行环境自动选择解码设备，Flatpak 和容器的设备访问需从实际运行环境核对。问题记录模板见 [Issues](issues.md)。

## 部署与检查

先在仓库目录检查配置并构建。

```sh
nix flake check --all-systems --no-build
nix build --no-link .#checks.x86_64-linux.noctalia-config .#checks.x86_64-linux.umbriel-config
nixos-rebuild build --flake .#nixos
```

确认构建成功后执行 `nixos-rebuild switch --flake .#nixos --elevate=run0`。

显式构建两个检查项会生成 Noctalia TOML，并运行 Umbriel 的原生配置验证器。普通 Git flake 需要先 `git add` 新文件，工作树检查可使用 `path:.`。

需要更新锁定的输入时运行 `nix flake update`，回退系统代际用 `nixos-rebuild switch --rollback --no-reexec --elevate=run0`。更换机器时应重新生成并核对硬件配置和磁盘 UUID。远程笔记本保留自己的硬件、显示输出和显卡策略。

Rime 配置更新后可用 `systemctl --user restart app-org.fcitx.Fcitx5@autostart.service` 重载输入法。

## sing-box 配置来源

[系统模块](../system/sing-box.nix)在 Nix 求值时从私有 `SagaxMaxwell/airport` 的 `main` 分支读取 `airport-linux.json`，校验 `sha256` 后交给原生 `services.sing-box.settings`。

远端文件更新后，用 `nix hash file airport-linux.json` 计算已发布文件的哈希，更新模块并重建系统。服务仍由 systemd 开机启动。面板地址为 `http://127.0.0.1:9091/dashboard/`。

创建仅授权该仓库、权限为 `Contents: Read-only` 的 [fine-grained token](https://github.com/settings/personal-access-tokens/new)，由执行求值的用户保存在权限为 `0600` 的 netrc 文件中。下方是文件格式。

```netrc
machine raw.githubusercontent.com
  login SagaxMaxwell
  password <TOKEN>
```

执行 `nix flake check` 或 `nixos-rebuild` 时，为命令附加 `--option netrc-file "$HOME/.config/nix/airport.netrc"`。GitHub token 保存在 netrc，下载的 JSON 会进入本机 Nix store，其中的节点凭据可被本机其他用户读取。

## 现有问题记录

| 项目 | 现象或当前状态 | 待验证 |
| --- | --- | --- |
| Noctalia 锁屏 | 远程机器从挂起恢复后，锁屏时钟偶尔消失，热加载可恢复。[上游 #5444](https://github.com/noctalia-dev/noctalia/issues/5444) | 更新后复测挂起与恢复 |
| Noctalia 用户状态、Umbriel Companion | 旧用户状态可能覆盖声明配置，Companion 可能遇到 Shell API 版本差异 | 区分本地状态覆盖和版本兼容问题 |
| Steam · 艾尔登法环 | 中文候选和大屏姓名框仍待定位 | 分别复测输入法候选窗和姓名框 |
| RX 9070 XT | 本机配置仍未声明显卡 PCI 地址 | 核对实际 PCI 地址和应用渲染设备 |
| sing-box 私有配置冷下载 | 远程 Nix 求值下载私有 `airport-linux.json` 超时。当前锁定快照可从远程 Nix store 读取 | 更新快照后验证从空缓存直接认证下载 |
| NetBird · iPhone 出口 | 此前 iPhone 选 NixOS 为出口时，Safari 域名查询曾经失败，其他流量仍可能可用 | 用当前 NetBird 和 sing-box 配置复测出口 DNS 与转发 |
