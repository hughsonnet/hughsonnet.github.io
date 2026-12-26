---
title: "音乐编程的四种范式：Sonic Pi、Alda、Strudel 与 SuperCollider"
description: "通过同一段 Cmaj7 琶音比较音乐记谱、实时演奏、函数式音乐模式和音频合成架构，探讨算法作曲与 AI 辅助音乐创作。"
pubDatetime: 2026-12-26T09:38:00Z
tags:
  - music
  - programming
  - algorithmic-composition
---

音乐编程并非单纯地用代码替代五线谱。不同的工具将音乐抽象为不同的对象：乐谱、演奏过程、时间模式、事件流，乃至声音信号本身。这些抽象决定了创作者如何表达音乐，以及哪些变化能够自然地由程序生成。

## 技术定位

| 工具 | 核心定位 | 语言或接口 |
| --- | --- | --- |
| [Sonic Pi](https://sonic-pi.net/) | 实时音乐创作与演奏 | Ruby 风格 DSL |
| [Alda](https://alda.io/) | 文本化作曲与记谱 | 自定义 DSL |
| [Strudel](https://strudel.cc/) | 浏览器中的算法音乐与实时演奏 | JavaScript 与 Mini Notation |
| [TidalCycles](https://tidalcycles.org/) | 函数式音乐模式 | Haskell |
| [SuperCollider](https://supercollider.github.io/) | 算法作曲、声音合成与 DSP | sclang、OSC |
| [Web Audio API](https://developer.mozilla.org/en-US/docs/Web/API/Web_Audio_API) | 浏览器底层音频处理 | JavaScript API |
| [MIDI](https://midi.org/) | 音乐事件交换 | 协议与文件格式 |

Web Audio API 与 MIDI 是技术标准，而非与其他项目处于同一层级的音乐编程环境。MIDI 表达音符、控制器等事件，但本身不生成声音。

## 同一段音乐的四种表达

以 C3、E3、G3、B3 组成的 Cmaj7 琶音为例。为了使比较明确，统一采用 120 BPM，每小节四拍。将音符逆序，每小节先以四分音符演奏，每第三小节改用八分音符并重复两次。

| 小节 | 音符 | 每个音符的时值 |
| --- | --- | --- |
| 1 | B3 G3 E3 C3 | 1 拍 |
| 2 | B3 G3 E3 C3 | 1 拍 |
| 3 | B3 G3 E3 C3 B3 G3 E3 C3 | 0.5 拍 |

以下示例统一的是音高、事件起始间隔和循环结构，并非音色、包络或音频波形。代码依据官方文档编写，未在四种运行时中进行实际试听或逐事件验证。

### Strudel：描述音乐变化的规律

```javascript
setcpm(120 / 4)

note("c3 e3 g3 b3")
  .rev()
  .lastOf(3, x => x.fast(2))
  .sound("piano")
```

Strudel 将音乐抽象为 Pattern。`rev()` 反转周期内的事件，`lastOf(3, ...)` 在每组三个周期的最后一个周期应用变换，`fast(2)` 使模式以两倍密度出现。每个操作都返回新的 Pattern，因此可以继续组合。

时间拉伸可以通过 `slow(2)` 实现：

```javascript
note("c3 e3 g3 b3").rev().slow(2).sound("piano")
```

这会将逆序琶音分布到两个周期。变换顺序具有语义：先拉伸再反转，与先反转再拉伸并不必然相同，因为反转以周期为边界。这里将时间拉伸单独展示，以免与三小节比较混淆。

### Sonic Pi：描述演奏过程

```ruby
use_bpm 120
use_synth :piano

live_loop :arpeggio do
  i = tick
  notes = [:c3, :e3, :g3, :b3].reverse
  fast = i % 3 == 2

  (fast ? 2 : 1).times do
    notes.each do |n|
      play n
      sleep (fast ? 0.5 : 1)
    end
  end
end
```

Sonic Pi 使用 `play`、`sleep` 和 `live_loop` 直接描述演奏行为。循环、条件与计数器决定何时变化。多个 live loop 可以分别承担旋律、贝斯与打击乐，并在播放过程中重新执行修改后的代码。它也提供 Ring 等音乐序列抽象，并不局限于命令式编程。

例如，一个简单的爵士 ii–V–I 伴奏可以写成：

```ruby
use_bpm 110

live_loop :harmony do
  use_synth :piano
  play chord(:d3, :minor7)
  sleep 2
  play chord(:g3, :dom7)
  sleep 2
  play chord(:c3, :major7)
  sleep 4
end

live_loop :bass do
  use_synth :fm
  play :d2
  sleep 2
  play :g2
  sleep 2
  play :c2
  sleep 4
end
```

这种方式适合实时演奏、即兴实验、循环伴奏和音乐教育。

### Alda：描述音乐作品本身

```text
piano:
  (tempo 120)
  o3
  [
    b4 g4 e4 c4 |
    b4 g4 e4 c4 |
    b8 g8 e8 c8 b8 g8 e8 c8 |
  ]*4
```

Alda 最接近文本乐谱：`o3` 设置八度，`4` 与 `8` 分别表示四分音符和八分音符，`|` 标记小节，`*4` 将整个段落重复四次。与其他无限循环示例相比，这里有明确的结束位置。

它提供变量、重复、声部、速度及力度等记谱能力，也支持 Lisp 表达式，但直接书写音乐作品仍然是其最自然的使用方式。确定性的作品表达、版本控制和 MIDI 导出是其主要价值。

### SuperCollider：描述事件流与声音系统

```supercollider
(
s.waitForBoot {
    var pitches = [59, 55, 52, 48];
    Pbind(
        \midinote, Pseq(pitches, inf),
        \dur, Pseq([
            1, 1, 1, 1,
            1, 1, 1, 1,
            0.5, 0.5, 0.5, 0.5,
            0.5, 0.5, 0.5, 0.5
        ], inf),
        \amp, 0.15
    ).play(TempoClock(2));
};
)
```

`Pseq` 产生序列，`Pbind` 将音高、时值、力度等参数组合成事件流。这里使用默认合成器而非钢琴；SuperCollider 也支持高级 Pattern 组合、条件变化及自定义 SynthDef，因此不必局限于手动展开节奏。

SuperCollider 的核心架构将语言客户端与实时音频服务器（scsynth / supernova）分离，通过 OSC 通信。客户端负责生成事件及控制指令，服务器负责实时 DSP。开发者可以使用 UGens 构建振荡器、滤波器、包络、效果器及合成器。Sonic Pi 的声音引擎和 TidalCycles 常用的 SuperDirt 均建立在这一生态上。

## 四种抽象的区别

| 维度 | Sonic Pi | Alda | Strudel | SuperCollider |
| --- | --- | --- | --- | --- |
| 核心对象 | 演奏过程 | 乐谱 | 时间模式 | 事件流与信号 |
| 典型范式 | 命令式实时编程 | 文本记谱 | 声明式、函数式 | 事件流与 DSP |
| 模式变换 | 强 | 以记谱结构为主 | 极强 | 极强 |
| 自定义声音合成 | 内置合成器与控制 | 依赖 MIDI 音源 | Web 音频合成与采样 | 深度 DSP |
| 网页集成 | 非主要定位 | 非主要定位 | 原生浏览器环境 | 通常需要外部服务 |
| 学习成本 | 较低 | 较低 | 中等 | 较高 |

上述比较是基于设计定位的定性判断，并非性能测试。不同工具的能力存在重叠：Sonic Pi 可以抽象音乐模式，Alda 也有程序化表达能力，SuperCollider 同样具有丰富的函数式 Pattern 系统。

## 音乐模式作为可组合的对象

Strudel 最有吸引力的设计之一，是将音乐动机作为能够进行变换与组合的对象：

```javascript
const melody = note("c3 e3 g3 b3")

stack(
  melody,
  melody.rev().slow(2),
  melody.add(7).fast(2),
  melody.add(-12).slow(4)
).sound("piano")
```

同一动机经过逆行（Retrograde）、移调（Transposition）、增值（Augmentation）及减值（Diminution），形成多个有关联的声部。这里的移调以半音为单位。这些操作与传统作曲理论中的动机发展和对位思维密切相关，但不会自动保证和声或声部进行符合某种风格。

TidalCycles 提供这一函数式模式体系的基础思想；Strudel 将它带入 JavaScript 与浏览器生态，使算法音乐能够与网页交互、可视化以及 Web Audio 工作流结合。

## AI 辅助音乐创作与技术选型

如果使用 AI 生成音乐代码，选择的关键是希望 AI 表达什么：

- Alda：生成可阅读、可版本控制的确定性乐谱。
- Sonic Pi：生成实时演奏规则、伴奏与即兴实验。
- Strudel：生成可组合的节奏、旋律和动态变化规则。
- SuperCollider：同时设计音乐事件、音色、效果器和声音合成系统。

对于网页中的程序化背景音乐，Strudel 可以减少直接编写 Web Audio API 调度逻辑的成本；对于需要精细控制的音色设计、物理建模或 DSP，SuperCollider 更有探索价值；对于固定作品及 MIDI/DAW 工作流，Alda 或标准 MIDI 仍然值得考虑。

音乐编程最有价值的地方并不是让代码代替音乐，而是让音乐结构、演奏规则和声音生成过程变得可表达、可复用、可组合。

## 参考资料

- [Sonic Pi — Live Coding](https://sonic-pi.net/tutorial-09.html)
- [Alda — Tutorial](https://alda.io/tutorial/)
- [Alda — Cheat Sheet](https://alda.io/cheat-sheet/)
- [Strudel — Getting Started](https://strudel.cc/learn/)
- [Strudel — Pattern Effects](https://strudel.cc/workshop/pattern-effects/)
- [Strudel — Conditional Modifiers](https://strudel.cc/learn/conditional-modifiers/)
- [Strudel — FAQ](https://strudel.cc/learn/faq/)
- [SuperCollider — Pbind](https://doc.sccode.org/Classes/Pbind.html)
- [SuperCollider — Sequencing with Patterns](https://doc.sccode.org/Tutorials/Getting-Started/16-Sequencing-with-Patterns.html)
