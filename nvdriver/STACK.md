# nvdriver Rust 驱动构建清单（Git-first）

> 这台 ThinkPad P53（TU104GLM / Quadro RTX 4000 Mobile，`10de:1eb6`）的 nvdriver 内核模块一律从 **git 源码**构建，不直接用发行版旧二进制；远端配置 (`/etc/nixos`) 与 GitHub 仓库 (`HougeLangley/p53-nixos`) 必须与本清单保持一致。

## 当前已部署并实机验证的版本（Generation 40，2026-12-21 20:02）

| 项目 | 值 |
| --- | --- |
| 本地源码目录 | `/home/hougelangley/nvdriver` |
| 集成分支 | `feat/turing-display-wsi`（HEAD `a803cc0b`） |
| 基线 master | `6299a01b`（2026-12-20；证据：Gen39 实机验收） |
| 已引入上游 PR | `#1241`（Ada/Turing display，Turing C57D/C57E + BlankHeadEvo，merge `9a101792`）、`#1785`（Wayland WSI ksysmem 页，merge `3ed1b6bd`）、`#2097`（display hotplug，merge `9b4dbb9e`）、`#1529`（mem_mapper 队列满返回 `NV_ERR_NOT_READY`，cherry-pick `936b4e5d`/`fef1e8a4`/`9c0cc8a9`，合并测试冲突保留 `mem_mapper_clear(idx)`） |
| 未合入（因冲突暂缓） | `#1233`（explicit sync/color/VRR）、`#1240`（hybrid external HDMI）、`#1227`（teardown）；`#1421` 已被 `#1241` 覆盖 |
| 内核 / 用户态 | Linux `7.3.9-xanmod1`（Clang/LLVM 23.1.6）；官方用户态 + GSP `580.196.07`（`gsp_tu10x.bin`） |
| 已部署模块 | `nvidia_rs.ko`、`nvidia_rs_modeset.ko`、`nvidia_rs_drm.ko`（`nvdriver-test.nix` 安装到 `/etc/nixos/nvdriver/`，全部加载） |
| 实机验证 | Generation 39：`vkcube --gpu_number 1 --c 120` rc=0（Wayland WSI，Vulkan 1.4.312）；NVIDIA ICD `vulkaninfo --summary` rc=0；`card0` DRIVER=`nvidia_rs`，`renderD129`，`/dev/nvidia-modeset`；CUDA/cuBLAS/显存分配/固定内存已通过。Generation 40（PR #1529）：Hades II 运行成功；《Clair Obscur: Expedition 33》运行约 3.5 分钟成功且无新崩溃，dmesg 中 `cmd=0xfe0101`/`status=0x51` 为 0；帧率略低但可玩。 |
| 回滚 | 启动菜单仅保留 **Generation 38**（nvdriver 计算基线）、**Generation 39**（nvdriver DRM/Vulkan，含 mem_mapper bug）与 **Generation 40**（当前，默认）；**Generation 35（官方 620.85.02）已于 2026-12-21 退役** |
| 上游反馈 | PR #1529 验证评论：<https://github.com/nvdriver/nvdriver/pull/1529#issuecomment-7911504297> |

**检出到的上游新提交（尚未导入，需下一轮评估/构建/实机复测）：** 2026-12-21 17:54 查询时 `origin/master` 已推进到 `2cef8910ff05d82c671f9ec2a82ccf5faff56442`；当前 Gen 39 仍基于已验证的 `6299a01b` + 上述 3 个 PR，不把未测的 master 直接当可用版本。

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
