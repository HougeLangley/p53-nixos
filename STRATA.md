# ThinkPad P53 · Strata 实测记录

## 环境与结论

- **最终状态：用户已决定完全放弃 Strata 推理引擎。全部模型、组件、配置、进程和缓存已清理。**
- 经用户明确授权，`rpool/home` 的自动快照也已删除，home 可用空间恢复至约 381 GB；Docker 引擎与 v2rayA 保持正常。
- Strata Terminal 0.1.83，官方签名安装，Linux x86_64 + NVIDIA CUDA 13 引擎。
- GPU：Quadro RTX 4000 / 8 GiB，NVIDIA 620.85.02；系统可用内存约 54 GiB。
- 三个候选模型均曾完成本地下载、加载和真实 API 推理，没有使用 Docker。

## 实测结果

| 模型 | 下载规模 | 上下文 | 生成速度 | 显存 | 验证结果 |
| --- | ---: | ---: | ---: | ---: | --- |
| Inkling-2-Mini SQ-10 | 11.1 GB | 128K | 16.8 tok/s | 约 6.2 GiB | 96 tokens 约 6 秒，API 成功 |
| Qwen3.6-35B-A3B UD-Q4_K_XL | 22.9 GB | 8192 | 26.6 tok/s | 约 7.7 GiB | 96 tokens 约 4 秒，API 成功 |
| Qwen3.8-Flash-Next Coder IQ1_M | 58.4 GB | 8192 | 5.9 tok/s | 约 7.3 GiB | 128 tokens 约 22 秒，代码 API 成功 |

- SQ-10 加载后内存使用约 34 GiB，冷专家部分在 CPU/主机内存执行。
- Qwen3.6 的 16K 上下文实测 OOM，8K 可工作；推理时内存约 34 GiB，并出现少量 swap 使用。
- Coder 关闭视觉与 drafter 后下载 58.4 GB，推理时内存约 37 GiB；生成速度明显慢于另外两个模型。
- 三个模型合计及辅助数据约占用 88 GB 磁盘，测试后 home 分区仍余约 291 GB。
- 后续 1M 上下文测试在默认 KV、q4_0、tier C 与缩小 prefill 四条路径下均在初始化阶段 OOM；1M 也超过模型原生 256K 训练上下文。清理前已恢复到 8192 正常工作配置。

## 发现的问题与处理

- Qwen3.6 的运行配置生成器会写入 `--mtp 2`，启动器随后尝试打开相对路径 `2`，报 `[Errno 13] Permission denied: '2'`。
- 通过 strace 定位后，删除 Strata 自有 JSON 配置中的该无效参数，模型即可进入加载阶段；没有修改模型文件、系统权限或 NVIDIA 驱动。
- Qwen3.6 在 128K/16K 下均发生显存不足，最终以 8192 + vision off + drafting off 验证成功。
- Coder 在 8192 + vision off + drafting off 下正常，无需额外配置补丁。

## DSH 接入

OpenAI-compatible：

- Base URL：`http://127.0.0.1:8080/v1`
- API Key：`strata-local`
- 当前模型 ID：`qwen3.8-flash-next-coder-iq1_m`

Anthropic-compatible：

- `ANTHROPIC_BASE_URL=http://127.0.0.1:8080`
- `ANTHROPIC_API_KEY=strata-local`
- `/v1/messages` 已实测返回 Anthropic 格式响应。

## 使用建议

- 轻量与交互体验优先：Inkling-2-Mini SQ-10。
- 通用能力与本机速度平衡优先：Qwen3.6 UD-Q4_K_XL。
- 编程工具调用优先：Coder IQ1_M，但需接受明显更高的下载、内存和生成延迟。
- 同时只运行一个模型；切换前停止当前服务，避免 8 GiB 显存上的资源争用。
