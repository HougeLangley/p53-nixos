# ThinkPad P53 硬件勘察（2026-12-17）

## 机型与固件

- Lenovo ThinkPad P53，机型 20QQS64H00，DMI UUID 43106ecc-356a-11b2-a85c-e08dc626568d。
- BIOS N2NET66W 2.01（2026-03-26），嵌入式控制器 1.14；UEFI 2.60，Secure Boot 关闭，TPM2 可用。
- 安装环境为 Arch Linux Live（内核 7.0.14-arch1-1），有线网络地址 192.168.50.207。

## 计算与图形

- Intel Core i9-9880H：8 核 16 线程，2.30 GHz 基频、4.80 GHz 最大频率，16 MiB L3，支持 VT-x。
- NVIDIA Quadro RTX 4000 Mobile / Max-Q，TU104GLM，PCI ID 10de:1eb6，8 GB 级移动专业卡。
- 当前固件配置只暴露 NVIDIA 显示设备；`lspci` 没有 Intel UHD 630，不能照搬普通 Optimus/PRIME 配置。
- 内屏 eDP-1 原生 1920x1080；另有 HDMI 与 DisplayPort 输出。
- 当前 Arch Live 使用 nouveau；nvdriver 上游对 TU104 的核心支持处于 bring-up，原生显示不能视为成熟日常驱动。

## 内存与电池

- 四条 SO-DIMM：16+16+16+8 = 56 GiB 物理容量，系统可用约 54 GiB。
- Samsung / SK hynix 混装，全部以 DDR4-2667 MT/s 运行，1.2 V。
- SMP 5B10W13901 电池：循环 16 次，满充 88.84 Wh / 设计 90.00 Wh，健康度约 98.71%。

## 三块 NVMe

| 设备 | 型号 | 容量 | 寿命消耗 | 通电 | 介质错误 | 温度（勘察时） |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| nvme0n1 | Fanxiang S500Pro 1TB | 953.9 GiB | 6% | 9942 h | 0 | 45°C |
| nvme1n1 | HS-SSD-E1000 512G | 476.9 GiB | 2% | 3415 h | 0 | 29°C |
| nvme2n1 | Lexar NM610 PRO 1TB | 931.5 GiB | 15% | 9549 h | 0 | 39°C |

- 三者主控均无 DRAM；critical_warning 均为 0，available_spare 均 100%。
- Fanxiang 的 979 条错误日志当前为 Invalid Field in Command，不是介质错误；Lexar 仅 1 条日志。
- 不安全关机计数分别为 135 / 26 / 86，必须保留 ZFS 校验、快照与定期 scrub，不能用 RAID0。

## 外设与网络

- Intel I219-LM 有线网卡（e1000e），Intel BE200 Wi-Fi 7 + 蓝牙（iwlwifi）。
- Intel HDA 音频、NVIDIA HDMI 音频；Genesys GL9755 SD 读卡器。
- Chicony 720p 摄像头、Synaptics Prometheus MIS 指纹读取器、ThinkPad 键盘/触摸板。
- CPU 温度勘察时约 45–53°C，PCH 60°C，未见异常热告警。

## 安装决策

- Xanmod 7.3.9（Clang/LLVM 23.1.6 编译）+ ZFS，UEFI/systemd-boot，NVIDIA 580.196.07 用户态作为 nvdriver 配套。
- rpool：三盘各 470 GiB，三向镜像，任意两块盘失效仍有第三份系统与 home 数据。
- tank：两块 1TB 盘剩余空间组成双向镜像，挂 /DATA 与 Docker。
- 三盘均有 2 GiB ESP，备用 ESP 同步，挂载带 nofail。
- 不采用 Yoga 笔记中的 Lunar Lake NPU、Intel 核显、CachyOS RT 内核或 Btrfs 参数。
