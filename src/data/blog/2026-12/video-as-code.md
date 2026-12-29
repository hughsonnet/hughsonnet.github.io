---
title: "Video as Code：用 Codex 和 Antigravity 制作视频的原理与实践"
description: "理解代码驱动视频的渲染原理、技术框架、真实性边界与混合制作工作流，并以 Huanware 钛砧板宣传视频为例。"
pubDatetime: 2026-12-29T09:21:00Z
tags: ['AI', 'Video', 'TypeScript']
---

使用 Codex、Google Antigravity 或 Claude Code 制作视频，并不意味着这些 Coding Agent 本身是视频生成模型。其核心是 **Video as Code（视频即代码）**：让 AI 编写能够生成视频的程序，而不是直接预测视频中的像素。

## 1. 基本原理

自然语言描述 → Coding Agent 编写代码与组织素材 → 渲染引擎计算画面 → 逐帧渲染与音视频编码 → MP4。

渲染引擎可以使用 HTML、CSS、JavaScript、SVG 或 3D 技术，素材则可以来自实拍、已有图像、生成式 AI 或三维模型。30 FPS 的 10 秒视频包含 300 帧画面。文字位置、物体轨迹、缓动曲线、镜头切换和音画同步均可以通过代码控制。

例如，物体每帧向右移动两个单位：

```javascript
const x = frame * 2;
```

更复杂的动画可以通过归一化时间和缓动函数控制：

```javascript
const t = Math.min(1, Math.max(0, frame / 119));
const easeOut = 1 - (1 - t) ** 3;
const x = 30 + 260 * easeOut;
```

在 30 FPS 下，120 帧对应 4 秒。Linear、Ease Out、Ease In Out 等曲线改变的是运动过程而非起止位置。这与 After Effects 的关键帧动画有相通之处，只是参数由程序描述。

## 2. 技术方案

| 工具 | 底层技术 | 适用场景 |
| --- | --- | --- |
| [Remotion](https://www.remotion.dev/) | React、TypeScript | 通用视频、数据可视化、产品宣传 |
| [HyperFrames](https://github.com/hyperframes/hyperframes) | HTML、CSS、JS、GSAP 等 | 网页动效、视频合成、产品演示 |
| [Motion Canvas](https://motioncanvas.io/) | TypeScript、Canvas | 技术讲解、矢量动画 |
| [Manim](https://www.manim.community/) | Python | 数学、科学、教育动画 |
| [Three.js](https://threejs.org/) | JavaScript、WebGL | 3D 场景与动画 |
| [Blender](https://www.blender.org/) | Python、3D 渲染 | 高质量三维动画 |
| [FFmpeg](https://ffmpeg.org/) | 命令行 | 剪辑、编码、音视频合成 |

Remotion 和 HyperFrames 均适合 Coding Agent 工作流。对于熟悉 Web 技术且不希望引入 React 的项目，可优先评估 HyperFrames；如果已有 React 组件和 Remotion 生态资产，Remotion 更自然。Svelte 等前端框架生成的页面或组件也可视具体集成方式复用，而非直接假定所有组件原生兼容。

## 3. 为什么这种方式受到关注

程序化视频本身不是新技术，变化在于 Coding Agent 降低了编程、调试、预览与迭代的门槛。

| 特性 | 代码生成视频 | Veo 等生成式视频模型 |
| --- | --- | --- |
| 生成机制 | 程序化渲染 | 神经网络生成 |
| 可控性 | 参数及帧级控制 | 依赖模型能力 |
| 局部修改 | 修改代码或参数 | 可能需要重新生成 |
| 可重复性 | 固定环境与素材后可实现确定性渲染 | 受模型及随机性影响 |
| 批量制作 | 适合模板化生产 | 通常有额外生成成本 |
| 写实人物及自然场景 | 依赖实拍、模型或外部素材 | 擅长生成此类画面，但可能出现错误 |
| 成本 | 可本地渲染，仍有计算和素材成本 | 通常消耗模型额度或 API 费用 |
| 源文件 | 可编辑、可版本管理 | 主要产物通常为媒体文件 |

真正有价值的不是一次性生成视频，而是构建可反复生产视频的程序。

## 4. 产品和人物会不会显得假？

如果完全依靠代码绘制真实人物或复杂实物，通常很难达到实拍的效果。但代码并不一定负责创造视频主体，它也可以仅负责组织素材、镜头、动画及视觉效果。

| 类型 | 适用程度 | 推荐方法 |
| --- | --- | --- |
| Motion Graphics | 非常适合 | 文字动画、品牌动效、信息图表 |
| 实物产品宣传 | 适合结合真实素材 | 产品照片、实拍视频、运镜与标注 |
| 三维产品展示 | 取决于模型、材质及光照 | Blender / Three.js、旋转及爆炸图 |
| 人物与生活场景 | 不适合仅用简单代码模拟 | 实拍或生成式视频，注意真实性和动作一致性 |

更合理的是混合制作：真实拍摄保证产品真实性，生成式 AI 补充创意或非关键场景，3D 渲染表达空间与结构，而 Coding Agent 和视频框架负责分镜、剪辑、运镜、排版、特效与音画同步。商品宣传中的型号、材质、尺寸、使用效果应以真实资料为准。

## 5. 以 Huanware 的钛砧板宣传视频为例

以下为一条 20 秒的概念分镜。配图是依据讨论中的参考画面重新绘制的原创 SVG 示意图，不是实物照片、实际工厂产品图或已确认的产品规格。正式制作时应替换为经授权且符合实际产品的素材。

### 00–04s：产品亮相

![深色摄影棚中的金属砧板、刀具和食材构图](/assets/video-as-code/01-reveal.svg)

真实产品抠图，代码控制灯光效果、镜头推进及品牌文字。优先使用深色背景与侧光突出金属质感。

### 04–08s：材质展示

![拉丝金属表面的微距示意](/assets/video-as-code/02-material.svg)

使用真实微距照片，添加动态标注和材质说明。展示实际表面纹理及细节，不通过生成式模型虚构材质属性。

### 08–12s：规格展示

![砧板平面与侧面尺寸标注示意](/assets/video-as-code/03-dimensions.svg)

用 SVG 和代码生成精确的尺寸标注、技术图示。图中的 L、W、T 分别表示长度、宽度、厚度，实际数值须来自对应型号的已核实资料。

### 12–17s：使用场景

![厨房中使用金属砧板处理蔬菜的分镜示意](/assets/video-as-code/04-in-use.svg)

插入真实拍摄的厨房使用视频，而不是通过代码模拟人物。通过剪辑、构图及节奏展示产品的实际使用状态。

### 17–20s：品牌收尾

![浅色背景下的产品定格与品牌排版示意](/assets/video-as-code/05-brand.svg)

产品定格、品牌 Logo、联系方式及动态排版。保持视觉简洁，正式制作时使用授权品牌资产与经确认的联系信息。

## 6. 从一次性视频到参数化生产

对 Huanware 这类具有多个型号和目标市场的产品体系，可以建立通用视频模板，将产品图片、名称、规格、材质、卖点、语言和输出比例作为输入。

同一模板可渲染不同产品的宣传片、不同语言的版本、横屏或竖屏视频，也可将品牌字体、色彩、转场、音乐节奏和画面布局集中管理。相较于每次生成一段新视频，这种方式更容易复用、检查与修正。

已有 Three.js 实时场景也可以接入同类工作流：将基于实时计时器的动画改为由帧编号驱动，固定随机种子、天气状态及镜头路径，再输出逐帧图像。Web Audio API 程序化音乐同理，但需要离线渲染或提供可同步的音频文件。

## 7. 是否必须使用视频框架？

最基础的实现可以仅使用 HTML + CSS + JavaScript 生成画面，通过 Playwright 控制时间并逐帧截图，再交给 FFmpeg 合成视频和音频。Codex 负责实现、执行和检查整个流程。

Remotion 与 HyperFrames 的意义在于封装时间轴、逐帧渲染、音视频同步、预览及编码等通用能力，减少重复造轮子的成本。

**Coding Agent 可以被理解为通过编程工作的导演、剪辑师和动效设计师，而不是摄影师。** 它的核心价值是将各类素材可控、自动化地组织成视频，而非凭空创造真实画面。

## 参考资料

- [Remotion Agent Skills](https://www.remotion.dev/docs/agents/skills)
- [HyperFrames 官方仓库及文档](https://github.com/hyperframes/hyperframes)
- [HyperFrames GSAP 动画指南](https://github.com/heygen-com/hyperframes/blob/main/docs/guides/gsap-animation.mdx)
- [Playwright](https://playwright.dev/)
- [FFmpeg](https://ffmpeg.org/)
