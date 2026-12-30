# ThinkPad P53 · 完整系统状态与更新方案

> **最新状态（2026-12-30 16:37，Generation 55）**：完成全系统更新与安全垃圾清理。nixpkgs USTC tarball 更新（新 narHash `R8a1…`）、home-manager `eb92f53d` → `8f0de8fd`；内核 XanMod `7.3.11-xanmod1` 与 nvdriver pin `a803cc0b`、DSH `0.39.2`、WPS `30327` 未变。`test` 与 `switch` 均 rc=0，当前/默认 **Generation 55**（`/nix/store/ninawcbyh88qc61cghki2h7dspbgcmyx-nixos-system-p53-27.05.19800101.dirty`），profile 与三份 ESP 启动项均为 **53 / 54 / 55**（默认 55，直接回滚 54），内核未变无需重启。验收：用户态 `nvidia-smi` `580.196.11` 正常、`vkcube --gpu_number 1` rc=0、ZFS healthy、0 failed units、宿主 `dsh` 与 Orca RPC 13 模型正常。垃圾清理删除旧 profile 47–52 并执行 `nix-collect-garbage`（不带 `-d`），删除 25,746 路径、释放 **25.6 GiB**（`/nix/store` 约 40G → 26G）。快照 `pre-update-20261230-1631` 已建；DSH 0.40.0 与上游 PR #8 补丁收尾留待单独处理。

> **最新状态（2026-12-29 22:12，Generation 54）**：新增 `dshCliWrapper`（`/run/current-system/sw/bin/dsh`，Electron `ELECTRON_RUN_AS_NODE=1` + Nix `LD_LIBRARY_PATH`）并给 `orca-server.service` 补充 `LD_LIBRARY_PATH`，修复宿主机非 FHS 环境缺 `libglib-2.0.so.0` 等 27 个共享库导致 Orca 探测 `dsh --version` rc=127 的底层根因。实测宿主 `dsh --version` rc=0、Orca RPC `agent models --agent dsh` 返回 13 模型（`origin: probe`）、ACP `k3.2-flash` 推理返回 `ORCA_P53_OK`。当前/默认 **Generation 54**（`/nix/store/zqaf1z6zjxd1a0qhngx99n9m5r1in7bp-nixos-system-p53-27.05.19800101.dirty`），启动项 **52 / 53 / 54**，回滚选 Generation 52；无需重启。
>
> 历史状态（2026-12-29 19:05，Generation 51）：新增 **Orca Remote Server v1.4.326**（`pkgs/orca-server.nix`、`orcaServer` 系统包、`systemd.user.services.orca-server`、防火墙仅 `ztumn7hm2r` 接口放行 TCP 6768、`--refuse-public`）；`orca-ide`/orcad 服务 active 并监听 `0.0.0.0:6768`，远程 CLI 配对实测成功（`orca-ide host name --environment ...` 输出 `p53 (linux)`）；DeepSeek Harness `dsh --profile acp` 可用；启动项 **49 / 50 / 51**，当前与默认 51。配对链接保存于 `~/.config/orca-p53-pairing-zt.txt` / `-local.txt`（含 device token，凭据不入库）。详见 Obsidian《操作：Orca 远程 Agent 管理与控制（2026-12-29）》。


> **最新状态（2026-12-29 18:25，Generation 50）**：`nixos-rebuild switch` 已成功激活 Generation 50（`/nix/store/q3lr6qlzzlsl1pkk1w28091s9038khx2-nixos-system-p53-27.05.19800101.dirty`，默认/当前均为 50，启动项 48/49/50，三份 ESP 同步）。本轮更新 nixpkgs flake 快照（narHash `sha256-ImXzMF0uU8QIoXfKlrcpfTsa22ICVBPxGHyh2TgRhAQ=`）、home-manager `eb92f53d`、caelestia-shell 上游 `1134d70a` + 本地 3 状态栏提交 rebase → `4d00bb19`、caelestia-cli `1d306637`；内核仍为 XanMod 7.3.11-xanmod1 / Clang-LLVM 23.1.7，nvdriver 源码 pin `a803cc0b`、DSH 0.39.2、WPS 12.1.2.30327、v2rayA 2.5.18 均已是上游最新。kernel/kernel-modules/nvdriver store 与 booted 相同，**无需重启**；Caelestia 新版需重新登录/重启 Hyprland 会话生效。快照 `rpool/tank@pre-update-20261229-181746`；`nvdriver-devnodes.service` active、三模块加载、`nvidia-smi` 580.196.07 / 8192 MiB / P8、无 failed units、ZFS healthy、无 Oops/Xid。下文更早的状态段落仅作历史记录；详见 Obsidian《验证：全系统更新（Generation 50，2026-12-29）》。

> **最新状态（2026-12-26 20:38，Generation 49，已重启验收通过）**：本次全系统更新保留用户开发包（`python314`/`uv`/`pkg-config`/`cmake`/`ninja`/`git-lfs`），更新 nixpkgs flake、home-manager `b6cc56a6`、caelestia-shell `aa6f441b`、DSH Desktop `0.39.2`、XanMod `7.3.11-xanmod1`（`overlays/linux-xanmod.nix` + `pkgs/linux-xanmod-7.3.11.nix`，Clang/LLVM 23.1.7）、WPS `12.1.2.30327`；nvdriver 继续以 Nix 源码构建（pin `github:HougeLangley/nvdriver?rev=a803cc0b`）。新增 `overlays/python314-doc.nix`（Sphinx 9.2.0 文档占位）与 `overlays/qq-nettle3.nix`（nettle 4.0 兼容 QQ 旧 librtmp）。`nixos-rebuild build`/`boot` 均 rc=0；新闭包 `/nix/store/13r9s7bpcp20p2410x2sxjw0j7illq3g-nixos-system-p53-27.05.19800101.dirty`；默认启动项 Generation 49，三份 ESP 启动项 **47 / 48 / 49**（`configurationLimit = 3`）。**2026-12-26 20:36 重启验收**：`uname -r=7.3.11-xanmod1`；`nvidia_rs`/`nvidia_rs_modeset`/`nvidia_rs_drm`/`zfs`/`spl` 加载且 vermagic 匹配；`nvdriver-devnodes.service` active；`nvidia-smi` 580.196.07 / 8192 MiB / P8 / 2.15 W / 40°C；NVIDIA ICD `vulkaninfo` rc=0、`vkcube --gpu_number 1 --c 60` rc=0；`zpool status -x` all pools healthy；Hyprland + Caelestia（新 quickshell 路径）+ DSH 0.39.2 + fcitx5 进程正常；WPS wrapper 与 dev 工具版本正确；无 failed units、无 Oops/Xid。WPS GUI/fcitx 输入与 QQ 需用户目视确认；xHCI `0000:2c:00.0` 在暖重启后仍未枚举，需拔掉 Ugreen 存储并冷断电重启（与软件更新无关）。


> **最新状态（2026-12-23 17:35，Generation 47）**：仓库内源码化更新落地并实机验收：XanMod **7.3.10-xanmod2**（Clang 23.1.6、ZFS 2.4.5）、nvdriver 三模块改为 `pkgs/nvdriver` 源码 Nix 构建（fork `HougeLangley/nvdriver` rev `a803cc0b`，Rust 1.100 + kernel.dev）、WPS **12.1.2.30327** local overlay + fcitx5 wrapper。当前/默认 **Generation 47**（`5b5m1wqlaajyqmrd8437cg7brrjjwlag`），三份 ESP 启动项 **45/46/47**，回滚 Generation 46。实机验证：`uname -r`=7.3.10-xanmod2；三块 nvdriver 与 zfs/spl vermagic 匹配；`nvidia_rs`/`modeset`/`drm` 加载、`nvdriver-devnodes.service` active；`nvidia-smi` 580.196.07/8192MiB；`zpool status -x` healthy；`vulkaninfo`/`vkcube --gpu_number 1` rc=0；Caelestia/DSH 0.39.1 正常；WPS 30327 入口与 wrapper 就绪；无 Oops/BUG/panic。WPS GUI 与 fcitx5 中文输入已由用户确认正常（2026-12-23 17:49）；Expedition 33 已卸载，忽略其运行验收；NVIDIA 外接/PRIME/NVENC/NVDEC/suspend/rmmod 仍未验证；`nvdriver-port` 合并分支 `07cc7045` 离线通过但未上机、未进 Gen47。

> **最新状态（2026-12-23 09:25，Generation 46）**：DSH Desktop 升级为 `0.39.1`，home-manager 更新至 `2bceff14`，caelestia-shell 更新至 `be262f4d`（上游 `5eed782b` + 3 个本地状态图标提交），`nixos-rebuild switch` rc=0；当前/默认 **Generation 46**，三份 ESP 启动项 **43 / 45 / 46**，Generation 44 已删除。nixpkgs `23bf3288` 无更新（内核 7.3.9 / LLVM 23.1.6）。nvdriver 未改（仍为验证版 `a803cc0b`；上游 `0a5f658a` 有 141 提交与显示栈冲突，需专门移植）；WPS `12.1.2.30327`、XanMod 7.3.10 仍不在 nixpkgs 中，本次未单独覆盖；fwupd 检查 BIOS/EC 无可用更新。DSH 与 Caelestia 更新需重启应用/重新登录会话生效。下方 2026-12-22 状态仅作历史记录。

> **最新状态（2026-12-22 20:47，Generation 45 待重启验收）**：Generation 44 登录后仅见鼠标的问题已定位并修复。根因：新 Caelestia 的 `caelestia shell -d`（caelestia-cli 1.0.0）调用 quickshell 时未带上 `caelestia-qml-plugin` 的 QML import path，导致 `NotifStore is not a type`、shell.qml 加载失败；`/etc/nixos/hypr-execs-stock.lua` 改为直接启动带插件路径的 `caelestia-shell` wrapper，新 wrapper 实测 `Configuration Loaded`。已 `nixos-rebuild boot` 生成 Generation 45 `/nix/store/wvwyq587pnxf3cil4m44ddddm4azfyp0-nixos-system-p53-27.05.19800101.dirty`，默认 45，三份 ESP 启动项 43/44/45；当前仍运行 Generation 43（可正常使用）。重启进入 Generation 45 后需验证 Caelestia 桌面；若异常可选 Generation 43。

## 当前系统基线

| 项目 | 当前状态 |
| --- | --- |
| 系统 | NixOS 27.05（Axolotl），Flakes + home-manager；当前 Generation 44（2026-12-22 全系统更新） |
| 内核 | Xanmod 7.3.9，Clang/LLVM 23.1.6 编译 |
| 桌面 | Hyprland + Caelestia（`ebe500dd` + 本地 3 个状态栏提交，HEAD `279e2054`）；1920×1080@60，scale=1 |
| NVIDIA | nvdriver 三模块 `nvidia_rs`/`nvidia_rs_modeset`/`nvidia_rs_drm`（集成分支 HEAD `a803cc0b` = master `6299a01b` + PR #1241/#1785/#2097 + PR #1529）+ 官方 `580.196.07` 用户态/GSP；无官方闭源启动锚点 |
| CUDA | 13.5.79；nvcc 编译通过；nvidia-smi、CUDA 冒烟、cuBLAS 512×512 SGEMM、pinned 拷贝与显存分配至 6144 MiB 已通过 |
| Vulkan | `vulkan-tools` 1.4.363.0（`vkcube`、`vulkaninfo`）+ `vulkan-loader`；Generation 39 已打通 NVIDIA Wayland WSI：`vkcube --gpu_number 1 --c 120` rc=0（Vulkan 1.4.312，DiscreteGpu），NVIDIA ICD `vulkaninfo --summary` rc=0；Intel UHD 630 仍可用于默认/核显 |
| 输入法 | fcitx5 + 中文拼音；统一 Catppuccin Mocha Sky 暗黑主题 |
| 代理 | 官方 v2rayA 2.5.18，`127.0.0.1:2017` |
| 桌面 AI | DeepSeek Harness Desktop 0.38.1（dsh-tauri Linux x64） |
| 网络覆盖 | ZeroTier（网络 ID 不入库，由本机 `/etc/nixos/secrets/zerotier.nix` 提供） |
| Docker | `docker.service` 保留并运行，ZFS 存储；当前无 Firecrawl 容器 |
| 办公套件 | **WPS 365 中文套件** `wpsoffice-cn` 12.1.2.29183（`wps` / `et` / `wpp` / `wpspdf`，2026-12-21 Generation 41 安装）；LibreOffice 保留 |
| 已移除 | Hermes、Clash Verge、Strata 推理引擎及模型数据（nvdriver 已于 2026-12-20 重新启用）；已淘汰启动世代 23–34、36（2026-12-21） |

## 存储与回滚能力

- `rpool`：三块 NVMe 三向镜像，系统、Nix store 与 home。
- `tank`：两块大盘剩余空间双向镜像，用于 `/DATA` 和 Docker。
- 三块 ESP 均同步 3 个 NixOS 启动世代，当前为 **42 / 43 / 44**（默认 44；Generation 43 = 前一 WPS 世代，Generation 42 = WPS + fcitx 修复世代）；`configurationLimit = 3`。
- ZFS 自动快照、scrub、autotrim 均启用；`/nix` 不做高频快照。
- 最近 home 可用空间约 381 GB，`/DATA` 可用空间约 440 GB。

## 一、每次更新前的保护

1. 检查服务和剩余空间：

   ```bash
   zpool status -x
   df -h /home /DATA
   systemctl is-system-running
   ```

2. 创建带日期的保护快照：

   ```bash
   sudo zfs snapshot -r rpool@pre-update-2026-12-18
   sudo zfs snapshot -r tank@pre-update-2026-12-18
   ```

3. 保留至少两个可启动世代，不在更新期间清理旧世代或做全盘 GC。

## 二、NixOS / 软件包更新

在 `/etc/nixos` 执行：

```bash
sudo nix flake update
sudo nixos-rebuild test --flake /etc/nixos#p53
sudo nixos-rebuild switch --flake /etc/nixos#p53
```

- `test` 先运行新配置但不固化默认启动；通过后再 `switch`。
- 若只更新某个输入，使用 `sudo nix flake update-input <名称>`，避免无意义地更新全部依赖。
- 下载优先使用现有缓存；GitHub 或外网异常时，仅为下载进程设置局域网代理，不修改系统默认网关/DNS。

## 三、vendored home-manager 与 Caelestia 更新

配置使用本地 Git 快照，不能用 `nix flake update` 代替代码审查。

```bash
git -C /etc/nixos/sources/home-manager pull --ff-only
git -C /etc/nixos/sources/caelestia-shell pull --rebase
sudo nix flake update --flake /etc/nixos
sudo nixos-rebuild test --flake /etc/nixos#p53
```

- Caelestia 本地提交 `0871aba7` 包含有线/Wi-Fi 上下排列及未连接空心图标，rebase 后必须检查是否保留。
- 然后执行：

  ```bash
  sudo nixos-rebuild switch --flake /etc/nixos#p53
  hyprctl configerrors
  ```

## 四、NVIDIA / CUDA / 内核更新

- 当前 Generation 39（2026-12-21 06:27 实机验收）在 Generation 38 基础上加入 nvdriver 显示栈：`nvidia_rs_modeset.ko`（Turing C57D/C57E）与 `nvidia_rs_drm.ko`（`modeset=1 fbdev=0`）；集成分支 `feat/turing-display-wsi` 基于 master `6299a01b`，合并 PR #1241/#1785/#2097；`nvidia_rs_drm.ko` 的 `drm_fbdev_ttm_driver_fbdev_probe` 依赖来自 `drm_ttm_helper.ko`，已在 `/tmp/kbuild/Module.symvers` 补齐。`vkcube --gpu_number 1` 在 Wayland 的 NVIDIA Quadro RTX 4000（Vulkan 1.4.312）上 rc=0，NVIDIA ICD `vulkaninfo --summary` rc=0。
- 当前内核态是 nvdriver（`/etc/nixos/nvdriver-test.nix`，`nvidia_rs.ko` 绑定内核 `7.3.9-xanmod1`），用户态与 GSP 为官方 `580.196.07`；CUDA 为 `13.5.79`。
- Vulkan 测试（Generation 39 起）：NVIDIA Wayland WSI 已可用；`vkcube --gpu_number 1 --c 120` 选择 Quadro RTX 4000 并 rc=0，`VK_ICD_FILENAMES=/run/opengl-driver/share/vulkan/icd.d/nvidia_icd.json vulkaninfo --summary` rc=0；内屏仍由 Intel i915 扫描输出。外接物理 DP/HDMI、PRIME scanout、NVENC/NVDEC、suspend/resume、干净 `rmmod` 尚未验证。
- **升级内核/nixpkgs 时优先按新内核重编 `nvidia_rs.ko` 后再 `boot`**；只有重编失败、需要恢复时才临时回滚官方驱动（重启选 Generation 35，或从 `/etc/nixos/configuration.nix:64` 去掉 `./nvdriver-test.nix` 后 `nixos-rebuild boot`）。长期方向是 nvdriver Rust 驱动，不得把闭源驱动重新当默认；不要把旧 `.ko` 带入新内核。
- Xanmod 由 `linux_xanmod_latest` 提供，使用 `llvmPackages_latest.stdenv` 编译；大版本升级前保留当前 nvdriver、上一 nvdriver 与 Generation 35（阶段 3 前）。

更新后验证：

```bash
systemctl is-active nvdriver-devnodes.service
lsmod | grep nvidia_rs
nvidia-smi
nvcc --version
zpool status -x
systemctl reboot
```

重启后再检查显示、CUDA 编译和运行结果。若 nvdriver 加载失败或显示/CUDA 异常，先选 Generation 38（nvdriver 上一代，计算），必要时选 Generation 35（官方 620.85.02，过渡回滚）；Generation 39 已加载 `nvidia_rs_drm/modeset`（未加载 peermem），内屏仍由 Intel i915 扫描输出，NVIDIA 负责渲染/Wayland WSI。

**Vulkan/WSI 边界（已被 Generation 39 突破）**：Generation 38 时代 `vkcube --gpu_number 1` 报 `Could not find both graphics and present queues`、NVIDIA ICD `vulkaninfo` 在 `VK_KHR_display` 段错误（缺 DRM/modeset）；2026-12-21 06:27 Generation 39 加载 `nvidia_rs_modeset.ko` + `nvidia_rs_drm.ko` 后，`vkcube --gpu_number 1 --c 120` 以 Wayland WSI 在 Quadro RTX 4000 上 rc=0，NVIDIA ICD `vulkaninfo --summary` rc=0。详细验收与截图见 Obsidian《实验：nvdriver Turing DRM 与 Vulkan WSI 成功（Generation 39，2026-12-21）》。

## 五、DSH 与 v2rayA 手动更新

二者在 `configuration.nix` 中固定版本，不能依赖 nixpkgs 的旧版本。

- v2rayA 升级时必须同时升级 `v2rayaCoreLatest` 与 `v2rayaLatest`，二者版本必须完全一致，并分别更新官方 SHA-256；不能只替换主程序。

1. 查阅官方 Release。
2. 更新 AppImage / v2rayA 的 URL、版本与 SHA-256。
3. 用 `nix store prefetch-file --json <URL>` 取得新 hash。
4. `nixos-rebuild test` 后再 `switch`。

验收：

```bash
deepseek-harness-desktop --version
v2rayA --version
curl -I http://127.0.0.1:2017/
```

DSH 桌面端若启动失败，检查真实用户会话的 Wayland/Xwayland 环境，不以 root 启动 Electron。

## 六、fcitx5 主题维护

当前统一为 `catppuccin-mocha-sky`：

- `~/.config/fcitx5/conf/classicui.conf` 中 Theme/DarkTheme/LightTheme 全部相同，`UseDarkTheme=True`。
- 主题文件位于 `~/.local/share/fcitx5/themes/catppuccin-mocha-sky`。
- 候选窗、菜单与托盘字体：全部 WenQuanYi Micro Hei，1080P 下 14pt。
- 配置源：`/etc/nixos/home.nix` 与 `/etc/nixos/fcitx5-classicui.conf`，不要在应用内临时改色后忘记回写。

## 七、验收与回滚

每次主要更新至少检查：

```bash
systemctl is-active v2raya docker.service nvdriver-devnodes.service
lsmod | grep nvidia_rs
nvidia-smi
hyprctl configerrors
zpool status -x
cat /home/hougelangley/.config/fcitx5/conf/classicui.conf
```

- 系统回滚：`sudo nixos-rebuild switch --rollback`，或在启动菜单选择上一世代；nvdriver 异常优先选 Generation 38（nvdriver 计算），必要时选 Generation 35（官方 NVIDIA 620.85.02）恢复。
- 启动项数量：`configurationLimit = 5`（`configuration.nix:73`）为过渡期上限；当前实际仅保留 **35/38/39** 三项（2026-12-21 已淘汰 23–34、36、37），确保 Generation 35 过渡回滚锚点不被挤出。阶段 3 退役 Generation 35 后降为 3。禁止 `nix-collect-garbage -d`。
- 只有在确认需要回滚用户文件时才使用 `zfs rollback`；不要用它代替 NixOS 世代回滚。

## 建议节奏

- 每周：检查 nixpkgs 更新与安全修复。
- 每月：检查 NVIDIA/CUDA、Xanmod、DSH 和 v2rayA 的版本与发布说明。
- 每次大版本更新：先快照、test、验证、switch，再重启；最后才清理旧数据。

## 垃圾回收与启动世代

- `boot.loader.systemd-boot.configurationLimit = 5`（过渡期上限），当前启动项 **35/38/39**；确保 Generation 35 过渡回滚锚点不被挤出，阶段 3 退役后降为 3。
- 先重建裁剪启动菜单，再明确删除更早的系统世代，最后执行 `nix-collect-garbage` 与 `nix-store --optimise`。
- 不使用会删除全部旧世代引用的 `nix-collect-garbage -d`，避免破坏保留的回滚项。
- 本轮结果：Nix 释放 61.3 GiB、去重释放 1.2 GiB、Docker 回收 3.249 GB；2026-12-21 启动项淘汰两批后，三个 ESP 均为 3 个 NixOS 启动项（当前 35/38/39，已淘汰 23–34、36、37）。更详细的 nvdriver 配置、验证与回退见 Obsidian《实验：nvdriver 替换官方驱动成功（2026-12-20）》《规划：闭源驱动退场与 nvdriver 迁移路线（2026-12-21）》与《系统：完整更新方案》，Vulkan/vkcube 见《操作：Vulkan 与 vkcube 测试环境（2026-12-21）》。

## 2026-12-21 06:27 · Generation 39 Turing DRM/modeset 与 Vulkan WSI 验收

- 三块 ESP 启动项：35 / 38 / 39，默认 39；已淘汰 Generation 37（上一代 nvdriver 计算世代）。
- 配置：`/etc/nixos/nvdriver-test.nix` 打包 `nvidia_rs.ko`、`nvidia_rs_modeset.ko`、`nvidia_rs_drm.ko` 并加入 `boot.kernelModules`；`nvidia_rs_drm.ko` 依赖 `nvidia_rs_modeset` 与 `drm_ttm_helper`。
- 实机证据：`card0` DRIVER=`nvidia_rs`（PCI 0000:01:00.0），`renderD129`，`/dev/nvidia-modeset`，`nvdriver-devnodes.service` active；`nvidia-smi` 580.196.07 / 8192 MiB；`vkcube --gpu_number 1 --c 120` rc=0；NVIDIA ICD `vulkaninfo --summary` rc=0；用户目视 vkcube 正常；无 Oops/BUG/panic，tainted=12288（预期）。
- 边界：NVIDIA 外接物理 DP/HDMI、PRIME scanout、NVENC/NVDEC、suspend/resume、干净 `rmmod`、完整 CUDA parity 套件未验证；dmesg 有 `RM_CONTROL ... status=0x56` 良性日志。

- **nvdriver Git-first 维护策略（2026-12-21）**：nvdriver 模块一律从上游 git 源码构建；每轮 `git fetch origin` 记录 master 新 HEAD，评估 Turing 显示/DRM/WSI/PRIME/显存/电源方向 PR，可在未合并前引入本地集成分支，但必须记录基线 commit + PR 编号/merge commit，通过 `make modules` 门禁后再 `nixos-rebuild boot` 并由用户重启验收。当前已验证栈：master `6299a01b` + PR #1241 + #1785 + #2097；上游 master `2cef8910`（2026-12-21 观察）尚未导入。完整清单见 `/etc/nixos/nvdriver/STACK.md`（GitHub 同路径）。

## 2026-12-21 21:27 · Generation 41 安装 WPS 365 中文套件

- 配置：`configuration.nix:324-325` 加入 `wpsoffice-cn`（unfree，12.1.2.29183；`allowUnfree` 在 `:105` 已开启）；备份 `configuration.nix.pre-wps-20261221-212536` 不入库。
- 执行与验收：`nixos-rebuild test`/`switch` 均 rc=0，新闭包 `/nix/store/dx9kvz1c7s3rmdg4rsyl2q2ald3lpl5k-nixos-system-p53-27.05.19800101.dirty`，Generation 41 默认；三份 ESP 启动项 38/39/40/41；`wps`/`et`/`wpp`/`wpspdf` 存在、`ldd` 无缺失、5 个桌面入口已注册、Wayland 启动冒烟成功；`nvdriver-devnodes.service` active，三模块正常。
- 详情见 Obsidian《操作：WPS 365 办公套件安装与验证（2026-12-21）》。

## 2026-12-21 21:40 · Generation 42 修复 WPS fcitx5 输入

- WPS 自带 Qt 5.12.12 只读取 `QT_IM_MODULE`；原配置只有 Qt6 的 `QT_IM_MODULES`。增加 `QT_IM_MODULE="fcitx"` 并包装 WPS 四个命令入口注入 `QT_IM_MODULE`、`QT_IM_MODULES`、`XMODIFIERS`、`GTK_IM_MODULE`、`SDL_IM_MODULE`。
- `nixos-rebuild test`/`switch` rc=0；闭包 `/nix/store/f42x9b5fgv49xbhyx9qrf4yc8cy8w4v0-nixos-system-p53-27.05.19800101.dirty`；Generation 42 当前/默认；三份 ESP 启动项 38/39/40/41/42；隔离 HOME 冒烟确认 fcitx 插件 maps 加载；待用户重开 WPS 实测输入。

## 2026-12-21 21:50 · Generation 43：保留最新三个启动项并回收垃圾

- WPS 365 fcitx5：用户确认重开 WPS 后 Ctrl+Space 与中文输入正常。
- 删除系统世代 38/39/40；`configuration.nix:73` `configurationLimit = 3`；当前与默认 Generation 43 `/nix/store/4sxmfhc3klh9mh7zqdlfgp64hpv6f0ms-nixos-system-p53-27.05.19800101.dirty`；profile 与三份 ESP 启动项 41/42/43。
- `nix-collect-garbage`：3334 store paths deleted，13.3 GiB freed，`/nix/store` 30G→22G；`nix-store --optimise`：0 KiB；清理后 `nvdriver-devnodes.service` active、nvdriver 三模块加载、`nvidia-smi` 正常。

## 2026-12-22 20:47 · Generation 45：修复 Caelestia 登录后仅见鼠标

- 症状：Generation 44（2026-12-22 20:26）登录后桌面仅见鼠标，Hyprland 已运行但 Caelestia shell 未加载。
- 根因：新 Caelestia（caelestia-shell 26 提交 rebase 后）把通知模型迁为 C++ QML 插件（`caelestia-qml-plugin`）。`caelestia shell -d`（caelestia-cli 1.0.0）启动 quickshell 时未带插件 QML import path，直接运行新 quickshell 复现：`ERROR: Failed to load configuration ... caused by @services/Notifs.qml[48:5]: NotifStore is not a type`；直接运行 `caelestia-shell` wrapper 时带 `NIXPKGS_QT6_QML_IMPORT_PATH` 包含 `caelestia-qml-plugin/lib/qt-6/qml`，日志 `Configuration Loaded`。
- 修复：`/etc/nixos/hypr-execs-stock.lua:28-32` 将 `hl.exec_cmd("caelestia shell -d")` 改为 `hl.exec_cmd("caelestia-shell")`（直接调用 wrapper），同步到仓库。
- 构建：`nixos-rebuild boot --flake /etc/nixos#p53` rc=0；Generation 45 `/nix/store/wvwyq587pnxf3cil4m44ddddm4azfyp0-nixos-system-p53-27.05.19800101.dirty`；当前默认 45；三份 ESP 启动项 43/44/45；Generation 43 为当前可正常使用的回滚世代。
- 验收状态：待用户重启进入 Generation 45 验证桌面、壁纸、状态栏、启动器与实际可见 Caelestia 界面；验证后更新状态与清理 Generation 44。

## 2026-12-23 17:35 · Generation 47（XanMod 7.3.10 + nvdriver 源码构建 + WPS 30327）

- **源码化**：`overlays/linux-xanmod.nix` + `pkgs/linux-xanmod-7.3.10.nix`（7.3.10-xanmod2，GitLab archive hash）；`overlays/wpsoffice-cn/`（官方 CDN 动态签名 FOD + sha256 `sha256-ezslrLVfZkcZgeKISZDCNQE/6wlyFOgzgV62zBnpiL4=`，30327）；`pkgs/nvdriver/{default.nix,gen-symvers.py}` + `nvdriver.nix`（源码构建三块 `.ko` + `.ko.cer`，删除预编译二进制）；`flake.nix` 的 `nvdriver-src` 固定 `github:HougeLangley/nvdriver?rev=a803cc0b96255c89899eb77325a16483f8ae38e3`（fork 分支 `feat/turing-display-wsi` 已推送）。
- **构建与部署**：集成分支 `feat/source-managed-updates`；`nixos-rebuild build` → 同步 `/etc/nixos` → `nixos-rebuild boot` 生成 Generation 47 `/nix/store/5b5m1wqlaajyqmrd8437cg7brrjjwlag-nixos-system-p53-27.05.19800101.dirty`；三份 ESP 45/46/47，默认 47；快照 `pre-update-20261223-1345`；备份 `*.pre-xanmod-20261223-1345`。
- **验收**：`uname -r` 7.3.10-xanmod2；nvdriver 三模块与 zfs/spl vermagic 均 `7.3.10-xanmod2`；`nvdriver-devnodes.service` active；`nvidia-smi` 580.196.07/8 GiB/P8；`zpool status -x` healthy；`vulkaninfo`/`vkcube --gpu_number 1` rc=0；`hyprctl configerrors` 空；WPS 30327 包装入口 `/nix/store/3lf2hg8…-wpsoffice-cn-fcitx-12.1.2.30327/bin/wps` 与 6 个桌面入口就绪；无 Oops/BUG/panic。
- **未纳入/待验证**：`nvdriver-port` 分支 `07cc7045`（离线门禁/3740 测试通过）待单独上机；WPS GUI/中文输入已由用户确认正常；Expedition 33 已卸载；NVIDIA 外接/PRIME/NVENC/NVDEC/suspend/rmmod 未验证。
- **回滚**：Generation 46（7.3.9-xanmod1 + 预编译 nvdriver + WPS 29183）；配置备份 `/etc/nixos/*.pre-xanmod-20261223-1345`。
- **验收更新（2026-12-23 17:49）**：用户确认 WPS 30327 GUI 与 fcitx5 中文输入正常；《Clair Obscur: Expedition 33》已卸载，不再作为验收项。

> **收尾清理（2026-12-26 21:17）**：删除旧 profile 世代 41/42/43/45/46，仅保留 **47 / 48 / 49**；`nix-collect-garbage` 释放 **25.1 GiB**（1412 路径，`/nix/store` 54G→36G，`/nix` 可用约 368G）；清理 4 个已完成 worktree（保留 branches）与 /tmp 构建/测试产物、测试 coredump；清理后 Generation 49、三模块、nvidia-smi、zpool 与启动项均复检正常。

> **用户验收确认（2026-12-26 21:25）**：WPS 12.1.2.30327 GUI/fcitx 中文输入、QQ 等实机测试一切正常，Generation 49 验收闭环。另用户澄清**雷电口未连接任何设备**；`2c:00.0`/`05:02.0` 暖重启后未再出现在 `lspci` 中，更可能是 Thunderbolt/USB4 控制器自身/固件电源状态问题，与本次更新无直接因果，不影响 NVMe/ZFS/GPU；不使用雷电口可忽略，需要时可尝试完全关机冷启动恢复。

## 2026-12-29 18:25 · Generation 50 全系统更新

- 更新：nixpkgs flake 快照、home-manager `eb92f53d`、caelestia-shell `4d00bb19`、caelestia-cli `1d306637`；DSH 0.39.2、WPS 30327、v2rayA 2.5.18、XanMod 7.3.11 均为上游最新；nvdriver pin `a803cc0b` 保留。
- `nixos-rebuild switch` rc=0；新闭包 `q3lr6qlzzlsl1pkk1w28091s9038khx2-nixos-system-p53-27.05.19800101.dirty`；当前/默认 Generation 50；启动项 48/49/50；kernel/kmods/nvdriver store 与 booted 一致，无需重启；回滚 Generation 49/48。
- 验收：nvdriver-devnodes active；三模块加载；nvidia-smi 580.196.07 / 8192 MiB / P8；failed units 0；zpool healthy；无 Oops/Xid；Caelestia 新版需重新登录会话加载。

## 2026-12-29 19:05 · Generation 51：Orca Remote Server

- 目标：远程服务器用 Orca 管理本机 DeepSeek Harness Agent。本机运行 Orca headless runtime（v1.4.326），远程用 Orca desktop app 或 `orca-ide` CLI 通过 pairing link 连接；优先 ZeroTier 私网或 SSH 隧道，不公网暴露。
- 配置：`pkgs/orca-server.nix`（tarball SHA256 固定）、`orcaServer`、`systemd.user.services.orca-server`（用户 linger 开机启动，PATH mkForce 含 `~/.local/bin`）、防火墙 `ztumn7hm2r` 接口 TCP 6768。
- 验证：test/switch rc=0，Generation 51，启动项 49/50/51；`orca-server.service` active；0.0.0.0:6768 监听；orcad terminal daemon healthy；`orca-ide --version`=1.4.326；ZeroTier/local 配对链接文件 600；临时客户端配对成功 `host name` = `p53 (linux)`；`dsh --version`=0.3.0-rc.4，`dsh --profile acp --help` rc=0。
- 连接：ZeroTier 同网使用 `~/.config/orca-p53-pairing-zt.txt`；否则 SSH 隧道 `ssh -L 6768:127.0.0.1:6768 hougelangley@10.147.17.180 -N` 后使用 `-local.txt`；链接泄露用 `orca-ide pair --address ...` 重新生成。详见 Obsidian《操作：Orca 远程 Agent 管理与控制（2026-12-29）》。
- 边界：未在远端 GUI 交互式执行真实项目/Agent；`dsh-tui` 未安装（可选终端 TUI）；Orca 凭据由本机文件权限保护。回滚选择 Generation 50 或 Generation 49。

## 2026-12-29 22:12 · Generation 54：宿主 `dshCliWrapper` 修复 Orca 宿主机模型探测（最新基线）

- **当前基线**：当前运行与默认启动项均为 **Generation 54**，闭包 `/nix/store/zqaf1z6zjxd1a0qhngx99n9m5r1in7bp-nixos-system-p53-27.05.19800101.dirty`；三份 ESP 启动项 **52 / 53 / 54**（`configurationLimit = 3`）；直接回滚选 **Generation 52**，其次 Generation 51。
- **变更内容**：新增 `dshCliWrapper`（`/run/current-system/sw/bin/dsh`）并在 `orca-server.service` 中补充 `LD_LIBRARY_PATH`，使 Orca 在宿主机非 FHS 环境探测 `dsh --version` 时不再因缺 glib/nss/gtk 等 27 个共享库退出 127。
- **实测证据**：宿主干净环境 `dsh --version` rc=0；Orca RPC `agent models --agent dsh` rc=0、`origin: "probe"`、13 模型；ACP `k3.2-flash` 推理成功；无需重启（内核与 nvdriver 未变）。
- **同步注意**：rsync `/etc/nixos` → `p53-nixos` 必须带 `--exclude='.git/' --exclude='secrets/' --exclude='README.md' --exclude='.gitignore' --exclude='*.pre-*' --exclude='*.bak'`，避免删除仓库专用 `README.md` 与 `.gitignore`。
