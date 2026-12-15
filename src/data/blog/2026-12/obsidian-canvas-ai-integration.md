---
title: "Obsidian Canvas 入门与 AI 集成"
description: "从 Canvas 的基础操作、JSON Canvas 开放格式，到 ChatGPT 和 Codex 的官方集成，建立可由 AI 协助维护的知识管理工作流。"
pubDatetime: 2026-12-15T10:46:00Z
tags:
  - obsidian
  - ai
  - codex
  - knowledge-management
---

Obsidian Canvas 是用于可视化笔记的核心插件。不同于线性文本，它允许在无限二维空间内排列资料、建立连接和组织分组，适合探索问题、整合知识和规划项目。

![Obsidian Canvas 食谱研究示例：通过分组组织笔记、图片和视频](https://obsidian.md/images/canvas/obsidian-canvas-cookies.png)

*图：使用 Canvas 对食谱资料进行分类和比较。来源：[Obsidian 官方 Canvas 页面](https://obsidian.md/canvas)。*

## 基础操作

在 Settings → Core plugins 中启用 Canvas，通过命令面板执行 Canvas: Create new canvas，或在文件浏览器中右键选择 New canvas。

| 操作 | 方法 |
| --- | --- |
| 添加文本 | 双击画布空白区域 |
| 添加笔记、图片、PDF | 从文件浏览器拖入 |
| 添加网页 | 右键选择 Add web page |
| 编辑卡片 | 双击文本或笔记卡片 |
| 移动、缩放卡片 | 拖动卡片或其边缘 |
| 连接卡片 | 拖动卡片边缘的连接点 |
| 添加连线说明 | 双击连线并编辑标签 |
| 创建分组 | 选择相关卡片，通过右键菜单创建 Group |
| 对齐与排列 | 多选卡片后使用 Align 菜单 |
| 移除卡片 | 右键选择 Remove |

Canvas 支持四类基础节点：

<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 340 244" width="100%" role="img" aria-label="四种节点：文本、文件、网页和分组" style="display:block;max-width:640px;height:auto;margin:1.5rem auto;font-family:inherit">
  <g>
    <rect x="20" y="8" width="120" height="78" rx="5" fill="currentColor" fill-opacity=".04" stroke="currentColor" stroke-opacity=".45"/>
    <rect x="32" y="22" width="63" height="6" rx="2" fill="currentColor" opacity=".8"/>
    <path d="M32 38 H126 M32 48 H126 M32 58 H126 M32 68 H87" stroke="currentColor" stroke-opacity=".28" stroke-width="3"/>
    <text x="80" y="106" text-anchor="middle" font-size="12" fill="currentColor">Text · 文本卡片</text>
  </g>
  <g transform="translate(180 0)">
    <rect x="20" y="17" width="120" height="69" rx="5" fill="#8b5cf6" fill-opacity=".08" stroke="#8b5cf6"/>
    <text x="25" y="11" font-size="9" fill="currentColor">Research.md</text>
    <rect x="32" y="29" width="60" height="6" rx="2" fill="currentColor" opacity=".8"/>
    <path d="M32 44 H127 M32 54 H127 M32 64 H127 M32 74 H127" stroke="currentColor" stroke-opacity=".28" stroke-width="3"/>
    <text x="80" y="106" text-anchor="middle" font-size="12" fill="currentColor">File · 文件卡片</text>
  </g>
  <g transform="translate(0 124)">
    <rect x="20" y="8" width="120" height="78" rx="5" fill="currentColor" fill-opacity=".04" stroke="currentColor" stroke-opacity=".45"/>
    <path d="M20 25 H140" stroke="currentColor" stroke-opacity=".4"/>
    <g fill="currentColor" opacity=".55"><circle cx="29" cy="16" r="2"/><circle cx="36" cy="16" r="2"/><circle cx="43" cy="16" r="2"/></g>
    <rect x="52" y="13" width="78" height="6" rx="2" fill="currentColor" opacity=".2"/>
    <rect x="30" y="33" width="100" height="24" rx="2" fill="#60a5fa" opacity=".25"/>
    <rect x="30" y="64" width="65" height="4" rx="1" fill="currentColor" opacity=".5"/>
    <rect x="30" y="74" width="95" height="3" rx="1" fill="currentColor" opacity=".25"/>
    <text x="80" y="106" text-anchor="middle" font-size="12" fill="currentColor">Link · 网页卡片</text>
  </g>
  <g transform="translate(180 124)">
    <rect x="10" y="17" width="140" height="69" rx="5" fill="#22c55e" fill-opacity=".06" stroke="#22c55e" stroke-opacity=".8"/>
    <text x="14" y="11" font-size="10" fill="currentColor">Project A</text>
    <g fill="currentColor" fill-opacity=".06" stroke="currentColor" stroke-opacity=".4"><rect x="22" y="28" width="52" height="46" rx="3"/><rect x="85" y="28" width="52" height="46" rx="3"/></g>
    <path d="M29 40 H67 M92 40 H130 M29 50 H59 M92 50 H122" stroke="currentColor" stroke-opacity=".35" stroke-width="3"/>
    <text x="80" y="106" text-anchor="middle" font-size="12" fill="currentColor">Group · 分组</text>
  </g>
</svg>

- **Text**：直接记录 Markdown 文本，无须创建独立笔记。
- **File**：引用 Vault 中的笔记、图片、PDF 或 Bases 等文件。
- **Link**：引用网页；能否嵌入取决于网站本身。
- **Group**：在空间上组织相关节点，可设置名称及颜色。

文本卡片保存在画布内部，不会作为独立笔记出现在反向链接中。需要长期复用时，可以通过 Convert to file 将其转换为独立笔记。

## Canvas 与 Markdown 的分工

Markdown 适合长期保存知识，Canvas 适合组织知识及探索关系。二者不是替代关系：同一篇 Markdown 笔记可以被多个画布引用，无须复制正文。

<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 340 238" width="100%" role="img" aria-label="多个 Canvas 共享 Markdown 笔记" style="display:block;max-width:640px;height:auto;margin:1.5rem auto;font-family:inherit">
  <rect x="10" y="8" width="320" height="102" rx="8" fill="#8b5cf6" fill-opacity=".08" stroke="#8b5cf6" stroke-opacity=".8"/>
  <text x="24" y="28" font-size="12" fill="currentColor" font-weight="600">Canvas · 组织与思考层</text>
  <g fill="#8b5cf6" fill-opacity=".13" stroke="#8b5cf6">
    <rect x="26" y="46" width="78" height="42" rx="4"/>
    <rect x="131" y="46" width="78" height="42" rx="4"/>
    <rect x="236" y="46" width="78" height="42" rx="4"/>
  </g>
  <g font-size="11" fill="currentColor" text-anchor="middle">
    <text x="65" y="71">项目画布</text><text x="170" y="71">研究画布</text><text x="275" y="71">设计画布</text>
  </g>
  <g stroke="currentColor" stroke-opacity=".48" stroke-width="1.2" fill="none">
    <path d="M65 88 V123 H57.5 V185 M65 123 H132.5 V185 M170 88 V136 H132.5 V185 M170 136 H207.5 V185 M275 88 V123 H207.5 V185 M275 123 H282.5 V185"/>
  </g>
  <rect x="10" y="151" width="320" height="77" rx="8" fill="currentColor" fill-opacity=".04" stroke="currentColor" stroke-opacity=".35"/>
  <rect x="19" y="157" width="164" height="20" rx="3" fill="none"/>
  <text x="24" y="172" font-size="12" fill="currentColor" font-weight="600">Markdown · 知识存储层</text>
  <g fill="currentColor" fill-opacity=".07" stroke="currentColor" stroke-opacity=".35">
    <rect x="23" y="185" width="69" height="29" rx="3"/><rect x="98" y="185" width="69" height="29" rx="3"/><rect x="173" y="185" width="69" height="29" rx="3"/><rect x="248" y="185" width="69" height="29" rx="3"/>
  </g>
  <g font-size="9.5" fill="currentColor" text-anchor="middle">
    <text x="57.5" y="203">Note A.md</text><text x="132.5" y="203">Note B.md</text><text x="207.5" y="203">Note C.md</text><text x="282.5" y="203">Note D.md</text>
  </g>
</svg>

典型应用包括：

- 思维导图：围绕问题自由展开，不局限于树状结构。
- 知识整合：将观点、证据与资料并置，发现相互关系。
- 项目规划：表达目标、任务、资源和依赖。
- 设计情绪板：组织图片、材料、草图和设计说明。
- 写作构思：先收集素材，再重组文章结构并整理为正文。

初期不必安装社区插件或制定复杂的分类规则，先熟悉布局、引用、连接和分组即可。

## JSON Canvas 开放格式

Canvas 使用开放的 JSON Canvas 规范，以 `.canvas` 为文件扩展名。节点保存类型、内容、位置和尺寸，边保存节点之间的连接关系。

以下是一个包含两个文本节点及一条有向连接的完整示例：

```json
{
  "nodes": [
    {
      "id": "a",
      "type": "text",
      "text": "提出问题",
      "x": 0,
      "y": 0,
      "width": 200,
      "height": 100
    },
    {
      "id": "b",
      "type": "text",
      "text": "寻找解决方案",
      "x": 300,
      "y": 0,
      "width": 200,
      "height": 100
    }
  ],
  "edges": [
    {
      "id": "e1",
      "fromNode": "a",
      "fromSide": "right",
      "toNode": "b",
      "toSide": "left",
      "toEnd": "arrow"
    }
  ]
}
```

将其保存为 Vault 中的 `.canvas` 文件即可在 Obsidian 打开。由于底层是 JSON，可以使用 Python、TypeScript 或 AI Agent 直接生成和修改画布，而不必模拟 GUI 操作。

## ChatGPT 与 Codex 官方集成

Obsidian 官方维护的开源项目 [obsidian-skills](https://github.com/obsidianmd/obsidian-skills) 为 AI Agent 提供文件格式及工具使用指南。官方插件支持 ChatGPT、Codex 和 Dots。

截至 2026 年 12 月 15 日，官方文档列出了以下七项 Skills：

| Skill | 用途 |
| --- | --- |
| `obsidian-markdown` | 编辑笔记、内部链接、属性及 Callouts |
| `obsidian-bases` | 编辑数据库视图、筛选器与公式 |
| `json-canvas` | 生成及修改画布 |
| `obsidian-cli` | 通过 CLI 与桌面应用交互 |
| `obsidian-headless` | 在无桌面客户端的环境中同步及发布 Vault |
| `defuddle` | 提取网页正文 |
| `knap` | 从 JSON 或 CSV 数据渲染 Markdown 模板 |

### 安装

ChatGPT 用户可以从 [官方插件目录](https://chatgpt.com/plugins/plugins_6aee4fde227881919d61b034b1c31096) 安装 Obsidian。

Codex 也可以添加官方 Marketplace：

```bash
codex plugin marketplace add obsidianmd/obsidian-skills
```

随后从 Codex 插件目录安装 Obsidian。

### 文件访问与运行环境

安装 Skills 不等于授予 Vault 访问权限。

Markdown、Bases 和 Canvas 的操作只需要相应文件的读写权限。网页端 ChatGPT 不会因此自动获得本地文件系统访问权限；本地 Codex 则可以在授权范围内直接读写 Vault。

Obsidian CLI 需要正在运行的桌面应用及已启用的 CLI。Headless、Defuddle 和 Knap 是独立工具，不随 Skills 一同安装，使用前需满足各自的环境要求。

云端 Agent 读取的笔记可能进入 AI 模型的处理上下文，因此应明确访问范围，避免将敏感资料交给不必要的服务。

## 推荐工作流

以 Markdown 作为知识存储层、Canvas 作为可视化组织层、Bases 作为结构化查询层，利用 ChatGPT 协助研究与整理内容，利用拥有本地文件权限的 Codex 完成批量操作。

<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 340 248" width="100%" role="img" aria-label="ChatGPT 协助研究，Codex 经授权读写 Vault，Vault 包含 Markdown、Canvas 和 Bases" style="display:block;max-width:640px;height:auto;margin:1.5rem auto;font-family:inherit">
  <g fill="none" stroke="currentColor" stroke-opacity=".45" stroke-width="1.4">
    <path d="M152 33 H188 M181 29 L188 33 L181 37"/>
    <path d="M258 58 V80 H170 V100 M166 93 L170 100 L174 93"/>
    <path d="M170 142 V168 H60 V190 M170 168 V190 M170 168 H280 V190"/>
  </g>
  <g fill="currentColor" fill-opacity=".05" stroke="currentColor" stroke-opacity=".35">
    <rect x="12" y="8" width="140" height="50" rx="6"/><rect x="188" y="8" width="140" height="50" rx="6"/>
    <rect x="10" y="190" width="100" height="48" rx="5"/><rect x="120" y="190" width="100" height="48" rx="5"/><rect x="230" y="190" width="100" height="48" rx="5"/>
  </g>
  <rect x="85" y="100" width="170" height="42" rx="6" fill="#8b5cf6" fill-opacity=".13" stroke="#8b5cf6"/>
  <g text-anchor="middle" fill="currentColor" font-size="13" font-weight="600">
    <text x="82" y="28">ChatGPT</text><text x="258" y="28">Codex</text><text x="170" y="125">Obsidian Vault</text>
    <text x="60" y="209" font-size="12">Markdown</text><text x="170" y="209" font-size="12">Canvas</text><text x="280" y="209" font-size="12">Bases</text>
  </g>
  <g text-anchor="middle" fill="currentColor" font-size="10">
    <text x="82" y="44">研究与内容生成</text><text x="258" y="44">执行与文件管理</text>
    <text x="170" y="25" font-size="8">内容</text><text x="215" y="75">授权读写</text>
    <text x="60" y="225">知识存储</text><text x="170" y="225">可视化思考</text><text x="280" y="225">结构化查询</text>
  </g>
</svg>

可尝试以下任务：

- 根据已有笔记生成知识关系画布，并引用原始文件。
- 将研究报告拆分为相互关联的笔记。
- 根据笔记属性创建 Bases 视图。
- 检查无效链接、重复内容和孤立文件。
- 重新排列 Canvas 节点，同时保留节点内容及连接关系。

批量修改前应使用 Git 或其他备份机制保存原始文件；对于画布重排等任务，可以要求 Agent 先生成副本，以便比较和恢复。

这种工作流的优势是知识以开放格式保存在本地，AI 可以辅助维护，但不必成为访问和使用知识的唯一入口。

## 参考资料

- [Obsidian Canvas](https://help.obsidian.md/plugins/canvas)
- [JSON Canvas 1.0 Specification](https://jsoncanvas.org/spec/1.0/)
- [Obsidian Connectors](https://obsidian.md/help/connectors)
- [Obsidian Skills](https://github.com/obsidianmd/obsidian-skills)
