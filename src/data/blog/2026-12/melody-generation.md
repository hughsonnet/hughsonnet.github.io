---
title: '旋律生成技术选型：规则算法与 Symbolic Music Generation'
description: '比较规则型旋律生成、Text-to-MIDI、符号音乐模型与混合音频生成架构，探索面向 Audiation 训练的技术方案。'
pubDatetime: 2026-12-14T04:04:00Z
tags: ['AI', 'Music', 'MIDI']
---

音乐生成并不一定需要直接生成音频。对于作曲、音乐理论研究和听觉训练，可编辑的音符、节奏与和声结构往往比最终的声音更重要。

## Generation Approaches

| 技术路线 | 输出 | 代表项目 |
| --- | --- | --- |
| Audio-first | 音频 | Suno、Udio、Lyria |
| Symbolic-first | MIDI、MusicXML、ABC 等符号音乐 | Text2midi、Fermata、MuPT |
| Hybrid | 可编辑的音乐结构与音频 | YuE2 |

Audio-first 侧重音色、演唱、编曲和制作效果，但难以直接编辑单个音符或小节。Symbolic-first 则将音乐结构与声音渲染分离，便于检查、转调、修改及重新编排。MIDI 主要记录音高、时间、力度等演奏事件，实际音色由合成器或音源决定。

混合路线先生成可编辑的旋律与和声计划，再将其渲染为音频。

## Melody Generation and Ear Training

以下仓库的最近代码推送日期来自 2026 年 12 月 8 日的调研记录，并非实时维护状态或质量排名。

| 项目 | 主要功能 | Last Push |
| --- | --- | --- |
| [Melodist](https://github.com/mwin96/Melodist) | 随机旋律、音阶、五线谱、播放及 MIDI 导出 | 2026-04-01 |
| [Random Music Generators](https://github.com/scraggo/Random-Music-Generators) | 随机旋律、节奏与和弦进行 | 2022-12-06 |
| [SEEDSONG](https://github.com/Matt-The-Generico/seedsong) | 多声部程序化音乐生成，可独立重新生成声部 | 2026-09-22 |
| [midi-sketch](https://github.com/libraz/midi-sketch) | 动机、跳进解决、歌唱性与旋律复杂度控制 | 2026-12-04 |
| [SightReader AI](https://github.com/ezrasong/sightreader) | 音域、音程、音阶约束与分级训练 | 2026-05-10 |
| [Tenor](https://github.com/pranavrc/tenor) | 基于 Clojure / Overtone 的程序化音乐生成与加权音程 | 2019-09-26 |
| [Piano Sight-Reading Trainer](https://github.com/foreline/sight-reading) | 随机五线谱旋律、麦克风识别与演奏反馈 | 2026-08-19 |
| [NotesTrainer](https://github.com/ydirson/NotesTrainer) | 音名和谱号识别训练 | 2013-02-21 |
| [singing-experience](https://github.com/kunukn/singing-experience) | 歌唱音高检测、音程与旋律模仿 | 2026-12-07 |

## Music Visualization

| 项目 | 主要功能 | Last Push |
| --- | --- | --- |
| [MIDIScope](https://github.com/lzzmm/MIDIScope) | Piano Roll、音符与和弦可视化、MIDI 分析 | 2026-05-06 |
| [Orfeo](https://github.com/Squarebow/Orfeo) | Falling Notes、MIDI 播放、实时和弦识别与音阶探索 | 2026-12-08 |
| [ChordVisualizer](https://github.com/manh9011/ChordVisualizer) | 五度圈、键盘、五线谱、和弦组成音与吉他指型 | 2026-08-10 |

## Symbolic Music Models

### Text2midi

Text2midi（AAAI 2025）采用预训练语言模型与自回归 Transformer，根据自然语言描述生成 MIDI。训练数据包含约 16.8 万份带文字描述的 MIDI 数据。

例如，可以要求模型生成一首 C 大调、90 BPM、使用尼龙弦吉他与七和弦的 Bossa Nova 乐曲。该模型侧重完整音乐生成，而非精确控制单旋律训练题。

### MIDI-LLM

MIDI-LLM（ISMIR 2026）基于 Llama 3.2 1B，将 MIDI 事件纳入语言模型的词汇体系，通过两阶段训练学习音乐符号及文字与 MIDI 之间的关系。

除了音乐生成，其研究还涉及 Lead Sheet（旋律与和弦）生成和缺失小节补全（Infilling）。论文报告了涉及 58 名 Hookpad Aria 用户及 4,002 个生成结果的评估，零起点 Lead Sheet 生成的用户接受率优于对照模型。

### Fermata

Fermata-0.2B-v1 是约 2 亿参数的开放权重模型，采用 Apache 2.0 许可证，支持多轨 MIDI / MusicXML、调性、速度、拍号、乐器及风格控制，也支持 Continue 和 Infill。

模型体积较小，适合本地推理实验。其模型卡报告的调内音符比例约为 81%，人工乐谱参考约为 96%；这些指标不能单独衡量音乐质量。

### MuPT

MuPT（ICLR 2025）以 ABC Notation 为音乐表示，并提出 SMT-ABC 处理多声部之间的小节同步问题。

ABC 是一种便于阅读和调试的文本乐谱格式：

```text
X:1
M:4/4
L:1/8
K:C
C D E G A G E D | C4 z4 |
```

它可以表示音高、节奏、拍号、调性与声部，并转换为 MIDI 或乐谱。

### YuE2

YuE2 采用音乐结构生成与音频合成相结合的路线，支持 ABC 乐谱输入及旋律、和弦计划，并提供 ComfyUI 节点。

其生成流程包括 Score Generation、Semantic Generation 和 Audio Synthesis。相比直接生成音频，可编辑的乐谱计划提供了更多结构控制能力，但它仍然是完整歌曲生成系统，而非精确的单旋律生成器。

## Model Selection

| 项目 | 音乐表示 | 主要研究价值 |
| --- | --- | --- |
| Text2midi | MIDI | 自然语言生成音乐 |
| MIDI-LLM | MIDI / Lead Sheet | 旋律、和弦与小节补全 |
| Fermata | MIDI / MusicXML | 轻量本地生成与续写 |
| MuPT | ABC | 文本化音乐表示与多声部生成 |
| YuE2 | 乐谱计划 + 音频 | 可编辑结构与歌曲渲染 |

支持 MIDI 输入不等于支持 MIDI 输出；例如 MRT2 主要面向受 MIDI 控制的音频生成，不应与符号音乐生成模型直接等同。

## Constrained Symbolic Generation

面向内心听觉（Audiation）训练，生成器不仅需要产生具有音乐性的旋律，还需要严格遵守教学约束。例如：

- 调性为 C 大调，音域限定为 C4 至 C5。
- 保留指定乐句的原始节奏。
- 最大音程为四度，以级进为主。
- 大跳后反向解决，乐句最终回到主音。

自然语言驱动的生成模型未必能稳定满足这些条件。规则引擎则可以将其定义为可验证的约束，在合法候选中选择音高序列；但满足规则并不必然意味着旋律具有良好的音乐性。

## Audiation Trainer Architecture

一种可行的设计是将训练核心与 AI 辅助创作分离：

```text
Rhythm Library
    |
Constrained Pitch Generator
    |
Symbolic Music (Note Events / MIDI / ABC / MusicXML)
    |
    +-- Tonal Map / Ear Training
    |
    +-- Optional Audio Rendering
```

节奏库保存真实乐句的节奏结构，音高生成器根据调性、音域、音程、运动方向和乐句结构生成旋律。Tonal Map 借鉴 Improvisation for Real（IFR）的理念，用于呈现音级、音程和旋律运动。

核心研究对象可优先选择 midi-sketch 的旋律算法、SightReader AI 的难度约束以及 singing-experience 的音高检测与反馈。Melodist 和 SEEDSONG 则分别提供视觉呈现与多声部生成的参考。

Fermata、MIDI-LLM 和 YuE2 可以作为创作素材或音频渲染的辅助工具，而不承担核心训练题的约束保证。生成结果可导出至 MuseScore、REAPER 等软件，使用不同音源播放。

## Conclusion

对于指定音阶、音域和节奏的单旋律生成任务，规则算法是值得优先验证的方案。它不需要训练模型，约束明确，便于测试和调试。符号音乐模型则适合探索更丰富的旋律、和声及创作素材。

以上属于基于项目资料的技术选型，而非统一测试条件下的生成质量排名。实际采用前仍需验证音乐性、约束满足率、运行成本及许可证。

## References

- [Text2midi](https://github.com/AMAAI-Lab/Text2midi)
- [MIDI-LLM — ISMIR 2026](https://ismir2026program.ismir.net/poster_182.html)
- [Fermata-0.2B-v1](https://huggingface.co/haster/Fermata-0.2B-v1)
- [MuPT — ICLR 2025](https://proceedings.iclr.cc/paper_files/paper/2025/hash/73f6f8897896f7bda86ea7d1ebc1dc4f-Abstract-Conference.html)
- [YuE / YuE2](https://github.com/multimodal-art-projection/YuE)
