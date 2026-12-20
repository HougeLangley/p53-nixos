# ThinkPad P53 · NixOS / Caelestia / NVIDIA 交付记录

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
- 当前（Generation 38，2026-12-21 起；nvdriver 自 Generation 37 启用）内核态使用开源 nvdriver `nvidia_rs.ko`（master `f691271c`，绑定内核 `7.3.9-xanmod1`），用户态与 GSP 使用官方 `580.196.07`；`nvidia-smi` 报告 Driver/CUDA/GSP `580.196.07`/`13.0`/`580.196.07`。长期方向为 nvdriver Rust 驱动；Generation 35 仅作过渡期官方 NVIDIA `620.85.02` 回滚锚点，阶段 3 退役。2026-12-21 已淘汰 Generation 23–34、36，三份 ESP 当前仅保留 **35 / 37 / 38**；`configurationLimit = 5` 暂为过渡上限，Generation 35 退役后降为 3。迁移路线见 Obsidian《规划：闭源驱动退场与 nvdriver 迁移路线（2026-12-21）》。
- CUDA `13.5.79` 已安装，`nvcc` 编译通过；CUDA 冒烟（vector add、managed memory、stream）、cuBLAS 512×512 SGEMM、pinned H2D/D2D/D2H 与 `cudaMalloc` 至 6144 MiB 全部通过（mismatches=0）。官方 620.85.02 下的 `CUDA_DEVICES=1`、`GPU=Quadro RTX 4000 CC=7.5` 验证保留在 Generation 35。
- Vulkan 测试环境（Generation 38）：`configuration.nix` 的 `systemPackages` 增加 `vulkan-tools`（1.4.363.0，提供 `vkcube` 与 `vulkaninfo`）和 `vulkan-loader`。Wayland 下 `vkcube --c 5 --width 320 --height 240` 默认选择 Intel UHD 630（Mesa 26.3.2，Vulkan 1.4.363）并退出 0。NVIDIA ICD（`/run/opengl-driver/share/vulkan/icd.d/nvidia_icd.json` → `libGLX_nvidia.so.0`）在仅加载计算模块时使 `vulkaninfo` 崩溃（`VK_KHR_display`: `vkGetPhysicalDeviceDisplayPropertiesKHR failed with ERROR_UNKNOWN`，rc 139）；待 nvdriver DRM/modeset 可用后再验证 NVIDIA Vulkan。Vulkan 测试请用 `VK_DRIVER_FILES=/run/opengl-driver/share/vulkan/icd.d/intel_icd.x86_64.json` 强制 Intel ICD。
- 已声明 `CUDA_PATH/CUDA_HOME`，并将 toolkit 与 `/run/opengl-driver/lib` 一并纳入运行库路径，避免用户态链接偏差。
- nvdriver 已于 2026-12-20 在 bare-metal 混合显卡模式下重新实验成功：仅加载 `nvidia_rs.ko`（未加载 DRM/modeset/peermem），内屏与桌面仍走 Intel i915；NVIDIA 外接显示、PRIME、NVENC/NVDEC、suspend/resume、干净 `rmmod` 尚未验证。**升级内核/nixpkgs 时优先按新内核重编 `.ko`；只有重编失败、需要恢复时才临时回退官方驱动。** 配置源为 `/etc/nixos/nvdriver-test.nix` 与 `/etc/nixos/configuration.nix:64`，临时回退可重启选 Generation 35 或删除该 import；当前上一 nvdriver 世代为 Generation 37。上游记录：issue #2098、PR #2099。
- **Vulkan 边界（2026-12-21）**：`vkcube --gpu_number 1` 选择 NVIDIA Quadro RTX 4000 后报 `Could not find both graphics and present queues`；Vulkan 探针确认 `vkCreateDevice`、buffer 分配/映射成功，但 NVIDIA 设备在 Wayland 上 `vkGetPhysicalDeviceSurfaceSupportKHR=0`、`presentModes=0`，`/dev/dri` 无 NVIDIA DRM 节点（仅 Intel `card1`/`renderD128`）。根因是 Turing DRM/modeset/display/WSI 尚未实现/加载（上游 Turing DRM/display 25% offline）；当前 Vulkan 呈现/`vkcube` 使用 Intel iGPU，固定 `VK_DRIVER_FILES=/run/opengl-driver/share/vulkan/icd.d/intel_icd.x86_64.json`。

## ZFS 与启动冗余

- `rpool`：三块 NVMe 各 470 GiB 组成三向镜像，任意两块失效仍有第三份系统/home 数据。
- `tank`：两块 1TB 盘的剩余空间组成双向镜像，挂载 `/DATA` 与 Docker。
- 全部启用 LZ4、校验、autotrim、标准 sync；未以关闭同步写换取虚假跑分。
- `/nix` 不做高频快照；其余系统数据与 home 按周期快照，已启用自动 scrub。
- 三块盘各有 2 GiB ESP，均同步 3 个 NixOS 世代（当前 **35 / 37 / 38**；已淘汰 23–34、36）；备用挂载带 `nofail`。

## 软件与服务

- 已安装笔记中的 Caelestia 配套、浏览器、办公、通信、开发、R、Godot/Android、媒体与输入法等软件。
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
