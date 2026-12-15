---
title: "Pulsed Media Seedbox AI API：模型选择、性价比与 Zed 配置"
description: "介绍 Virsilipas AI Credits、可用模型、评测与成本对比，以及在 Zed 中接入 OpenAI-compatible API 的方法。"
pubDatetime: 2026-12-13T16:58:00Z
tags:
  - ai
  - seedbox
  - zed
---

Pulsed Media 的合资格服务附带 AI Credits，可用于 Virsilipas API。额度随已支付账单发放，具体数量取决于套餐；目前未使用的额度可以累积。本文数据核对于 2026 年 12 月 14 日（UTC+8）。

## API 与客户端兼容性

Virsilipas 提供 OpenAI Chat Completions、Anthropic Messages 和 Gemini 格式的接口。兼容 Claude Code、Codex CLI 或 Gemini CLI 并不意味着可以调用 Anthropic Claude、OpenAI GPT 或 Google Gemini 原版模型。

API Base URL 为 `https://virsilipas.mcx.fi/v1`，可从本地电脑直接访问，无需经过 Seedbox。API Key 可在客户后台的 Virsilipas AI key 页面获取。

## 模型与价格

单位：每百万 Token 消耗的 Credits，表中以百万 Credits 表示，保留三位小数。

| 模型 | Model ID / Alias | 输入 | 缓存输入 | 输出 |
| --- | --- | ---: | ---: | ---: |
| DeepSeek V4.1 Flash 1017 | `default` | 0.357 | 0.011 | 1.072 |
| GLM-5.3-Flash | `zai-org/GLM-5.3-Flash` | 0.268 | 0.054 | 0.893 |
| GLM-5.3 | `large` | 1.608 | 0.357 | 7.146 |
| DeepSeek V4 Pro 0813 | `alt-large` | 2.322 | 0.179 | 4.645 |
| Kimi K3.1 Pro | `xl` | 3.573 | 0.357 | 17.865 |
| GLM-5.3-Flash Uncensored | `nolimits-flash` | 0.357 | 0.125 | 1.429 |
| Qwen3.8-27B Uncensored | `nolimits-qwen` | 1.787 | 0.393 | 5.360 |
| MiMo-V2.6-Flash Abliterated | `nolimits-mimo` | 0.893 | 0.491 | 2.680 |
| L3.1-70B-Euryale-v2.2 | `nolimits-story` | 1.519 | 1.519 | 1.519 |

除 Euryale（128K）外，官方标称上下文约为 1M。部分模型还提供 `-instant` 和 `-think` 别名；`alt` 与 `default` 指向同一模型。Kimi 和三个 nolimits Flash/Qwen/MiMo 模型不支持 Anthropic Messages 格式。推理 Token 按输出计费。

## 性价比分析

采用 [Artificial Analysis Intelligence Index v5](https://artificialanalysis.ai/articles/artificial-analysis-intelligence-index-v5) 的公开评测分数，以最高推理档位为参考。假设新输入与输出 Token 比例为 3:1，不考虑缓存，使用官方 Credits 定价计算相对成本。性价比指数为评分除以成本，再以 DeepSeek Flash 为 100 归一化。

| 模型 | 评分 | 相对成本 | 性价比指数 |
| --- | ---: | ---: | ---: |
| GLM-5.3-Flash | 28 | 0.79 | 111 |
| DeepSeek V4.1 Flash 1017 | 32 | 1.00 | 100 |
| GLM-5.3 | 32 | 5.58 | 18 |
| DeepSeek V4 Pro 0813 | 23 | 5.42 | 13 |
| Kimi K3.1 Pro | 47 | 13.33 | 11 |

原版 GLM-5.3-Flash 在该假设下性价比最高。DeepSeek V4.1 Flash 的缓存输入更便宜，适合作为编程 Agent 的默认候选；Kimi K3.1 Pro 则适合需要更强推理能力且能接受较高成本的任务。

该指数不是实测每任务成本，也不代表评分与能力呈线性关系。实际结果受推理长度、缓存命中率、工具调用成功率和供应商实现影响。未对修改权重的 Uncensored/Abliterated 模型套用原版评分。

## 查询账户可用模型

在 Seedbox 的 Bash 中，如果已存在官方 Key 文件：

```bash
KEY=$(sed -n 's/^key=//p' ~/.virsilipasKey)
curl -fsS https://virsilipas.mcx.fi/v1/models \
  -H "Authorization: Bearer $KEY"
unset KEY
```

如果没有该文件，可以使用 Bash 的 `read -rs KEY` 安全输入后台获取的 Key，再执行查询。

## 在 Zed 中接入

Zed 原生 Agent 支持 OpenAI-compatible API。打开命令面板，执行 `agent: open settings`，在 LLM Providers 中选择 Add Provider，配置 API URL、模型 ID 和上下文窗口，并录入 API Key。

Linux 下也可以编辑 `~/.config/zed/settings.json`，将以下配置合并到已有设置：

```json
{
  "language_models": {
    "openai_compatible": {
      "Virsilipas": {
        "api_url": "https://virsilipas.mcx.fi/v1",
        "available_models": [
          {
            "name": "default",
            "display_name": "DeepSeek V4.1 Flash",
            "max_tokens": 1000000
          },
          {
            "name": "default-think",
            "display_name": "DeepSeek V4.1 Flash Thinking",
            "max_tokens": 1000000
          },
          {
            "name": "zai-org/GLM-5.3-Flash",
            "display_name": "GLM-5.3-Flash",
            "max_tokens": 1000000
          },
          {
            "name": "large",
            "display_name": "GLM-5.3",
            "max_tokens": 1000000
          },
          {
            "name": "xl",
            "display_name": "Kimi K3.1 Pro",
            "max_tokens": 1000000
          }
        ]
      }
    }
  }
}
```

Key 通过 Zed 设置界面存入系统 Keychain，不应写入 JSON 或提交到 Git。也可在启动 Zed 的环境中设置 `VIRSILIPAS_API_KEY`。

打开 Agent Panel，选择 Zed Agent，再从模型列表切换模型。原生 Agent 与通过 ACP 接入的 Codex 等 External Agent 可以共存，但后者有独立的认证与模型配置。

以上配置依据官方文档，尚未实测账户认证、图片输入或完整的 Agent Tool Calling。建议先测试简单对话与只读工具，再用于修改代码。模型名称、上下文及价格以实时接口为准。发送给网关的代码和提示词仍可能到达上游模型供应商，不应包含密钥或敏感数据。

## 参考资料

- [Pulsed Media AI Credits](https://wiki.pulsedmedia.com/wiki/Pulsed_Media_AI_Credits)
- [Virsilipas 实时用量](https://virsilipas.mcx.fi/)
- [Zed：OpenAI-compatible endpoints](https://zed.dev/docs/ai/use-api-access#openai-compatible-endpoints)
- Artificial Analysis：[DeepSeek Flash](https://artificialanalysis.ai/models/deepseek-v4-1-flash-1017)、[GLM Flash](https://artificialanalysis.ai/models/glm-5-3-flash)、[GLM-5.3](https://artificialanalysis.ai/models/glm-5-3)、[DeepSeek Pro](https://artificialanalysis.ai/models/deepseek-v4-pro)、[Kimi](https://artificialanalysis.ai/models/kimi-k3-1-pro)
