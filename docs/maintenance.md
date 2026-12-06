# 维护与部署

[返回 README](../README.md)

## 打包与兼容

本仓库使用包参数和模块选项完成适配。nixpkgs 仍提供其自身的上游构建适配。

| 位置 | 用途 |
| --- | --- |
| [`flake.nix`](../flake.nix) | JustRay 通过 `overrideModAttrs` 设置 Go 模块代理为 `goproxy.cn`，并以 `vendorHash` 固定依赖。[JustRay #43](https://github.com/luynrs/justray/issues/43) |
| [`flake.nix`](../flake.nix) devShell | 使用 mold 链接器 |
| [`apps/desktop.nix`](../apps/desktop.nix) | 为 Blender 启用 ROCm |
| [`system/input.nix`](../system/input.nix) | 给 fcitx5-rime 提供 Rime Ice 数据并声明默认 schema |
| [`system/fonts.nix`](../system/fonts.nix) | 固定上游字体文件 |

## 已知问题与排查

- **Noctalia**。旧用户状态可能覆盖声明项，Umbriel Companion 可能遇到 Shell API 版本差异。远程机器挂起后锁屏时钟偶尔消失，可热加载恢复。[Noctalia #5444](https://github.com/noctalia-dev/noctalia/issues/5444)
- **JustRay**。首次运行用 `a` 导入订阅、`m` 切换 TUN，回车连接。遇到 `tcp: unsupported header type: multi` 时可换用 sing-box JSON 或 Clash YAML。
- **GPU**。本机尚未声明 RX 9070 XT 的 PCI 地址。远程 Greeter 和 Umbriel 使用 Intel 渲染，应用可使用 NVIDIA offload。mpv 和视频壁纸由运行环境自动选择解码设备，Flatpak 和容器的设备访问需从实际运行环境核对。
- **Steam**。《艾尔登法环》的中文候选和大屏姓名框仍待定位。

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
