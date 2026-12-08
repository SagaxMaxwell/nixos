# 维护

- [返回 README](../README.md)
- 新机先装 `preinstall`。它复用完整系统的基础配置，提供磁盘挂载、登录、联网和 Lix。Disko 在 Live 阶段通过 `#disko` 调用。从内置盘启动后再构建完整系统。

## 安装

- **Live 控制台｜开启 SSH**。已经连上时跳过。

  ```sh
  passwd
  sudo systemctl start sshd
  ip -br addr
  ```

- **Mac｜复制仓库**。替换 `<repository>` 和 `<live-ip>`，保留引号。

  ```sh
  scp -r '<repository>' 'nixos@<live-ip>:/home/nixos/nixos'
  ```

- **Live SSH｜进入 Lix**。

  ```sh
  export NIX_CONFIG="experimental-features = nix-command flakes"
  cd /home/nixos/nixos
  ls flake.nix system/disk.nix
  sudo modprobe bcachefs
  nix shell nixpkgs#lix --command bash
  ```

- **Lix Bash｜确认磁盘**。按型号和序列号认盘。下列命令以实操确认的 `/dev/nvme0n1` 为例。

  ```sh
  export NIX_CONFIG="experimental-features = nix-command flakes pipe-operator"
  lsblk -o PATH,TYPE,SIZE,MODEL,SERIAL,FSTYPE,MOUNTPOINTS
  ```

- **预览**。

  ```sh
  nix run path:/home/nixos/nixos#disko -- --mode destroy,format,mount --dry-run --argstr diskDevice /dev/nvme0n1 /home/nixos/nixos/system/disk.nix
  ```

- **分区**。只在确认备份和目标盘后执行。此命令清空整盘。已经分区且文件系统可用时，用 `--mode mount` 挂载。实操中若只需修复数据分区，应先查清状况，保留 EFI 分区。

  ```sh
  sudo env "NIX_CONFIG=$NIX_CONFIG" "$(command -v nix)" run path:/home/nixos/nixos#disko -- --mode destroy,format,mount --argstr diskDevice /dev/nvme0n1 /home/nixos/nixos/system/disk.nix
  ```

- **检查挂载**。确认四个 Bcachefs 挂载点和 EFI 分区都在 `/mnt` 下，再继续。

  ```sh
  findmnt -R /mnt -o TARGET,FSTYPE
  ```

- **设置密码**。这里设置装好后 `maxwell` 的登录密码。

  ```sh
  sudo install -d -m 0700 /mnt/persist/secrets
  nix shell nixpkgs#mkpasswd --command mkpasswd -m yescrypt | sudo install -m 0600 /dev/stdin /mnt/persist/secrets/maxwell-password
  sudo test -s /mnt/persist/secrets/maxwell-password
  ```

- **预安装**。独立服务在 SSH 断开后仍继续运行。

  ```sh
  sudo systemd-run --unit=nixos-preinstall --remain-after-exit \
    --setenv="NIX_CONFIG=$NIX_CONFIG" \
    --setenv="PATH=$(dirname "$(command -v nix)"):/run/current-system/sw/bin:/usr/bin:/bin" \
    "$(command -v nixos-install)" --root /mnt \
    --flake 'path:/home/nixos/nixos#preinstall' --no-root-passwd
  ```

- **看日志**。成功时会显示 `installation finished!`。

  ```sh
  sudo journalctl -fu nixos-preinstall
  ```

- **保留 Wi‑Fi**。只在 Live 使用已保存的 Wi‑Fi 时执行。

  ```sh
  sudo install -d -m 0700 /mnt/persist/etc/NetworkManager/system-connections
  sudo cp -a /etc/NetworkManager/system-connections/. /mnt/persist/etc/NetworkManager/system-connections/
  ```

- **确认并启动**。把仓库留在新系统中，或启动后重新复制。核对系统代际和 EFI 启动项后，从内置盘启动。

  ```sh
  ls -l /mnt/nix/var/nix/profiles/system
  sudo ls /mnt/boot/loader/entries
  ```

## 后续构建

- 用 `maxwell` 登录，从仓库目录确认联网。

  ```sh
  systemctl is-active NetworkManager sshd
  ```

- **首次构建前准备 sing-box 配置**。首次下载或更新配置哈希时使用。已登录 GitHub 可跳过 `gh auth login`。

  ```sh
  nix shell nixpkgs#gh
  gh auth login
  airport_dir=$(mktemp -d)
  gh api -H 'Accept: application/vnd.github.raw+json' 'repos/SagaxMaxwell/airport/contents/airport-linux.json?ref=main' > "$airport_dir/airport-linux.json"
  nix hash file "$airport_dir/airport-linux.json"
  ```

- 文件哈希与 [sing-box 模块](../system/sing-box.nix) 一致后，将配置加入 Nix store，再移除临时文件。

  ```sh
  nix-store --add-fixed sha256 "$airport_dir/airport-linux.json"
  rm "$airport_dir/airport-linux.json"
  rmdir "$airport_dir"
  ```

- **构建完整系统**。

  ```sh
  nixos-rebuild build --flake path:.#maxwells-nixos
  ```

- **构建成功后切换**。

  ```sh
  nixos-rebuild switch --flake path:.#maxwells-nixos --elevate=run0
  ```

## 备用镜像

- Live 缺少 Bcachefs 驱动时，在 x86_64 Linux 构建机的仓库目录构建。用 `result/iso/` 下的 ISO 启动目标机。

  ```sh
  export NIX_CONFIG="experimental-features = nix-command flakes"
  nix shell nixpkgs#lix --command bash
  ```

- 在新开的 Lix Bash 中构建。

  ```sh
  export NIX_CONFIG="experimental-features = nix-command flakes pipe-operator"
  nix build path:.#installer
  ```

## 排查

- **Bcachefs 启动报 EBUSY**。在 systemd-boot 选中 NixOS，按 `e`，把 `maxwell.keep-root` 加到内核参数末尾，仅跳过这次根子卷重置。仍失败时回到 Live 读取启动日志，保留现有分区。
- [系统设置](system.md) · [问题记录](issues.md)
