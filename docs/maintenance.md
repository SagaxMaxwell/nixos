# 维护

[返回 README](../README.md)

## 安装

安装默认使用可联网的 Live 环境。使用 Disko、Bcachefs 和 EYD，从 Live 直接安装完整系统。

- **Live 控制台｜开启 SSH**。已经连上时跳过。

  ```sh
  passwd
  sudo systemctl start sshd
  ip -br addr
  ```

- **Mac｜复制仓库**。替换 `<repository>` 和 `<live-ip>`，保留引号。

  ```sh
  scp -r '<repository>' 'nixos@<live-ip>:/home/nixos/nixos'
  ssh 'nixos@<live-ip>'
  ```

- **Live SSH｜进入 Lix**。以下安装命令在同一个 SSH 会话中执行。

  ```sh
  export NIX_CONFIG="experimental-features = nix-command flakes pipe-operator"
  cd /home/nixos/nixos
  sudo modprobe bcachefs
  nix shell nixpkgs#lix --command bash
  ```

- **Lix Bash｜确认磁盘**。按型号和序列号认盘。下列命令以实操确认的 `/dev/nvme0n1` 为例。

  ```sh
  lsblk -o PATH,TYPE,SIZE,MODEL,SERIAL,FSTYPE,MOUNTPOINTS
  ```

- **预览**。

  ```sh
  nix run path:/home/nixos/nixos#disko -- \
    --mode destroy,format,mount \
    --dry-run \
    --argstr diskDevice /dev/nvme0n1 \
    /home/nixos/nixos/system/disk.nix
  ```

- **分区**。确认备份与目标盘后执行，命令会清空整盘。已有可用文件系统时改用 `--mode mount`。仅修复数据分区时先核对状态并保留 EFI。

  ```sh
  sudo env "NIX_CONFIG=$NIX_CONFIG" "$(command -v nix)" run path:/home/nixos/nixos#disko -- \
    --mode destroy,format,mount \
    --argstr diskDevice /dev/nvme0n1 \
    /home/nixos/nixos/system/disk.nix
  ```

- **检查挂载**。确认四个 Bcachefs 挂载点和 EFI 分区都在 `/mnt` 下，再继续。

  ```sh
  findmnt -R /mnt -o TARGET,FSTYPE
  ```

- **硬件配置**。仓库已提交本机的 `hardware-configuration.nix`。换用其他硬件时重新生成，并用 `/mnt/etc/nixos/hardware-configuration.nix` 覆盖仓库中的同名文件。分区和挂载点由 Disko 声明，生成时跳过文件系统。

  ```sh
  nixos-generate-config --root /mnt --no-filesystems
  cp /mnt/etc/nixos/hardware-configuration.nix /home/nixos/nixos/hardware-configuration.nix
  ```

- **设置密码**。这里设置装好后 `maxwell` 的登录密码。

  ```sh
  sudo install -d -m 0700 /mnt/persist/secrets
  nix shell nixpkgs#mkpasswd --command mkpasswd -m yescrypt \
    | sudo install -m 0600 /dev/stdin /mnt/persist/secrets/maxwell-password
  sudo grep -q '^\$y\$' /mnt/persist/secrets/maxwell-password
  ```

- **安装**。SSH 断开后，安装服务仍会继续。

  ```sh
  sudo systemd-run --unit=nixos-install-full --remain-after-exit \
    --setenv="NIX_CONFIG=$NIX_CONFIG" \
    --setenv="PATH=$(dirname "$(command -v nix)"):/run/current-system/sw/bin:/usr/bin:/bin" \
    "$(command -v nixos-install)" --root /mnt \
    --flake 'path:/home/nixos/nixos#maxwells-nixos' --no-root-passwd
  ```

- **看日志**。成功时会显示 `installation finished!`。

  ```sh
  sudo journalctl -fu nixos-install-full
  ```

- **保留 Wi‑Fi**。只在 Live 使用已保存的 Wi‑Fi 时执行。

  ```sh
  sudo install -d -m 0700 /mnt/etc/NetworkManager/system-connections
  sudo cp -a /etc/NetworkManager/system-connections/. /mnt/etc/NetworkManager/system-connections/
  ```

- **确认并启动**。把仓库留在新系统中，或启动后重新复制。核对系统代际和 EFI 启动项后，从内置盘启动。

  ```sh
  ls -l /mnt/nix/var/nix/profiles/system
  ls /mnt/boot/loader/entries
  ```

- **重启**。把缓存写入磁盘后再重启，避免安装结果丢失。

  ```sh
  sudo sync
  sudo reboot
  ```

## 后续构建

- **从旧持久化模块迁移**。首次启动 EYD 前，先备份，并从 Live 挂载现有系统到 `/mnt`。将旧 `/mnt/persist/etc` 和 `/mnt/persist/var` 中仍使用的状态迁回 `/mnt/etc` 和 `/mnt/var`。核对冲突文件及权限，尤其是机器 ID、SSH 主机密钥和网络配置。密码哈希继续留在 `/mnt/persist/secrets`。

- 用 `maxwell` 登录，从仓库目录确认联网。

  ```sh
  systemctl is-active NetworkManager sshd
  ```

- **构建完整系统**。

  ```sh
  nixos-rebuild build --flake path:.#maxwells-nixos
  ```

- **构建成功后切换**。

  ```sh
  nixos-rebuild switch --flake path:.#maxwells-nixos --elevate=run0
  ```

  用 `path:.` 而不是 `git+file:.`：激活走 `run0`，root 的 `PATH` 里没有 `git`，Lix 取 HEAD 时以 exit code 254 失败。`path:` 不走 Git，也不需要先把改动提交。若必须用 `git+file:`，先给 root 的 `PATH` 加上 `git` 所在目录。

## 备用镜像

- Live 缺少 Bcachefs 驱动时，在 x86_64 Linux 构建机的仓库目录构建。用 `result/iso/` 下的 ISO 启动目标机。

  ```sh
  export NIX_CONFIG="experimental-features = nix-command flakes pipe-operator"
  nix shell nixpkgs#lix --command bash
  ```

- 在新开的 Lix Bash 中构建。

  ```sh
  nix build path:.#installer
  ```

- **首次切换备份**。首次切换时，Home Manager 把冲突的本地文件备份为 `*.hm-backup`。仅存在于备份里的设置需要按需补入 Nix。此仓库启用了 `overwriteBackup`，同名旧备份会被覆盖。

## 排查

- **Bcachefs 启动失败**。在 systemd-boot 选上一代可启动的系统，核对失败代际的内核和 initrd 日志。故障发生在挂载根卷前时，日志可能未保存。

### 安装期间找不到 derivation

- 安装使用目标系统的 Nix store，即 `/mnt/nix/store`，不是 Live 环境的 store。安装结束后在 Live 里直接运行 `nix log` 或 `nix build` 会报找不到 derivation。查询目标 store 时加 `--store /mnt`，把 `<derivation>` 换成报错里的 `.drv` 路径。读取日志不需要提权。

  ```sh
  nix log --store /mnt '<derivation>'
  ```

- 需要重建同一产物时用 `nix build`。写入 `/mnt/nix/store` 需要权限，沿用安装时的环境变量。

  ```sh
  sudo env "NIX_CONFIG=$NIX_CONFIG" "$(command -v nix)" build --store /mnt '<derivation>^out' -L --no-link
  ```

### 私有配置下载失败

- 若安装或构建报错无法读取私有 `airport-linux.json`，在报错的机器上运行以下命令，再重试安装或构建。已登录 GitHub 可跳过 `gh auth login`。已启用 Home Manager 的系统通过声明式凭据助手使用 GitHub HTTPS。 [GitHub CLI 配置](apps.md#终端与开发工具)

  ```sh
  nix shell nixpkgs#gh --command bash
  gh auth login
  airport_dir=$(mktemp -d)
  airport_rev='740244c9255375a8019ce08d9cd116b50462db2e'
  gh api -H 'Accept: application/vnd.github.raw+json' \
    "repos/SagaxMaxwell/airport/contents/airport-linux.json?ref=$airport_rev" \
    > "$airport_dir/airport-linux.json"
  nix hash file "$airport_dir/airport-linux.json"
  ```

- 文件哈希与 [sing-box 模块](../system/sing-box.nix) 一致后，将配置加入 Nix store，再移除临时文件。

  ```sh
  nix-store --add-fixed sha256 "$airport_dir/airport-linux.json"
  rm "$airport_dir/airport-linux.json"
  rmdir "$airport_dir"
  ```

其他故障见 [问题记录](issues.md)。
