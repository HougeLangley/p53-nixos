# nvdriver Rust 驱动构建清单（Git-first）

> 这台 ThinkPad P53（TU104GLM / Quadro RTX 4000 Mobile，`10de:1eb6`）的 nvdriver 内核模块一律从 **git 源码**构建，不直接用发行版旧二进制；远端配置 (`/etc/nixos`) 与 GitHub 仓库 (`HougeLangley/p53-nixos`) 必须与本清单保持一致。


## 已实机验收的最新版本（Generation 57，2026-12-30 17:03 重启验收）

| 项目 | 值 |
| --- | --- |
| 上游版本 | 官方正式 release **v0.5.0**（commit `9d0dd32c1a08968b77a6ede0cebad6ed4d700868`），`flake.nix` 中 `nvdriver-src` pin `github:nvdriver/nvdriver/9d0dd32c1a08968b77a6ede0cebad6ed4d700868`（不再走本地 fork 合并栈） |
| 用户态 / GSP 固件 | 用户态 `nvUser = nvidiaPackages.legacy_580`（随 nixpkgs 现为 `580.196.11`）；GSP 固件额外固定 `nvGsp58007 = nvidiaPackages.dc_580.firmware` 加入 `hardware.firmware`（提供内嵌 `.fwversion = 580.196.07` 的精确 GSP 镜像） |
| 模块参数 | `options nvidia_rs pci_target=0000:01:00.0 runtime_engines=1 ga10x_gsp=1 gsp_abi=580 driver_version=580.196.07 uvm_sysfs_compat=1`（`gsp_abi` 显式 580；`driver_version=580.196.07` 与固件镜像精确一致，宽容协商 `580.196.11` 用户态） |
| 离线门禁 | Nix 构建内集成上游 `tools/check_kernel_module.py` 通过（`passed: true`、`ibt_gate_enforced: true`）；产物保持三模块（`nvidia_rs`、`nvidia_rs_modeset`、`nvidia_rs_drm`），vermagic `7.3.11-xanmod1` |
| 实机验收 | 2026-12-30 17:03 重启进入 Generation 57（闭包 `/nix/store/sjc5bnqz9p7pqiw45f4as8kfjpcwkr02-nixos-system-p53-27.05.19800101.dirty`）；内核日志 `GSP-RM release ... 1 0 0 0`、`GSP-RM up` result=0（约 328ms），0 次 `matching release image missing` / `boot failed` / Xid / Oops；`nvidia-smi` `580.196.11` 正常、`vulkaninfo` 枚举 Quadro RTX 4000、`vkcube --gpu_number 1 --c 30` Wayland 下 rc=0、ZFS healthy、0 failed units、Orca RPC 13 模型正常 |
| 失败教训（Gen 56 教训） | 直接 pin v0.5.0 但用 `driver_version=auto`（推导 580.178.04）且未固定 580.196.07 固件目录时，因 nixpkgs `legacy_580` 已升至 580.196.11（内嵌版本不符）而报 `Direct firmware load ... failed with error -2`，`nvidia-smi` 无设备。修复即固定 `dc_580.firmware` 并将 `driver_version` 设为 `580.196.07`。**后续升级 nixpkgs 或 nvdriver 时必须同时核对 GSP 内嵌版本与 `nvidia/<ver>/` 固件目录路径** |
| 回滚锚点 | 保留已验证的 Generation 54、55 与当前 57（失败的 Gen 56 在收尾 GC 中淘汰），直接回滚 **Generation 55** |

## Git-first 原则

1. **源码优先**：所有模块必须从 nvdriver git 源码构建，记录基线 commit + PR 编号 + merge commit；不手改 `.ko` 二进制。
2. **PR 提前引入**：当上游出现对 Turing（TU10x/TU104）、显示/DRM/modeset、Wayland WSI/PRIME、显存/内存管理、电源、稳定性有价值的 PR 时，可在未合并前引入本地集成分支；每条 PR 必须记录编号、理由、是否已合并/冲突、验证结果。只引入单一议题或明确堆栈，避免把无关实验一起带入。
3. **单一集成分支**：`/home/hougelangley/nvdriver` 保持 `origin` 指向 `https://github.com/nvdriver/nvdriver`；每次更新从 `origin/master` 建/重置集成分支，按顺序 merge/cherry-pick 选定 PR。存在冲突时先解决或延迟，不强行堆叠导致不可验证。
4. **先构建门禁，后实机**：`make modules` 必须通过 `tools/check_kernel_module.py` 门禁（当前 Gen 39 通过：`passed:true`，`largest_stack:1016`，`ibt_gate_enforced:true`）；任何门禁失败不得进入 boot 世代。
5. **可回滚**：新分支先构建、`nixos-rebuild boot` 安装试验世代，由用户重启验证；保留上一代 nvdriver 直到稳定；不删除旧世代直到新世代验收通过。Generation 35 已按迁移路线退役，当前只保留 nvdriver 世代（38/39/40）。
6. **证据闭环**：实机验收后同步更新本文件、`DELIVERY.md`、`SYSTEM_UPDATE_PLAN.md`、Obsidian 笔记与 GitHub；失败也要记录失败边界与回滚结果。

## 构建与打包流程（需重建时）

前提：内核 headers 位于 `/tmp/kbuild`（用 `/nix/store/1039dxs4v73ya3zbx4i39i9gy7piqh1h-source` 源码 + 当前内核 config 执行 `make LLVM=1 olddefconfig prepare modules_prepare`，并用实际 clang 路径作为 `CC/HOSTCC` 命令行参数）。若 `/tmp/kbuild` 丢失，需要按《系统：完整更新方案》重新生成；不要在未准备 headers 的情况下构建。

```sh
cd /home/hougelangley/nvdriver

# 1) 更新并建立集成分支（示例：保留已验证栈；引入新 PR 时在此后 merge）
git fetch origin
git checkout -B feat/turing-display-wsi <verified-base>
git merge --no-ff <pr-branch> ...   # 逐条记录 PR 编号/合并结果

# 2) 构建（CC/HOSTCC 必须是 make 命令行参数，不能只放环境变量）
nix-shell /tmp/nvdriver-env.nix --run "make -j12 modules \
  KERNEL_SOURCES=/nix/store/1039dxs4v73ya3zbx4i39i9gy7piqh1h-source \
  KERNEL_OUTPUT=/tmp/kbuild \
  CC=/nix/store/z6isqywni6hl1xsy53g1lww6kj4z1j3x-clang-23.1.6/bin/clang \
  HOSTCC=/nix/store/z6isqywni6hl1xsy53g1lww6kj4z1j3x-clang-23.1.6/bin/clang"

# 3) 依赖修正（仅当头部树是 vmlinux-only 的局部 Module.symvers 时需要）
grep -q 'drm_fbdev_ttm_driver_fbdev_probe' /tmp/kbuild/Module.symvers || \
  printf '0x00000000\tdrm_fbdev_ttm_driver_fbdev_probe\tdrm_ttm_helper\tEXPORT_SYMBOL\t' >> /tmp/kbuild/Module.symvers
# 然后重跑第 2 步；nvidia_rs_drm.ko 的 depends 应含 drm_ttm_helper

# 4) 检查模块与依赖
for m in nvidia_rs nvidia_rs_modeset nvidia_rs_drm; do
  modinfo -F name -F depends -F vermagic kernel-open/$m.ko
done

# 5) 安装到系统配置（需要 root；用已授权的 sudo 流程）
#    nvdriver-test.nix 要求每个 .ko 有同名 .ko.cer 侧车，复用现有 nvdriver/nvidia_rs.ko.cer 即可
sudo install -Dm644 kernel-open/nvidia_rs.ko        /etc/nixos/nvdriver/nvidia_rs.ko
sudo install -Dm644 kernel-open/nvidia_rs_modeset.ko /etc/nixos/nvdriver/nvidia_rs_modeset.ko
sudo install -Dm644 kernel-open/nvidia_rs_drm.ko    /etc/nixos/nvdriver/nvidia_rs_drm.ko

# 6) 构建试验世代（不要由 agent 自行 reboot；由用户重启验证）
sudo nixos-rebuild boot --flake /etc/nixos#p53
```

## 实机验收命令

```sh
readlink -f /run/current-system
lsmod | grep -E '^nvidia_rs(_modeset|_drm)?\b'
systemctl is-active nvdriver-devnodes.service
ls -l /dev/dri/card0 /dev/dri/renderD129 /dev/nvidia-modeset
nvidia-smi
vkcube --gpu_number 1 --c 120
VK_ICD_FILENAMES=/run/opengl-driver/share/vulkan/icd.d/nvidia_icd.json \
  VK_DRIVER_FILES=/run/opengl-driver/share/vulkan/icd.d/nvidia_icd.json \
  vulkaninfo --summary
# 回归计算路径（编译好的测试程序在 /tmp 可重跑；必要时重编 CUDA 冒烟）
```

验收通过标准：三模块加载、`card0` DRIVER=`nvidia_rs`、`nvdriver-devnodes.service` active、`nvidia-smi` 580.196.07、`vkcube --gpu_number 1` rc=0、NVIDIA ICD `vulkaninfo --summary` rc=0、无 Oops/BUG/panic（`tainted=12288` 为 out-of-tree+unsigned 预期；dmesg 允许 `RM_CONTROL ... status=0x56` 良性日志）。

## 已知边界与后续优先项

- 未验证：NVIDIA 物理 DP/HDMI 外部输出（当前 connector disconnected）、PRIME scanout、NVENC/NVDEC、suspend/resume、干净 `rmmod`/重载、完整 25/25 CUDA parity 与压力测试。
- 后续跟进方向：优先评估 Turing 显示/DRM、PRIME/external display、Vulkan WSI、显存/内存管理、电源与 teardown 相关的上游 PR（例如当前仍开放的 #1233、#1240、#1227 等）；每次引入都按本文件记录并实机验证。
- 系统级回滚：启动菜单选 Generation 38（nvdriver 上一代）或 Generation 35（官方 620.85.02）；不要清理 Generation 35，直到完成阶段 3 退役决策。

最后更新：2026-12-21（Generation 39 实机验收；上游 master 最新观察 `2cef8910` 待评估）。
