# ThinkPad P53 · NixOS / Caelestia / NVIDIA 交付记录

> **最新状态（2026-12-29 19:05，Generation 51）**：新增 **Orca Remote Server v1.4.326**（`pkgs/orca-server.nix`、`orcaServer` 系统包、`systemd.user.services.orca-server`、防火墙仅 `ztumn7hm2r` 接口放行 TCP 6768、`--refuse-public`）；`orca-ide`/orcad 服务 active 并监听 `0.0.0.0:6768`，远程 CLI 配对实测成功（`orca-ide host name --environment ...` 输出 `p53 (linux)`）；DeepSeek Harness `dsh --profile acp` 可用；启动项 **49 / 50 / 51**，当前与默认 51。配对链接保存于 `~/.config/orca-p53-pairing-zt.txt` / `-local.txt`（含 device token，凭据不入库）。详见 Obsidian《操作：Orca 远程 Agent 管理与控制（2026-12-29）》。


> **最新状态（2026-12-29 18:25，Generation 50）**：`nixos-rebuild switch` 已成功激活 Generation 50（`/nix/store/q3lr6qlzzlsl1pkk1w28091s9038khx2-nixos-system-p53-27.05.19800101.dirty`，默认/当前均为 50，启动项 48/49/50，三份 ESP 同步）。本轮更新 nixpkgs flake 快照（narHash `sha256-ImXzMF0uU8QIoXfKlrcpfTsa22ICVBPxGHyh2TgRhAQ=`）、home-manager `eb92f53d`、caelestia-shell 上游 `1134d70a` + 本地 3 状态栏提交 rebase → `4d00bb19`、caelestia-cli `1d306637`；内核仍为 XanMod 7.3.11-xanmod1 / Clang-LLVM 23.1.7，nvdriver 源码 pin `a803cc0b`、DSH 0.39.2、WPS 12.1.2.30327、v2rayA 2.5.18 均已是上游最新。kernel/kernel-modules/nvdriver store 与 booted 相同，**无需重启**；Caelestia 新版需重新登录/重启 Hyprland 会话生效。快照 `rpool/tank@pre-update-20261229-181746`；`nvdriver-devnodes.service` active、三模块加载、`nvidia-smi` 580.196.07 / 8192 MiB / P8、无 failed units、ZFS healthy、无 Oops/Xid。下文更早的状态段落仅作历史记录；详见 Obsidian《验证：全系统更新（Generation 50，2026-12-29）》。

> **最新状态（2026-12-26 20:38，Generation 49，已重启验收通过）**：本次全系统更新保留用户开发包（`python314`/`uv`/`pkg-config`/`cmake`/`ninja`/`git-lfs`），更新 nixpkgs flake、home-manager `b6cc56a6`、caelestia-shell `aa6f441b`、DSH Desktop `0.39.2`、XanMod `7.3.11-xanmod1`（`overlays/linux-xanmod.nix` + `pkgs/linux-xanmod-7.3.11.nix`，Clang/LLVM 23.1.7）、WPS `12.1.2.30327`；nvdriver 继续以 Nix 源码构建（pin `github:HougeLangley/nvdriver?rev=a803cc0b`）。新增 `overlays/python314-doc.nix`（Sphinx 9.2.0 文档占位）与 `overlays/qq-nettle3.nix`（nettle 4.0 兼容 QQ 旧 librtmp）。`nixos-rebuild build`/`boot` 均 rc=0；新闭包 `/nix/store/13r9s7bpcp20p2410x2sxjw0j7illq3g-nixos-system-p53-27.05.19800101.dirty`；默认启动项 Generation 49，三份 ESP 启动项 **47 / 48 / 49**（`configurationLimit = 3`）。**2026-12-26 20:36 重启验收**：`uname -r=7.3.11-xanmod1`；`nvidia_rs`/`nvidia_rs_modeset`/`nvidia_rs_drm`/`zfs`/`spl` 加载且 vermagic 匹配；`nvdriver-devnodes.service` active；`nvidia-smi` 580.196.07 / 8192 MiB / P8 / 2.15 W / 40°C；NVIDIA ICD `vulkaninfo` rc=0、`vkcube --gpu_number 1 --c 60` rc=0；`zpool status -x` all pools healthy；Hyprland + Caelestia（新 quickshell 路径）+ DSH 0.39.2 + fcitx5 进程正常；WPS wrapper 与 dev 工具版本正确；无 failed units、无 Oops/Xid。WPS GUI/fcitx 输入与 QQ 需用户目视确认；xHCI `0000:2c:00.0` 在暖重启后仍未枚举，需拔掉 Ugreen 存储并冷断电重启（与软件更新无关）。


> **最新状态（2026-12-23 17:35，Generation 47）**：仓库内源码化更新落地并实机验收：XanMod **7.3.10-xanmod2**（Clang 23.1.6、ZFS 2.4.5）、nvdriver 三模块改为 `pkgs/nvdriver` 源码 Nix 构建（fork `HougeLangley/nvdriver` rev `a803cc0b`，Rust 1.100 + kernel.dev）、WPS **12.1.2.30327** local overlay + fcitx5 wrapper。当前/默认 **Generation 47**（`5b5m1wqlaajyqmrd8437cg7brrjjwlag`），三份 ESP 启动项 **45/46/47**，回滚 Generation 46。实机验证：`uname -r`=7.3.10-xanmod2；三块 nvdriver 与 zfs/spl vermagic 匹配；`nvidia_rs`/`modeset`/`drm` 加载、`nvdriver-devnodes.service` active；`nvidia-smi` 580.196.07/8192MiB；`zpool status -x` healthy；`vulkaninfo`/`vkcube --gpu_number 1` rc=0；Caelestia/DSH 0.39.1 正常；WPS 30327 入口与 wrapper 就绪；无 Oops/BUG/panic。WPS GUI 与 fcitx5 中文输入已由用户确认正常（2026-12-23 17:49）；Expedition 33 已卸载，忽略其运行验收；NVIDIA 外接/PRIME/NVENC/NVDEC/suspend/rmmod 仍未验证；`nvdriver-port` 合并分支 `07cc7045` 离线通过但未上机、未进 Gen47。

> **最新状态（2026-12-23 09:25，Generation 46）**：已应用 DSH Desktop `0.39.1`、home-manager `2bceff14`、caelestia-shell `be262f4d`（上游 `5eed782b` + 本地 3 个状态图标定制提交）；`nixos-rebuild switch` 成功，当前/默认 **Generation 46**（`xjh7r888vk9sfkdjwwlwf6xxjsvlvlq0`），三份 ESP 启动项 **43 / 45 / 46**，已删除不可用的 Generation 44。nixpkgs 仍为最新通道 `23bf3288`（内核 7.3.9 / LLVM 23.1.6 无更新）。nvdriver 保持已验证 `a803cc0b`；上游 master `0a5f658a` 与本地显示栈有 11 个文件冲突（约 2600 行冲突块），本次未合并。WPS 12.1.2.30327 与 XanMod 7.3.10 仍只在 nixpkgs 之外，未越权覆盖；BIOS/EC 经 fwupd 检查为最新。DSH 0.39.1/Caelestia 需重启应用或重新登录桌面会话后生效。

> **最新状态（2026-12-22 20:47，Generation 45 待重启验收）**：Generation 44 登录后仅见鼠标的问题已定位并修复。根因：新 Caelestia 的 `caelestia shell -d`（caelestia-cli 1.0.0）调用 quickshell 时未带上 `caelestia-qml-plugin` 的 QML import path，导致 `NotifStore is not a type`、shell.qml 加载失败；`/etc/nixos/hypr-execs-stock.lua` 改为直接启动带插件路径的 `caelestia-shell` wrapper，新 wrapper 实测 `Configuration Loaded`。已 `nixos-rebuild boot` 生成 Generation 45 `/nix/store/wvwyq587pnxf3cil4m44ddddm4azfyp0-nixos-system-p53-27.05.19800101.dirty`，默认 45，三份 ESP 启动项 43/44/45；当前仍运行 Generation 43（可正常使用）。重启进入 Generation 45 后需验证 Caelestia 桌面；若异常可选 Generation 43。

## 最终状态

- NixOS 27.05，主机名 `p53`，UEFI + systemd-boot。
- Xanmod `7.3.9-xanmod1`，由 Clang/LLVM `23.1.6` 编译。
- 用户 `hougelangley` 与 root 密码均已按用户要求设置并实测通过；密码明文未写入 Nix store。
- Hyprland + Caelestia Shell + fcitx5 + portals 已实际运行，内屏 `1920x1080@60`、`scale=1`。
- `nvtop 3.4.0` 已安装。
- fastfetch 的 `uptime -p` 已通过独立 `procps-uptime` 修复，不再报 invalid option。
- ZeroTier 配置仅保留在本机（网络 ID 与分配地址不写入公开仓库），状态 `OK`。

## NVIDIA 与 CUDA 最终形态

- GPU：Quadro RTX 4000 Mobile / TU104GLM，PCI `0000:01:00.0`。
- 当前（**Generation 39**，2026-12-21 06:27 实机验证；nvdriver 自 Generation 37 启用）内核态使用开源 nvdriver `nvidia_rs.ko` + `nvidia_rs_modeset.ko` + `nvidia_rs_drm.ko`（集成 master `6299a01b` + PR #1241 + #1785 + #2097，绑定内核 `7.3.9-xanmod1`），用户态与 GSP 使用官方 `580.196.07`；`nvidia-smi` 报告 Driver/CUDA/GSP `580.196.07`/`13.0`/`580.196.07`。长期方向为 nvdriver Rust 驱动；Generation 35 仅作过渡期官方 NVIDIA `620.85.02` 回滚锚点，阶段 3 退役。2026-12-21 已淘汰 Generation 23–34、36、37，三份 ESP 当前仅保留 **35 / 38 / 39**（默认 39）；`configurationLimit = 5` 暂为过渡上限，Generation 35 退役后降为 3。迁移路线见 Obsidian《规划：闭源驱动退场与 nvdriver 迁移路线（2026-12-21）》。
- CUDA `13.5.79` 已安装，`nvcc` 编译通过；CUDA 冒烟（vector add、managed memory、stream）、cuBLAS 512×512 SGEMM、pinned H2D/D2D/D2H 与 `cudaMalloc` 至 6144 MiB 全部通过（mismatches=0）。官方 620.85.02 下的 `CUDA_DEVICES=1`、`GPU=Quadro RTX 4000 CC=7.5` 验证保留在 Generation 35。
- **Vulkan/WSI（Generation 39 已打通）**：`vkcube --gpu_number 1 --c 120` 选择 NVIDIA Quadro RTX 4000（TU104GLM，Vulkan 1.4.312，Wayland WSI）退出码 0；`VK_ICD_FILENAMES=/run/opengl-driver/share/vulkan/icd.d/nvidia_icd.json vulkaninfo --summary` 退出码 0；`nvidia-smi` 显示 580.196.07，`/dev/dri/card0` 为 `nvidia_rs`、`/dev/dri/renderD129` 为 NVIDIA、`/dev/nvidia-modeset` 存在，`nvdriver-devnodes.service` active。内屏仍由 Intel i915 扫描输出，NVIDIA 负责渲染，属于混合模式 WSI。DP/HDMI 外接显示器仍 disconnected，未验证直接物理屏输出；Vulkan 默认仍可选 Intel UHD 630，测试 NVIDIA 时用 `--gpu_number 1`。
- 已声明 `CUDA_PATH/CUDA_HOME`，并将 toolkit 与 `/run/opengl-driver/lib` 一并纳入运行库路径，避免用户态链接偏差。
- nvdriver 已于 2026-12-20 在 bare-metal 混合显卡模式下重新实验成功，并在 2026-12-21 Generation 39 打通 Turing DRM/modeset + Vulkan Wayland WSI（`vkcube --gpu_number 1` 可用）；使用 `nvidia_rs.ko`/`nvidia_rs_modeset.ko`/`nvidia_rs_drm.ko`，未加载 `nvidia_rs_peermem.ko`。内屏与桌面仍由 Intel i915 扫描输出；NVIDIA 外接物理显示器（DP/HDMI）、PRIME scanout、NVENC/NVDEC、suspend/resume、干净 `rmmod` 尚未验证；dmesg 有良性 `RM_CONTROL ... status=0x56` 日志，无 Oops。**升级内核/nixpkgs 时优先按新内核重编三块 `.ko`；只有重编失败、需要恢复时才临时回退官方驱动。** 配置源为 `/etc/nixos/nvdriver-test.nix` 与 `/etc/nixos/configuration.nix:64`；回退可在启动菜单选 Generation 38（nvdriver 上一代，计算）或 Generation 35（官方 620.85.02 过渡锚点）。上游记录：issue #2098、PR #2099，并已用集成分支验证 #1241/#1785/#2097。
- **Vulkan 边界后续（历史）**：Generation 38 时 `vkcube --gpu_number 1` 报 `Could not find both graphics and present queues`、NVIDIA ICD `vulkaninfo` 段错误（缺 DRM/modeset）；该问题已由 Generation 39 的 `nvidia_rs_modeset` + `nvidia_rs_drm` 解决。

## ZFS 与启动冗余

- `rpool`：三块 NVMe 各 470 GiB 组成三向镜像，任意两块失效仍有第三份系统/home 数据。
- `tank`：两块 1TB 盘的剩余空间组成双向镜像，挂载 `/DATA` 与 Docker。
- 全部启用 LZ4、校验、autotrim、标准 sync；未以关闭同步写换取虚假跑分。
- `/nix` 不做高频快照；其余系统数据与 home 按周期快照，已启用自动 scrub。
- 三块盘各有 2 GiB ESP，均同步 3 个 NixOS 启动项（当前 **35 / 38 / 39**，默认 39；已淘汰 23–34、36、37）；备用挂载带 `nofail`。

## 软件与服务

- 已安装笔记中的 Caelestia 配套、浏览器、办公、通信、开发、R、Godot/Android、媒体与输入法等软件。
- **WPS 365 中文完整办公套件**：`wpsoffice-cn` 12.1.2.29183 已加入 `environment.systemPackages`（`configuration.nix:324-325`，`allowUnfree` 已在 `:105` 开启）；提供 `wps`（WPS 文字/WPS Office）、`et`（WPS 表格）、`wpp`（WPS 演示）、`wpspdf`（WPS PDF）及 5 个桌面入口（桌面 Exec 通过 PATH 命中包装后的 `wps`）；`ldd` 无缺失依赖，Wayland 下启动冒烟启动 `wpsoffice` 与 CEF 子进程；LibreOffice 保留。 2026-12-21 21:40 修复 fcitx5 输入：增加 `QT_IM_MODULE=fcitx` 并用 `symlinkJoin`+`makeWrapper` 包装四个入口注入 Qt5/Qt6/X11 输入法环境变量（配置 `:138`、`:326-345`）。
- Hermes 已移除，改用 DeepSeek Harness Desktop `0.38.1`（dsh-tauri Linux x64 移植版）；已在真实 Wayland 用户会话中通过 Xwayland 启动并显示插件推荐页面。
- 科学上网改用官方 v2rayA `2.5.18`，systemd 服务在线，`http://127.0.0.1:2017/` 已返回 Web 页面。
- 已补齐同版本官方 `v2raya_core 2.5.18`，wrapper 固定 `--v2ray-bin` 与 `--v2ray-assetsdir`；geoip/geosite 存在，`v2raya_core run -test -config` 返回 Configuration OK，解决 core mismatch。
- Clash Verge 的系统包、服务、用户缓存、桌面入口与旧服务数据均已清理，复查无残留。
- Firecrawl 曾完成部署与端到端验证；改用 DSH 后已按用户决定清理全部容器、镜像、卷、网络与源码目录。Docker 引擎与 ZFS 存储配置保留，`docker.service` 正常。
- 临时 Docker 代理与临时自动登录均已移除。
- `hyprland.lua` 的 `module 'hyprland.execs' not found` 已修复：stock 使用原始 execs 启动文件，软件渲染覆盖仅存在于 nvdriver-native 目标；`hyprctl configerrors` 复验为空。
- Caelestia 状态栏的有线与 Wi‑Fi 状态已改为上下排列：有线在上、无线在下；Wi‑Fi 活跃时显示实际信号格数，未连接但启用时显示空心 0 格，关闭时显示 wifi_off；对应 vendored 提交 `0871aba7`，已抓图验证。
- fcitx5 已统一为 Catppuccin Mocha Sky 暗黑主题，Theme/DarkTheme/LightTheme 均一致并启用 UseDarkTheme；候选窗、菜单与托盘字体全部统一为 WenQuanYi Micro Hei 14pt 并重启验证。
- 完整垃圾回收已执行：Nix GC 释放 61.3 GiB、硬链接去重释放 1.2 GiB、Docker 回收 3.249 GB；只保留当前与最近两个系统世代。

## 硬件摘要

- i9-9880H（8C/16T），56 GiB 物理内存（约 54 GiB 可用），DDR4-2667。
- 电池循环 16 次，满充约为设计值 98.71%。
- 三块 NVMe 均为无 DRAM 型号，SMART critical_warning=0、介质错误=0。
- Lexar 寿命消耗 15%，Fanxiang 6%，HS 2%；三者 unsafe shutdown 历史较高，因此未采用 RAID0。
- Intel BE200 Wi-Fi 7 / 蓝牙、I219-LM 有线、720p 摄像头、Synaptics 指纹、SD 读卡器。

## 未包含秘密的边界

- DeepSeek Harness 的模型服务与账户凭据需用户自行配置；桌面应用和本地依赖已交付。
- v2rayA 的节点/订阅需用户在 Web 面板导入，未伪造代理出口可用性。
- Hindsight 的私有 API 环境未提供，未伪造可运行状态。
- ZeroTier 授权已实际完成并为 OK。
- 密码按用户指定为弱密码；若机器暴露到不可信网络，建议立即更换。
- ZFS 镜像与快照不是异地备份，重要数据仍应另做离线/异地备份。

## 2026-12-21 20:08 · Generation 40 游戏修复与闭源锚点退役

- **根因**：Expedition 33（AppID 1903340，Proton Experimental 11.0-100 / VKD3D-Proton D3D12）启动即 UE 5.4.4 `GPUCrash`；崩溃时刻 dmesg 均有 `nvidia_rs: rt RM_CONTROL cmd=0xfe0101 status=0x51 size=229392`（`NV00FE_CTRL_CMD_SUBMIT_OPERATIONS` / `NV_ERR_NO_MEMORY`）。对照上游 PR #1529 的 D3D12 稀疏资源突发队列满描述一致。
- **修复**：集成分支 `feat/turing-display-wsi`（master `6299a01b` + #1241 + #1785 + #2097）cherry-pick PR #1529 三提交 `936b4e5d`、`fef1e8a4`、`9c0cc8a9`，解决 `src/nvidia/kernel/gsp_route.rs` 测试冲突后 HEAD `a803cc0b`；`make modules` 通过模块门禁，新 `nvidia_rs.ko` SHA-256 `2b2f676942b446c8e2f59ec65e336e16c5316a3842fd01ca368043e2d7d04622`。
- **验收**：Generation 40 `/nix/store/li1pbr511rkzifng6arzr1jidl6c1cgj-nixos-system-p53-27.05.19800101.dirty`；`nvidia_rs`/`nvidia_rs_modeset`/`nvidia_rs_drm` 加载、`nvdriver-devnodes.service` active；重启后 dmesg `cmd=0xfe0101` 与 `status=0x51` 行数均为 0，无 Oops/BUG/panic/Xid；游戏运行约 3.5 分钟成功，存档与 pipeline cache 更新，无新崩溃；用户反馈帧率略低但可玩。
- **启动项**：已删除 Generation 35（最后的闭源 620.85.02 锚点）；三份 ESP 与 profile 均为 **38 / 39 / 40**，默认 **40**；`configurationLimit` 仍为 5（暂未降为 3）。Generation 38 = nvdriver 计算基线，Generation 39 = nvdriver DRM/modeset/Vulkan（含 mem_mapper bug）。
- **文档**：Obsidian《验证：Clair Obscur Expedition 33 在 nvdriver 上运行成功（Generation 40，2026-12-21）》记录完整症状、根因、修复、冲突处理、验收与经验。

## 2026-12-21 06:27 · Generation 39（Turing DRM/modeset + Vulkan WSI 成功）

- 构建：`feat/turing-display-wsi` = master `6299a01b` + PR #1241（Turing C57D/C57E/BlankHeadEvo） + #1785（Wayland WSI ksysmem） + #2097（hotplug）；`nvidia_rs_drm.ko` 缺的 `drm_fbdev_ttm_driver_fbdev_probe` 由 `drm_ttm_helper.ko` 导出，已补 `Module.symvers`。
- 生成 Generation 39 `/nix/store/yp541k316j352jzfjxxz9bxl6cpc2576-nixos-system-p53-27.05.19800101.dirty`；三模块随系统加载：`nvidia_rs`、`nvidia_rs_modeset`、`nvidia_rs_drm`；`nvidia-devnodes.service` active。
- 实机验收（boot_id `0d808fd1-978f-4686-859c-2ca087f1b249`，06:27 CST）：`card0` driver `nvidia_rs`（PCI `0000:01:00.0`），`renderD129`，`/dev/nvidia-modeset`；`nvidia-smi` 580.196.07 / 8192 MiB；`vkcube --gpu_number 1 --c 120` rc=0（Wayland WSI，Vulkan 1.4.312，DiscreteGpu）；NVIDIA ICD `vulkaninfo --summary` rc=0；用户目视确认 vkcube 显示（截图 `/home/hougelangley/.cache/caelestia/screenshots/20261221062923`）；无 Oops/BUG/panic，`tainted=12288`（out-of-tree + unsigned，符合预期）；dmesg 有 `RM_CONTROL cmd=0x2080852f status=0x56` 等良性日志。
- 边界：NVIDIA 外接物理 DP/HDMI（当前 disconnected）未验证；`nvidia_rs_peermem` 未加载；NVENC/NVDEC、suspend/resume、干净 `rmmod`、完整 25/25 CUDA parity 未验证。
- 退役：已删除 Generation 37；三份 ESP 为 35 / 38 / 39，默认 39；下一步在 Generation 39 稳定后退役 Generation 35 并把 `configurationLimit` 从 5 降为 3。

- **nvdriver Git-first 跟进（2026-12-21）**：所有 nvdriver 模块必须从上游 git 源码构建；优先使用最新 master 并在有价值 PR 未合并前提前引入本地集成分支（`feat/turing-display-wsi`），经门禁、构建、试验世代与实机验收后落地。当前已验证栈为 master `6299a01b` + PR #1241/#1785/#2097；上游最新观察 `2cef8910` 待评估。完整策略、构建步骤、验收命令与 PR 候选池见 [`nvdriver/STACK.md`](nvdriver/STACK.md) 及 Obsidian《维护：nvdriver Rust 上游 Git 与 PR 跟进方案》。

## 2026-12-21 21:40 · Generation 42 修复 WPS fcitx5 输入

- 根因：WPS 自带 Qt 5.12.12 只认 `QT_IM_MODULE`；配置只有 `QT_IM_MODULES="wayland;fcitx"`。修复前 WPS `/proc/3798/environ` 无 `QT_IM_MODULE`，maps 无 `libfcitxplatforminputcontextplugin.so`；fcitx5 Fcitx4 Frontend 已启用。
- 修复：`configuration.nix:138` 加 `QT_IM_MODULE="fcitx"`；`:326-345` 包装 `wps/et/wpp/wpspdf` 入口（`QT_IM_MODULE=fcitx`、`QT_IM_MODULES=wayland;fcitx`、`XMODIFIERS=@im=fcitx`、`GTK_IM_MODULE=fcitx`、`SDL_IM_MODULE=fcitx`）。备份 `configuration.nix.pre-wps-fcitx-20261221-213949` 不入库。
- 验收：`nixos-rebuild test`/`switch` rc=0；闭包 `/nix/store/f42x9b5fgv49xbhyx9qrf4yc8cy8w4v0-nixos-system-p53-27.05.19800101.dirty`；Generation 42 当前/默认；三份 ESP 启动项 38/39/40/41/42；隔离 HOME 冒烟确认插件加载；旧 WPS 进程需用户完全退出重开并实测 Ctrl+Space。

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

- `nix flake update` 更新 nixpkgs 快照、home-manager `eb92f53d`、caelestia-shell `4d00bb19`（上游 `1134d70a` + 本地 3 提交）、caelestia-cli `1d306637`；内核/LLVM/nvdriver store 与 Generation 49 相同。
- `nixos-rebuild switch` rc=0；当前/默认 Generation 50，启动项 48/49/50（三份 ESP），无需重启。
- 验收：nvdriver 三模块 + devnodes active；`nvidia-smi` 580.196.07 / 8192 MiB / P8；`systemctl --failed` 空；ZFS healthy；无 Oops/Xid；Caelestia 新版需重新登录会话加载。
- 快照：`rpool/tank@pre-update-20261229-181746`；配置/flake 备份 `*.pre-update-20261229-181746`。

## 2026-12-29 19:05 · Generation 51：Orca Remote Server

- 新增 `pkgs/orca-server.nix`（Orca v1.4.326 官方 tarball 固定 hash）并接入 `configuration.nix`；`orcaServer` 加入系统包；用户服务 `systemd.user.services.orca-server`（`orca-ide serve --bind 0.0.0.0 --port 6768 --pairing-address 10.147.17.180 --refuse-public --json`），PATH 用 `lib.mkForce` 包含 `/home/hougelangley/.local/bin`（`dsh` shim）；防火墙仅 `ztumn7hm2r` 接口放行 TCP 6768。
- `nixos-rebuild test` 首次因 user service PATH 冲突失败，修正后 test/switch 均 rc=0；当前/默认 Generation 51，启动项 49/50/51，闭包 `/nix/store/5b1rcd01qg3av0gm6z3amp9j7s0a35f5-nixos-system-p53-27.05.19800101.dirty`。
- 验收：`orca-server.service` active、监听 0.0.0.0:6768、orcad/terminal daemon healthy；`orca-ide 1.4.326`；配对链接文件 mode 600；临时客户端 profile `environment add` rc=0，`host name` = `p53 (linux)`；`dsh --profile acp --help` rc=0；nvdriver/nvidia-smi 未受影响。
- 边界：未在远端实际打开 Orca desktop GUI 或运行真实项目/Agent；`dsh-tui` 未安装（可选 TUI）；配对链接含 device token，不入库；Orca 服务凭据由本机用户目录权限保护。回滚：重启选 Generation 50 或删除配置块后 `nixos-rebuild switch`。

## 2026-12-29 22:12 · Generation 54：宿主 `dshCliWrapper` 修复局域网 Orca 模型发现

- **根因**：局域网 Orca 客户端（`10.147.17.234`）经 SSH 在宿主机拉起 `~/.orca-remote/.../orcad`（端口 6800），调用 `~/.local/bin/dsh --version` 时因宿主机非 DSH AppImage FHS 容器、缺 `libglib-2.0.so.0` 等 27 个共享库而 rc=127，触发 Orca `minimumVersions` 前置拦截，根本不发起 ACP 探测（Gen 52 的 ACP 供应商同步虽已生效但跨不过该拦截）。
- **修复**：`configuration.nix` 新增 `dshCliWrapper`（`writeShellScriptBin "dsh"`，入 `environment.systemPackages`）并加入 `LD_LIBRARY_PATH`；`~/.local/bin/dsh` shim 自动重定向至 `/run/current-system/sw/bin/dsh`。wrapper 导出 `ELECTRON_RUN_AS_NODE=1` 与 `LD_LIBRARY_PATH`（`lib.makeLibraryPath` 覆盖缺失 Electron 库 + `/run/opengl-driver/lib`），直接 `exec` `deepseek-harness-desktop-0.39.2-extracted` 的 Electron 二进制加载 `core.asar/node_modules/@deepseek-ai/dsh/lib/bin.js`（不改 PATH、不调外部 `dirname`，规避 Gen 53 的 PATH 剥离坑）；`orca-server.service` 亦补充 `LD_LIBRARY_PATH` 并调整 PATH 顺序。备份 `/etc/nixos/configuration.nix.pre-dsh-ld-20261229-221117`（600，不入库）。
- **switch 与验收**：`nixos-rebuild switch --flake /etc/nixos#p53` rc=0，当前/默认 Generation **54**（闭包 `/nix/store/zqaf1z6zjxd1a0qhngx99n9m5r1in7bp-nixos-system-p53-27.05.19800101.dirty`），启动项 **52 / 53 / 54**，内核 `7.3.11-xanmod1` 不变、无需重启。干净宿主环境及 SSH `orcad`（PID 5490）原始 env 下 `~/.local/bin/dsh --version` 均 rc=0（`0.3.0-rc.4`）；Orca RPC `agent installed` 识别 `DeepSeek Harness`，`agent models --agent dsh` 返回 `origin: "probe"` 的 13 个模型；ACP `k3.2-flash` + `reasoning_effort=high` 真实推理返回 `ORCA_P53_OK`。
- **运维边界**：`orca-server.service` 重启会轮换 pairing token，22:13 已刷新 `~/.config/orca-p53-pairing-{local,zt}.txt`（mode 600）；SSH 模式不依赖该 token。未来升级 DSH Desktop 版本时需同步更新 `dshCliWrapper` 中的 Electron store 路径。回滚选 Generation 52（含 ACP 同步）或 Generation 51。

## 2026-12-30 17:08 · Generation 57：nvdriver v0.5.0 正式版升级（含 GSP 固件修复与验收）

- **升级与 pin**：nvdriver 从 fork `a803cc0b`（旧 master + 手动叠 PR）升级为上游官方 release **v0.5.0**（`9d0dd32c`），`nvdriver-src` 直接 pin `github:nvdriver/nvdriver/9d0dd32c1a08968b77a6ede0cebad6ed4d700868`；`pkgs/nvdriver` 版本号标为 `0.5.0`。离线集成上游 `tools/check_kernel_module.py` 门禁 `passed=true`，产物保持三模块。
- **Gen 56 踩坑与根因**：首次候选 Gen 56 用 `driver_version=auto` 重启后 `nvidia-smi` 无设备。根因是 Gen 55 的 nixpkgs 更新将 `legacy_580` 固件升至 `580.196.11`（内嵌 `.fwversion` 为 `580.196.11`），而 v0.5.0 的 `gsp_image.rs` 仅支持固定 `.fwversion` 枚举，`auto` 又推导 `580.178.04` 目录，日志报 `nvidia/580.178.04/gsp_tu10x.bin` 与 `nvidia/580.196.07/gsp_tu10x.bin` `error -2`。
- **Gen 57 修复**：`nvdriver.nix` 新增 `nvGsp58007 = config.boot.kernelPackages.nvidiaPackages.dc_580.firmware` 加入 `hardware.firmware`（注入精确内嵌 `580.196.07` 的 `gsp_tu10x.bin` 路径，保留原 `nvUser.firmware`）；`extraModprobeConfig` 改为 `gsp_abi=580 driver_version=580.196.07`。
- **实机验收（2026-12-30 17:03 重启进 Gen 57）**：内核 `7.3.11-xanmod1`；日志 `GSP-RM release ... 1 0 0 0`、`GSP-RM up` result=0（约 328ms），本次启动无 `image missing`/`boot failed`/Xid/Oops；`nvidia-smi` `580.196.11` Quadro RTX 4000 8192MiB；`vulkaninfo` 正常、`vkcube --gpu_number 1 --c 30` rc=0；ZFS healthy、0 failed units、宿主 `dsh` `0.3.0-rc.4`、WPS fcitx wrapper 正常、Orca RPC 13 模型与 `orca-server.service` 正常。
- **收尾**：淘汰 Gen 56（失败）与 Gen 53，保留 **54 / 55 / 57** 三个已验证世代（默认 57，直接回滚 55）并安全 GC（不带 `-d`），本次回收 186 个路径、释放 2.9 GiB（叠加当日 Gen 55 的 25.6 GiB，当日累计约 28.5 GiB），`/nix/store` 已用约 27G；详细验证记录见 Obsidian《验证：nvdriver v0.5.0 升级与 GSP 固件修复（Generation 57，2026-12-30）》。
