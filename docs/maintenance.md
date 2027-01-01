# 维护

[返回 README](../README.md)

## 安装

安装使用本仓库构建的 [Determinate Nix 安装镜像](#安装镜像)。使用 Disko、Bcachefs
和 EYD，从 Live 直接安装完整系统。安装镜像关闭 NixOS 的 Btrfs 文件系统支持。

开始分区前先确认目标系统能够求值。私有 Airport 文件下载受阻时，按
[固定哈希的导入流程](#私有配置下载失败)准备文件。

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

- **准备远程登录**。Live 镜像使用 OpenSSH。若重启后要直接远程登录，在目标系统的
  `/mnt/home/maxwell/.ssh/authorized_keys` 中为 UID 1000 的用户准备登录公钥。
  仅设置登录密码不能通过 OxSSH 认证。见 [OxSSH 远程登录](#oxssh-远程登录)。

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
  systemctl is-active NetworkManager oxsshd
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
  时会读取整个目录，先确认目录内没有明文凭据或私有配置。

- **配置检查**。用 `nix flake check --no-build` 求值。在 `x86_64-linux` 上运行
  `nix flake check` 构建检查产物，包括 Disko 布局和 Umbriel、Noctalia 配置。
  使用 `nix fmt` 格式化 Nix 文件。

- **首次切换备份**。首次切换时，Home Manager 把冲突的本地文件备份为
  `*.hm-backup`。仅存在于备份里的设置需要按需补入 Nix。此仓库启用了
  `overwriteBackup`，同名旧备份会被覆盖。

## 内核更新

在本仓库根目录，更新前后各执行一次以下求值。只更新 CachyOS 时运行
`nix flake update nix-cachyos-kernel`，再用 `git diff -- flake.lock` 核对变更。
Bcachefs 跟随主 `nixpkgs`，更新它时也要检查安装镜像。

```sh
nix eval --json .#nixosConfigurations.maxwells-nixos.config.boot.kernelPackages.kernel \
  --apply 'k: {
    inherit (k) version drvPath;
    inherit (k.config) CONFIG_RUST;
    pahole = map (p: p.drvPath) (builtins.filter (p: (p.pname or "") == "pahole") k.moduleBuildDependencies);
  }'
nix eval --raw .#nixosConfigurations.maxwells-nixos.config.system.build.toplevel.drvPath
nix eval --raw .#nixosConfigurations.bcachefs-installer.config.system.build.isoImage.drvPath
```

内核 `drvPath` 变化时，即使版本号相同，也要重新核对工具链和缓存。
核对 [pahole 临时修复](issues.md#pahole-132-与-rust-模块的-btf-生成)时看内核依赖，
系统 PATH 中的 `pahole` 可能来自其他包集。求值通过只能确认依赖可解析，
模块 BTF 生成和 Bcachefs 启动仍需分别构建和实机验证。

## OxSSH 远程登录

首次切换前确认目标账户的 `~/.ssh/authorized_keys` 包含客户端公钥。
OxSSH 默认关闭密码登录，要求混合后量子密钥交换。保留本地控制台访问，
切换后从另一台机器新建连接验证登录和文件传输。

切换后用 `systemctl status oxsshd` 检查服务。

`ssh` 默认调用 OxSSH，`ssh2` 保留原生 OpenSSH 客户端。用户自行维护 `~/.ssh/config`。

## MCP 凭据

`NIA_API_KEY`、`GITHUB_MCP_TOKEN` 分别优先于
`~/.config/mcp/nia.token`、`~/.config/mcp/github.token`。
令牌必须非空，不能包含空白字符。环境变量为空时回退到对应文件。
每个文件只写一行令牌，允许末尾换行。文件须归当前用户所有、权限为 `0600`，
不要使用符号链接、键值对或引号。通过本地编辑器填写，避免把令牌写进命令历史。
更新后重启对应 MCP 客户端。凭据文件由用户保管，禁止提交到仓库或复制进 Nix Store。

## Vykar 本地备份

[备份模块](../apps/backup.nix)通过 systemd 用户定时器每日 19:30 备份
`~/Documents`。错过计划时间时，持久化定时器在下次启动时补跑。
目录内的 Git 历史和未提交文件都在范围内，跳过 `target`、`node_modules`、
`.venv`、`.direnv` 和 `__pycache__`。其余用户目录、`/persist` 和系统服务数据不在范围内。

每轮依次备份、按保留策略清理、压缩整理并校验。保留 7 个日、4 个周、3 个月恢复点。
首次及此后每 30 天检查全部快照和数据包是否存在，其余轮次随机抽查 10%。
要逐块读取并验证数据内容，手动运行下方的 `check --verify-data`。
首次执行 `backup-documents` 会在 `~/.local/share/vykar/documents` 初始化加密库，
将随机口令保存至 `~/.config/vykar/passphrase`。已有仓库缺少口令时不会重置。
定时任务和 `backup-documents` 要求口令文件非空、归当前用户所有、权限为 `0600`，且不能是符号链接。
请另存口令和仓库密钥，单盘损坏时本地副本也可能丢失。

用 `systemctl --user list-timers vykar.timer` 检查调度，用
`journalctl --user -u vykar.service` 查执行记录。定时器已注册不代表已有快照。
需要立即创建首份备份时运行 `backup-documents`。在 Bash 中核对快照并恢复到新的空目录：

```sh
config="${XDG_CONFIG_HOME:-$HOME/.config}/vykar/config.yaml"
vykar -c "$config" list
vykar -c "$config" check --verify-data
restore_dir=$(mktemp -d "$HOME/vykar-restore.XXXXXXXX")
vykar -c "$config" restore latest "$restore_dir"
```

核对 `$restore_dir` 中的内容后再取回所需文件。升级时先核对上游稳定标签，更新
`flake.nix` 后运行 `nix flake update vykar`。源和备份库都在 EYD 保留的 `/home` 中。
Bcachefs 快照可以共存。当前未启用额外快照，避免把同一备份库重复保留在旧快照中。

## Nix Store 维护

空闲空间低于 8 GiB 时，Nix 尝试清理未引用的路径，目标为 20 GiB。
自动回收只影响可回收对象。使用 `nix-store --gc --print-roots` 查根，
分别检查系统和用户自己的 profile 历史。用户 profile、项目 `result` 链接和手工登记的根
可能继续保留旧路径。确认用途和回滚需求后再清理。

## 检查公共配置

修改公共配置时，与 Darwin 仓库中对应的文件逐项比较，并同步适用于两套系统的变更。
两个仓库可以分别检出和求值。

- 共用备份模块：`apps/backup.nix`
- 规范：`docs/nix-style.md` 的「编写配置」及共有工作规则
- Agent
  与会话：`apps/agent-mcp.nix`、`apps/agent-skills.nix`、`apps/herdr.nix`、`apps/pi.nix`
- 核对 `apps/zen.nix` 的浏览器策略和 `apps/mpv.nix` 的播放设置，保留签名应用、文件关联和平台插件差异。
- 逐项比较 `editor/fresh.nix`、`editor/mitos.nix`。对 `editor/zed.nix` 核对语言服务、格式化与任务，保留平台包、字体和调试器差异。

### 编辑器验证

切换系统后，分别运行 `ms --health bash`、`ms --health nu` 和 `ms --health rust`，
检查 Mitos 能否找到语言服务器和格式化工具。用 `rustc -Vv`、`cargo clippy -V`、
`rustfmt --version` 和 `rust-analyzer --version` 验证 rust-overlay 工具链。
确认 `rustc -Vv` 的 `release` 包含 `nightly`。终端和编辑器共用用户工具链，
由 `flake.lock` 锁定的 rust-overlay 选择当前平台上所需组件齐全的最新 nightly。
项目需要特定版本时通过开发环境选择，系统工具链不会自动按 `rust-toolchain.toml` 下载其他版本。
如果 `~/.cargo/bin` 仍有旧代理，用 `which -a cargo` 核对路径顺序。
在有单元测试的 Rust 项目中，用 `cargo expand` 检查宏展开，
用 `cargo nextest run` 运行测试，用 `cargo llvm-cov --summary-only` 查看覆盖率。
用 `cargo miri test` 检查测试路径中的未定义行为，首次运行可能需要联网准备标准库。

按[编辑器工具表](apps.md#mitosfresh-与-zed)核对，同一份样例分别在三个编辑器中保存两次，
第二次保存应无额外差异。重点检查 Zsh、TSX、JSONC 和 SCSS。

- Fresh 用 `fresh --cmd config show` 查看合并后的 `languages` 和 `lsp`，确认格式化与自动启动。
- Mitos 用 `ms --health javascript` 检查调试器，用 `ms --health rust` 检查 DAP 初始化。
- Zed 确认扩展已安装，查看语言服务日志。在单一二进制 Cargo 项目中设置断点，运行
  `debugger: start` 并选择 `Rust · Build and debug`。

## Python 项目模板

两个模板分别接入上游 uv2nix 与 pyproject.nix。进入准备初始化的 Python 项目目录，
按项目的依赖来源选用一条命令。

- 使用 `uv.lock` 锁定工作区依赖时，运行
  `nix flake init -t "$HOME/Documents/nixos#python-uv"`。
- 使用 `pyproject.toml` 描述依赖，并从 Nixpkgs 选取 Python 包时，运行
  `nix flake init -t "$HOME/Documents/nixos#python-pyproject"`。

这两条命令复制上游的示例文件，适合在空目录初始化。在已有项目里按需合并示例，
保留项目原有依赖声明。项目用自己的 `flake.lock` 锁定依赖。
[uv2nix 文档](https://pyproject-nix.github.io/uv2nix/) ·
[pyproject.nix 文档](https://pyproject-nix.github.io/pyproject.nix/)

## 更新官方 Flatpak bundle

Kitab Reader、ibisOffice 和 Flectar Mail 的官方 x86_64 bundle 文件名含版本号。
在 `flake.nix` 手工换成新附件地址并保留 `file+` 前缀，再运行
`nix flake update <输入名>`，刷新 `kitab-bundle`、`ibis-office-bundle` 或
`flectar-mail-bundle`。Nix 将内容哈希写入 `flake.lock`。

## 更新 sing-box 配置

[sing-box 模块](../system/sing-box.nix) 同时固定 `airport-linux.json`
的提交和文件哈希。更新时选定已验收的仓库提交，把实际文件的哈希一并填入模块。下载和计算哈希见
[私有配置下载失败](#私有配置下载失败)。切换前用目标主机实际的 sing-box
核心校验，即使 JSON 通过了其 `$schema` 对应版本的检查。

配置版本与 sing-box 内核分别更新。构建后在目标主机复核 TUN、DNS 和
HTTPS，再确认实际需要的代理或 API 监听。

## 容器开发

日常以普通用户运行 `podman info`，确认 rootless 和网络后端。
`DOCKER_HOST` 指向当前用户的 Podman API，检查 `systemctl --user status podman.socket`。
新建项目使用独立网络和命名卷。containerd 的 runsc 用于需要隔离的 CRI 工作负载，
Cloud Hypervisor 运行独立虚拟机。生产服务另行声明生命周期，不借用个人开发容器。

用 `podman system df` 查看空间占用。`podman image prune --filter until=720h`
会在确认后清理创建超过 30 天的悬空镜像。BuildKit 缓存单独管理。

若 BuildKit 在名为 `buildkit` 的 Podman 容器中运行，用以下命令检查连接和缓存。

```sh
buildctl --addr podman-container://buildkit debug workers
buildctl --addr podman-container://buildkit du
```

需要清理缓存时再运行 `buildctl --addr podman-container://buildkit prune`。

## 重启与桌面验收

- 用 `systemctl is-active scrutiny influxdb2` 检查服务。重启前后对照 Scrutiny
  的历史记录，确认 InfluxDB 和 Scrutiny 的数据仍在。旧根卷中的数据库不会自动合并。
- 用 `zramctl`、`swapon --show` 和 `oomctl` 检查交换空间及内存压力策略。
  休眠和唤醒需要实机测试。CPU 功耗档位和 UEFI 参数按硬件分别验证。
- 用 `resolvectl status`、`ip -6 route` 检查实际接口和 DNS。
  切换 NetBird、代理或外接显示器后，复测网络、Umbriel 布局和输入法。
- 用 `flatpak info --show-permissions` 加应用 ID 检查隔离权限。单独验证文件选择器、
  Steam 大屏幕模式、Decky 插件以及每款游戏的 Proton 兼容性。不要为所有游戏强制同一版本。

## 音频验收

用 `wpctl status` 检查[虚拟设备](system.md#音频处理)，用 `pw-top` 检查空闲和通话时的负载及错误。
保持物理设备为默认，分别在应用内选择耳机和外放输入。外放时确保播放经过默认输出，
关闭应用内重复降噪和回声消除。插件缺失时检查 `journalctl --user -u pipewire`。

## Tribuchet

首次部署时，在[系统构建](#后续构建)完成后、切换前用 Bash 生成 mTLS 凭据。CA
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
证书及该 worker 自己的证书和私钥。常规 `nixos-rebuild` 无需额外参数。
[上游接入文档](https://github.com/Mic92/tribuchet#workers)

启用 `externalBuilders.dynamic` 后，hub 根据已注册 worker 的系统类型和容量生成
`/run/tribuchet/nix.conf`。上游默认将提交端 `max-jobs` 设为总容量的两倍，最高 256。
worker 全部注销后，生成的配置不再指定 `max-jobs`，本机回到 `auto`。
片段变化时，`tribuchet-nix-reload.path` 触发 Nix daemon 重启。
切换后用 `nix config show external-builders` 和 `nix config show max-jobs`
核对生效值。提交并发包含等待输入和回传的任务，实际执行并发由 worker 决定。

首次部署时若当前系统尚未配置外部构建器，直接按[后续构建](#后续构建)操作。
若当前系统已经接入 Tribuchet，但 hub 或 worker 故障阻塞修复，可以临时在本机构建。

```sh
run0 nixos-rebuild build --flake .#maxwells-nixos --option external-builders '[]'
```

该选项只对本次命令生效，仍可使用二进制缓存。切换前按下文核对服务日志。

保留 worker 的自动并发。省略 `agents` 和 `settings.max-jobs` 后，启动时按可用
CPU 创建 agent，worker 按可用并行度接单。主机若预建 agent 账号，调整 CPU
数量后同步核对账号覆盖范围。Nix 的 `max-jobs = auto` 按 CPU 决定本地并发，
`cores = 0` 允许单个构建使用全部可用核心。不要把 `max-jobs` 设为 0，
这会停用本地构建。`max-substitution-jobs` 只控制缓存下载并发。

Nix daemon、hub、worker 和 agent 的 `TasksMax` 均为 `infinity`。
不额外设置服务内存上限或 worker 单次构建内存上限。切换后可用
`systemctl show nix-daemon tribuchet-hub tribuchet-worker tribuchet-agent@1 -p Id -p TasksMax -p MemoryMax -p MemoryHigh`
核对。并发编译仍可能耗尽物理内存。

在 hub 上用 `curl -fsS http://127.0.0.1:7438/metrics` 查看调度指标。
构建停滞时，对照提交端 hub 的 `dispatching build` 和执行端 worker 的
`build assigned` 任务 ID。若 worker 报 socket 拒绝连接，在执行端运行
`journalctl -b -u tribuchet-agent@1.service -u tribuchet-agent@1.socket`，
按日志中的编号替换 `1`。agent 启动前的 `install -d` 需要按名称设置目录属主和组。
出现 `invalid user` 时用 `getent passwd tribuchet-agent-1` 和
`getent group tribuchet-agent-1` 检查账号。若动态账号在此时无法解析，
在主机模块预建同名系统用户和组。连续启动失败会触发 socket 限流，修复账号后再恢复 socket。

## 安装镜像

在装有 Determinate Nix 的 x86_64 Linux 构建机上执行。用 `result/iso/` 下的 ISO
启动目标机。

```sh
nix build path:.#installer
```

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

### 切换系统后 Umbriel 报配置警告

先运行 `umbriel config validate -c ~/.config/umbriel/config.toml`。
若验证通过但会话仍报警，用 `systemctl --user show umbriel -p MainPID --value`
取得进程号，比较 `/proc/<进程号>/exe --version` 和 `umbriel --version`。
若会话仍在运行旧版，保存工作后注销并重新登录，再复查警告。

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
自己的下载请求仍可能返回 `404`。下列步骤将匹配哈希的文件导入当前主机的 Nix
store。

私有仓库只限制源文件的下载。导入后，能读取这台主机 Nix Store 的用户也能读取
JSON。不要把 GitHub 令牌写进 URL、仓库或构建参数。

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
