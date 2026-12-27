# 维护

[返回 README](../README.md)

## 安装

安装使用本仓库构建的 [Determinate Nix 安装镜像](#安装镜像)。使用 Disko、Bcachefs
和 EYD，从 Live 直接安装完整系统。安装镜像关闭 NixOS 的 Btrfs 文件系统支持。

开始分区前先确认目标系统能够求值。当前锁定组合的桌面配置受 [Bcachefs
内核兼容性](issues.md#bcachefs-与-cachyos-内核)限制。安装镜像使用的内核
以及镜像本身的求值结果见同一记录。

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

- **Live SSH｜准备安装**。以下安装命令在同一个 SSH 会话中执行。

  ```sh
  cd /home/nixos/nixos
  sudo modprobe bcachefs
  ```

- **Live SSH｜确认磁盘**。按型号和序列号认盘。下列命令以实操确认的
  `/dev/nvme0n1` 为例。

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

- **分区**。确认备份与目标盘后执行，命令会清空整盘。已有可用文件系统时改用
  `--mode mount`。仅修复数据分区时先核对状态并保留 EFI。

  ```sh
  sudo "$(command -v nix)" run path:/home/nixos/nixos#disko -- \
    --mode destroy,format,mount \
    --argstr diskDevice /dev/nvme0n1 \
    /home/nixos/nixos/system/disk.nix
  ```

- **检查挂载**。确认四个 Bcachefs 挂载点和 EFI 分区都在 `/mnt` 下，再继续。

  ```sh
  findmnt -R /mnt -o TARGET,FSTYPE
  ```

- **硬件配置**。换用其他硬件时重新探测，按生成结果更新仓库的
  `hardware-configuration.nix` 中的架构和 initrd 驱动。微码与 KVM 在 [CPU
  模块](../system/cpu.nix)声明，分区和挂载点由 Disko 声明。

  ```sh
  nixos-generate-config --root /mnt --no-filesystems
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

- **确认并启动**。把仓库留在新系统中，或启动后重新复制。核对系统代际和 EFI
  启动项后，从内置盘启动。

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

- **从旧持久化模块迁移**。首次启动 EYD 前，先备份，并从 Live 挂载现有系统到
  `/mnt`。将旧 `/mnt/persist/etc` 和 `/mnt/persist/var` 中仍使用的状态迁回
  `/mnt/etc` 和 `/mnt/var`。核对冲突文件及权限，尤其是机器 ID、SSH
  主机密钥和网络配置。密码哈希继续留在 `/mnt/persist/secrets`。

- 用 `maxwell` 登录，从仓库目录确认联网。

  ```sh
  systemctl is-active NetworkManager sshd
  ```

- **构建完整系统**。

  ```sh
  nixos-rebuild build --flake .#maxwells-nixos
  ```

- **构建成功后切换**。

  ```sh
  nixos-rebuild switch --flake .#maxwells-nixos --elevate run0
  ```

  `--elevate run0` 指定提权方式。

- **Flake 文件范围**。日常从 Git 工作区使用 `.#`，新增模块先用
  `git add --intent-to-add <文件>` 让 Flake 识别。使用 `path:.#…`
  时会读取整个目录， 先确认目录内没有明文凭据或私有配置。

- **配置检查**。用 `nix flake check --no-build` 求值。在 `x86_64-linux` 上运行
  `nix flake check` 构建检查产物，包括 Disko 布局和 Umbriel、Noctalia 配置。
  使用 `nix fmt` 格式化 Nix 文件。

- **首次切换备份**。首次切换时，Home Manager 把冲突的本地文件备份为
  `*.hm-backup`。仅存在于备份里的设置需要按需补入 Nix。此仓库启用了
  `overwriteBackup`，同名旧备份会被覆盖。

## 检查公共配置

修改公共配置时，与 Darwin 仓库中对应的文件逐项比较，并同步适用于两套系统的变更。
两个仓库可以分别检出和求值。

- 规范：`docs/nix-style.md`
- Agent
  与会话：`apps/agent-mcp.nix`、`apps/agent-skills.nix`、`apps/herdr.nix`、`apps/pi.nix`
- 编辑器：`editor/fresh.nix`、`editor/mitos.nix`

## 更新官方 Flatpak bundle

Kitab Reader、ibisOffice 和 Flectar Mail 的官方 x86_64 bundle 文件名含版本号。
在 `flake.nix` 手工换成新附件地址并保留 `file+` 前缀，再运行
`nix flake update <输入名>`，刷新 `kitab-bundle`、`ibis-office-bundle` 或
`flectar-mail-bundle`。 Nix 将内容哈希写入 `flake.lock`。

## 更新 sing-box 配置

[sing-box 模块](../system/sing-box.nix) 同时固定 `airport-linux.json`
的提交和文件哈希。更新时选定已验收的仓库提交，把实际文件的哈希一并填入模块。下载和计算哈希见
[私有配置下载失败](#私有配置下载失败)。切换前用目标主机实际的 sing-box
核心校验， 即使 JSON 通过了其 `$schema` 对应版本的检查。

配置版本与 sing-box 内核分别更新。构建后在目标主机复核 TUN、DNS 和
HTTPS，再确认实际需要的代理或 API 监听。

## Tribuchet

首次部署时，在上述系统构建完成后、切换前生成 mTLS 凭据。CA
私钥和工作节点私钥只保存在 `/persist/tribuchet`，已有凭据时跳过初始化。

```sh
tribuchet="$PWD/result/sw/bin/tribuchet"
run0 install -d -m 0755 /persist/tribuchet
run0 install -d -m 0700 /persist/tribuchet/ca
run0 "$tribuchet" ca init --dir /persist/tribuchet/ca
run0 "$tribuchet" ca issue maxwells-nixos --dir /persist/tribuchet/ca
run0 install -m 0644 /persist/tribuchet/ca/maxwells-nixos.crt /persist/tribuchet/ca/hub.crt
run0 install -m 0600 /persist/tribuchet/ca/maxwells-nixos.key /persist/tribuchet/ca/hub.key
run0 "$tribuchet" ca issue local-worker --dir /persist/tribuchet/ca
run0 install -m 0644 /persist/tribuchet/ca/ca.crt /persist/tribuchet/ca.crt
run0 install -m 0644 /persist/tribuchet/ca/local-worker.crt /persist/tribuchet/worker.crt
run0 install -m 0600 /persist/tribuchet/ca/local-worker.key /persist/tribuchet/worker.key
```

切换后用 `journalctl -b -u tribuchet-hub -u tribuchet-worker` 检查注册。其他
worker 通过 NetBird 连接 `https://maxwells-nixos:7437`，在 worker
上将主机名解析到本机的 NetBird 地址。为每台 worker 单独签发证书，分发 CA
证书及该 worker 自己的证书和私钥。常规 `nixos-rebuild` 沿用默认 Nix
构建路径。[上游接入文档](https://github.com/Mic92/tribuchet/tree/bec60936beecddf39bb9a77894e0a23a3abd8eaf#workers)

## 安装镜像

在装有 Determinate Nix 的 x86_64 Linux 构建机上执行。用 `result/iso/` 下的 ISO
启动目标机。

```sh
nix build path:.#installer
```

## SSH 解锁桌面

在连接端使用 OpenSSH 或 OxSSH，以已经登录桌面的同一账号连接 NixOS。将示例中的
`<NixOS-IP>` 换成目标主机的地址，任选一个客户端。

```sh
ssh 'maxwell@<NixOS-IP>' /run/current-system/sw/bin/unlock-screen
oxssh 'maxwell@<NixOS-IP>' /run/current-system/sw/bin/unlock-screen
```

[Noctalia 模块](../desktop/shell.nix)提供 `unlock-screen`。命令通过 logind
选择该账号的 Wayland 图形会话，请求 Noctalia 解锁。 使用 SSH 和 logind
的原有认证与权限。主机挂起时需先唤醒，图形会话需已登录。
[loginctl](https://www.freedesktop.org/software/systemd/man/latest/loginctl.html)

## 排查

- **内核切换后**。启动新代际，再检查调度器、功耗驱动和网络参数。

  ```sh
  uname -r
  systemctl status scx_loader
  cat /sys/devices/system/cpu/amd_pstate/status
  sysctl net.ipv4.tcp_congestion_control net.core.default_qdisc net.mptcp.enabled kernel.numa_balancing
  cat /sys/kernel/mm/transparent_hugepage/hugepages-64kB/enabled
  lsblk -d -o NAME,TRAN,SCHED
  ```

- **Bcachefs 启动失败**。在 systemd-boot
  选上一代可启动的系统，核对失败代际的内核和 initrd
  日志。故障发生在挂载根卷前时，日志可能未保存。

### 安装期间找不到 derivation

- 安装使用目标系统的 Nix store，即 `/mnt/nix/store`，不是 Live 环境的
  store。安装结束后在 Live 里直接运行 `nix log` 或 `nix build` 会报找不到
  derivation。查询目标 store 时加 `--store /mnt`，把 `<derivation>` 换成报错里的
  `.drv` 路径。读取日志不需要提权。

  ```sh
  nix log --store /mnt '<derivation>'
  ```

- 需要重建同一产物时用 `nix build`。写入 `/mnt/nix/store` 需要权限。

  ```sh
  sudo "$(command -v nix)" build --store /mnt '<derivation>^out' -L --no-link
  ```

### 私有配置下载失败

Nix 求值会读取锁定的私有 JSON。登录 `gh` 后可用它单独下载文件。Nix
自己的下载请求 仍可能返回 `404`。下列步骤将匹配哈希的文件导入当前主机的 Nix
store。

- 在报错的机器上用 Bash 下载锁定的 `airport-linux.json`。缺少 `gh` 时运行
  `nix shell nixpkgs#gh --command bash`，未登录时运行 `gh auth login`。从
  [sing-box 模块](../system/sing-box.nix) 复制提交号。

  ```sh
  airport_dir=$(mktemp -d)
  airport_rev='<锁定的提交号>'
  gh api -H 'Accept: application/vnd.github.raw+json' \
    "repos/SagaxMaxwell/airport/contents/airport-linux.json?ref=$airport_rev" \
    > "$airport_dir/airport-linux.json"
  nix hash file "$airport_dir/airport-linux.json"
  ```

- 确认哈希与模块一致后，导入文件并登记垃圾回收根，再重试安装或构建。

  ```sh
  gc_roots="${XDG_STATE_HOME:-$HOME/.local/state}/nix-gcroots"
  airport_store=$(nix-store --add-fixed sha256 "$airport_dir/airport-linux.json")
  mkdir -p "$gc_roots"
  nix-store --realise "$airport_store" --add-root "$gc_roots/airport-linux"
  rm "$airport_dir/airport-linux.json"
  rmdir "$airport_dir"
  ```

其他故障见 [问题记录](issues.md)。
