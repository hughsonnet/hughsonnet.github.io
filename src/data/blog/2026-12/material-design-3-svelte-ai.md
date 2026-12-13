---
title: "使用 AI 开发 Material Design 3 界面：Beer CSS、M3 Svelte 与 M3E Canvas"
description: "介绍三款 Material Design 开源工具，比较 CSS 框架与 Svelte 原生组件，并探索从可视化原型到 Codex 代码实现的工作流。"
pubDatetime: 2026-12-13T12:34:27Z
tags:
  - material-design
  - svelte
  - css
  - ai
---

对于使用 AI Coding Agent 开发 Web 应用的开发者，与其让 AI 每次从零实现 Material Design，不如直接使用已有的设计系统实现。这样可以减少重复工作，并让界面在颜色、形状、排版和交互方面保持一致。

Beer CSS、M3 Svelte 和 M3E Canvas 分别解决样式实现、原生组件封装和可视化设计三个层面的问题。

## Beer CSS

[Beer CSS](https://www.beercss.com/) 是一个基于 Material Design 3 的框架无关 UI 样式框架，项目已引入 Material 3 Expressive 特性。

它以语义化 HTML 为基础，通过 CSS 和配套 JavaScript 提供界面样式与部分交互功能，不要求使用 React、Vue 或 Svelte，也不依赖 Tailwind CSS。

其主要特点：

- 原生 HTML 元素即可获得 Material Design 样式。
- 提供按钮、卡片、导航、表单等常用界面元素。
- 支持动态配色和明暗主题。
- 提供面向 AI 的 [llms.md](https://github.com/beercss/beercss/blob/main/llms.md) 文档。

安装：

```bash
npm install beercss material-dynamic-colors
```

以下示例假设项目已加载 Beer CSS 样式，使用 Svelte 5 管理开关状态：

```svelte
<script lang="ts">
  let enabled = $state(true);
</script>

<label class="switch">
  <input type="checkbox" bind:checked={enabled} />
  <span></span>
</label>

<p>{enabled ? "Enabled" : "Disabled"}</p>
<button onclick={() => enabled = !enabled}>Toggle</button>
```

虽然 Beer CSS 不是 Svelte 原生组件库，但不会妨碍使用 Svelte 的响应式状态、事件和数据绑定。对于复杂组件，应避免配套 JavaScript 与 Svelte 同时控制同一状态，并验证焦点管理、键盘操作及无障碍访问。

如有复用需求，可以逐步将 HTML 结构和交互封装成自己的 `.svelte` 组件，而不必预先建立完整组件库。

- [官网与组件演示](https://www.beercss.com/)
- [GitHub](https://github.com/beercss/beercss)

## M3 Svelte

[M3 Svelte](https://kendell.dev/m3-svelte/) 是直接使用 Svelte 实现 Material Design 3 的组件库。

与 Beer CSS 不同，它将组件结构、样式和交互封装在 Svelte 组件中，使应用能够通过组件属性、事件及绑定等接口使用这些功能。对于菜单、对话框和其他复杂交互，这种方式可以减少应用层重复实现的工作。

M3 Svelte 对 Coding Agent 尤其友好：npm 包包含与安装版本对应的 Markdown 文档。

```text
node_modules/m3-svelte/llms/
  README.md
  getting-started.md
  components/
```

安装前可先阅读仓库中的 [入门文档](https://github.com/KTibow/m3-svelte/blob/main/llms/getting-started.md)，安装后则可以让 Codex 直接查询本地组件文档，降低使用过时 API 的风险。

项目规模较小，采用前应检查所需组件、维护状况以及 Material 3 Expressive 的实际覆盖范围，不宜将 Material 3 支持等同于完整的 Expressive 实现。

- [官网与组件演示](https://kendell.dev/m3-svelte/)
- [GitHub](https://github.com/KTibow/m3-svelte)

## M3E Canvas

[M3E Canvas](https://lnkiai.github.io/m3e-canvas/) 是面向 Material 3 Expressive 和 AI Coding 的开源浏览器原型设计工具。

它允许用户拖拽组件创建手机或桌面界面，设置主题、调整组件属性、连接多个页面，并预览页面之间的交互流程。完成设计后，可以将原型转化为结构化的自然语言描述，交给 Codex 等 Coding Agent 实现。

项目也提供 MCP 集成，使 Agent 可以参与原型创建。

与传统组件库不同，M3E Canvas 解决的是设计意图如何传递给 AI 的问题。它不是生产环境组件库，也不是能够将拖拽修改直接同步到现有 Svelte 源码的双向可视化编辑器。生成的提示词仍需要 Coding Agent 根据目标框架和组件库实现。

- [在线体验](https://lnkiai.github.io/m3e-canvas/)
- [GitHub](https://github.com/lnkiai/m3e-canvas)

## 三者对比

| 特性 | Beer CSS | M3 Svelte | M3E Canvas |
| --- | --- | --- | --- |
| 定位 | UI 样式框架 | 原生组件库 | 可视化原型工具 |
| 框架依赖 | 无 | Svelte | 原型输出不限定框架 |
| 设计规范 | M3 / Expressive | M3，Expressive 覆盖需核实 | M3 Expressive |
| Svelte 响应式 | 原生 HTML 数据绑定 | 组件级接口 | 不适用 |
| AI 支持 | llms.md | 随包 Markdown 文档 | 提示词导出与 MCP |
| 主要优势 | 简洁、框架无关 | 封装交互、减少重复代码 | 直观表达设计意图 |

## 推荐工作流

1. 使用 M3E Canvas 绘制页面并定义交互流程。
2. 将原型描述交给 Codex，明确目标框架为 SvelteKit。
3. 选择 Beer CSS 或 M3 Svelte 作为界面实现基础。
4. 使用 Svelte 官方开发工具进行静态检查，并在浏览器中验证视觉与交互效果。

如果希望保持 HTML 简洁、降低框架绑定，可以优先尝试 Beer CSS。如果应用包含大量复杂交互，并希望直接使用封装好的 Svelte 组件，则可以优先评估 M3 Svelte。

对于使用 Beer CSS 的项目，可在 `AGENTS.md` 中提供简短约束：

```markdown
## UI

- Follow Material Design 3 Expressive.
- Use Beer CSS for UI styling.
- Consult https://github.com/beercss/beercss/blob/main/llms.md.
- Use Svelte for application state and interactions.
- Encapsulate reusable complex UI in Svelte components.
```

三款工具均为社区项目，而非 Google 官方组件实现。以上比较基于项目文档与技术结构，并非统一条件下的 Codex 实测结果。正式采用前仍应通过小型原型验证组件覆盖、维护状况、响应式布局和无障碍质量。

## 参考资料

- [Material Design 3](https://m3.material.io/)
- [Beer CSS](https://github.com/beercss/beercss)
- [M3 Svelte](https://github.com/KTibow/m3-svelte)
- [M3E Canvas](https://github.com/lnkiai/m3e-canvas)
