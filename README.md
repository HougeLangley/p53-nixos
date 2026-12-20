# ThinkPad P53 · NixOS Flake 配置

本仓库是 ThinkPad P53 的 NixOS Flakes 配置快照，用于版本管理与恢复参考。配置与本地 vendored 输入按 2026-12-20 的状态完整保存。

> 公开仓库不包含任何 GitHub token、密码、私钥或 ZeroTier 网络 ID；ZeroTier 网络 ID 由本地 `/etc/nixos/secrets/zerotier.nix` 提供，仓库仅保留空占位文件。配置与文档仍保留其他机器相关标识（用户名、邮箱、主机名、hostId、磁盘/ESP UUID、内网地址等）；这些是个人机器信息，复用前请自行评估与替换。

## 当前基线（2026-12-20）

| 项目 | 配置 |
| --- | --- |
| 系统 | NixOS 27.05（Axolotl），Flakes + home-manager，主机名 `p53` |
| 内核 | Xanmod `7.3.9-xanmod1`，通过 `linux_xanmod_latest` + `llvmPackages_latest.stdenv` 构建 |
| 桌面 | Hyprland + Caelestia（含本地状态栏图标定制提交），fcitx5 Catppuccin Mocha Sky 主题 |
| 混合显卡 | Intel UHD 630（`i915`，内屏 eDP-1）+ NVIDIA Quadro RTX 4000（`nvidia` 620.85.02），PRIME render offload、`nvidia-offload`、`powerManagement.finegrained = true` |
| VAAPI | Intel iHD（`LIBVA_DRIVER_NAME=iHD`），`libva-utils` / `vainfo` 可用 |
| CUDA | 13.5.79（`cudaPackages.cudatoolkit`） |
| 存储 | ZFS：`rpool` 三向镜像（系统/nix/home）、`tank` 双向镜像（`/DATA`、Docker）；三块 NVMe ESP 通过 `extraInstallCommands` 同步 |
| 固定版本软件 | DeepSeek Harness Desktop `0.38.1`；v2rayA + v2raya_core `2.5.18`（必须同版本） |
| 网络 / 代理 | NetworkManager、ZeroTier（网络 ID 不入库，由本地 `secrets/zerotier.nix` 提供）、v2rayA `127.0.0.1:2017`、sshd |
| 桌面 AI | DeepSeek Harness Desktop `0.38.1` |

## 目录结构

| 路径 | 说明 |
| --- | --- |
| `flake.nix` / `flake.lock` | Flake 输入与版本锁；输入包含 nixpkgs、home-manager、caelestia-shell |
| `configuration.nix` | NixOS 主配置：内核、NVIDIA/PRIME、ZFS、服务、用户、固定版本包等 |
| `secrets/zerotier.nix` | ZeroTier 网络 ID 占位文件；本机真实值不提交，新机器请自行填写 |
| `home.nix` | home-manager 用户配置、软件包、fcitx5 与 Hyprland 文件绑定 |
| `hardware-configuration.nix` | 本机文件系统与 ESP UUID（换机时不要直接照搬） |
| `fcitx5-classicui.conf` | fcitx5 主题与字体配置 |
| `hypr-user.lua` / `hypr-vars.lua` / `hypr-execs-stock.lua` / `hyprland-session.target` | Hyprland 与 Caelestia 配套配置/启动文件 |
| `deepseek-harness.desktop`、`fastfetch-config.jsonc`、`icons/` | DSH 桌面入口、fastfetch 主题、fcitx 输入法图标 |
| `HARDWARE.md`、`DELIVERY.md`、`STRATA.md`、`SYSTEM_UPDATE_PLAN.md` | 安装与交付阶段的历史记录；`SYSTEM_UPDATE_PLAN.md` 为旧版更新方案，最新更新流程以 Obsidian 中的《系统：完整更新方案》为准 |
| `sources/home-manager/` | home-manager 本地 vendored 工作树快照（上游 `nix-community/home-manager` 提交 `e101d9a9c`） |
| `sources/caelestia-shell/` | caelestia-shell 本地 vendored 工作树快照（上游 `caelestia-dots/shell` + 本地提交：`b8006028`、`63d86e6d`、`0871aba7`） |

## 关于本地 Git 输入（重要）

原始 `/etc/nixos/flake.nix` 使用绝对本地路径作为 Git 输入：

```nix
home-manager.url = "git+file:///etc/nixos/sources/home-manager";
caelestia-shell.url = "git+file:///etc/nixos/sources/caelestia-shell";
```

`git+file://` 要求目标目录本身是 Git 仓库。本仓库为避免嵌套仓库/gitlink 问题，`sources/` 保存的是**去掉 `.git` 的完整工作树快照**，因此 `flake.lock` 中记录的 `rev` 只对应原机的本地仓库，不能在新克隆目录里直接复现。

恢复方式：

1. **仅在本机做版本管理**：保留 `/etc/nixos/sources/*` 的原有 Git 仓库，只同步本仓库的第一方配置文件即可；或在恢复 `/etc/nixos` 后重新初始化 `sources/` 下的 Git 仓库并重锁。
2. **全新机器重建**：
   - 把仓库放到 `/etc/nixos`；
   - 分别进入 `sources/home-manager`（分支 `master`）和 `sources/caelestia-shell`（分支 `main`）执行 `git init`、添加并提交一次快照；
   - 执行 `sudo nix flake update --flake /etc/nixos` 重新生成本地输入锁；
   - 核对 `hardware-configuration.nix` 中的磁盘设备名与 ESP UUID，再执行 `sudo nixos-rebuild boot --flake /etc/nixos#p53`。

> 把 nixpkgs 输入保持为 USTC 的 `nixos-unstable` tarball；如果要更新或切换上游，按 `nix flake update nixpkgs --flake /etc/nixos` 操作。

> **ZeroTier 网络 ID**：本仓库不保存真实值。新机器上把 `secrets/zerotier.nix` 中的 `zerotierNetworks` 改为你的网络 ID（例如 `{ zerotierNetworks = [ "你的网络ID" ]; }`）；本机同步命令会排除 `secrets/`，避免真实值重新进入仓库。

## 更新与回滚要点

- 普通用户态更新：`sudo nix flake update nixpkgs --flake /etc/nixos` → `sudo nixos-rebuild test --flake /etc/nixos#p53` → 验收 → `sudo nixos-rebuild switch --flake /etc/nixos#p53`。
- 内核 / NVIDIA / CUDA / ZFS / initrd / 显示驱动更新：`test` 后执行 `sudo nixos-rebuild boot --flake /etc/nixos#p53` 并重启验证，不要用 `test` 的结果评价新内核/驱动。
- 涉及本地 Git 输入：`sudo git -C /etc/nixos/sources/home-manager pull --ff-only`、`sudo git -C /etc/nixos/sources/caelestia-shell pull --rebase`（需保留本地提交 `0871aba7` 等定制），再 `sudo nix flake update home-manager caelestia-shell --flake /etc/nixos`。
- DSH 与 v2rayA 是手写固定版本：改 version / URL / sha256 三件套；v2rayA 主程序与 core 必须同版本。
- 回滚：systemd-boot 菜单选择上一世代，或 `sudo nixos-rebuild switch --rollback`；验证通过前不要删除旧世代，不要使用 `nix-collect-garbage -d`。
- 本机登录 shell 是 fish；在 DSH 的受限 shell 中 `sudo` 会因 `NoNewPrivs=1` 被拦截，更新操作请在普通终端执行。
- 已知边界：桌面进程占用 NVIDIA 渲染节点时 `finegrained` 运行时挂起可能保持 `active`；外接显示器与 suspend/resume 尚未完成实测；Secure Boot 关闭、无 LUKS、sshd 开启密码登录、sudo 对 wheel 组免密。请勿在不可信环境复用这些安全配置。

## 许可

本仓库为个人机器配置，未声明开源许可证；如需要他人复用，请自行补充许可证并审查其中包含的第三方 vendored 源码各自许可证（`sources/home-manager` 与 `sources/caelestia-shell` 保留其原有许可证文件）。
