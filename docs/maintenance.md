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

## 已知问题与排查

- **Noctalia**。旧用户状态可能覆盖声明项，Umbriel Companion 可能遇到 Shell API 版本差异。远程机器挂起后锁屏时钟偶尔消失，可热加载恢复。[Noctalia #5444](https://github.com/noctalia-dev/noctalia/issues/5444)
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

## sing-box 配置来源

[系统模块](../system/sing-box.nix)在 sing-box 启动前读取私有 `SagaxMaxwell/airport` 的 `main` 分支。首次部署前，确保 `airport-linux.json` 已提交到该分支，并在 GitHub 创建仅授权该仓库、权限为 `Contents: Read-only` 的 [fine-grained token](https://github.com/settings/personal-access-tokens/new)。

在 NixOS 主机上将 token 写入仅 root 可读的文件。下面的命令会提示输入，终端不会回显。

```sh
run0 install -d -m 0700 /etc/airport
run0 bash -c 'umask 077; read -rsp "GitHub token: " token && test -n "$token" && printf "%s\n" "$token" > /etc/airport/github-token; result=$?; printf "\n"; exit "$result"'
```

服务在每次启动时下载并使用已安装的内核校验。校验成功后原子替换 `/etc/sing-box/config.json`，权限为 `0440`。下载或校验失败时沿用上一次的配置，首次没有可用配置时服务启动失败。更新 `main` 后可用 `run0 systemctl restart sing-box` 提前拉取，查看日志用 `journalctl -u sing-box -b`。面板地址为 `http://127.0.0.1:9091/dashboard/`。
