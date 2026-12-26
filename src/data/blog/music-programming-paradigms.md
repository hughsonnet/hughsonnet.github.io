---
title: "音乐编程的四种范式：Sonic Pi、Alda、Strudel 与 SuperCollider"
description: "通过 Cmaj7 琶音与爵士 ii–V–I 比较音乐编程范式，探讨和弦转位、切分、独立声部、音源与 AI 辅助作曲。"
pubDatetime: 2026-12-26T09:38:00Z
modDatetime: 2026-12-26T10:46:00Z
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

## 爵士 ii–V–I：从柱式和弦到独立声部

统一采用 110 BPM、4/4 拍、两小节循环：第一小节 Dm7 和 G7 各占两拍，第二小节 Cmaj7 占四拍。钢琴负责和声，贝斯负责低音。前文 Sonic Pi 的 ii–V–I 示例采用这一结构。

### 基础伴奏的其他三种实现

Alda 直接记录和弦及贝斯时值：

```text
(tempo! 110)
piano:
  [
    o3 d2/f/a/>c o3 g2/b/>d/f |
    o3 c1/e/g/b |
  ]*4

acoustic-bass:
  o2 [d2 g2 | c1]*4
```

Strudel 可以直接表达和弦名称，也可以用逗号分隔的 Mini Notation 精确指定和弦音：

```javascript
setcpm(110 / 4)

stack(
  chord("<[Dm7 G7] Cmaj7>").voicing().sound("piano"),
  note("<[d2 g2] c2>").sound("gm_acoustic_bass")
)
```

SuperCollider 使用事件流组合两个声部：

```supercollider
(
s.waitForBoot {
    Ppar([
        Pbind(
            \midinote, Pseq([
                [50, 53, 57, 60],
                [55, 59, 62, 65],
                [48, 52, 55, 59]
            ], inf),
            \dur, Pseq([2, 2, 4], inf),
            \amp, 0.1
        ),
        Pbind(
            \midinote, Pseq([38, 43, 36], inf),
            \dur, Pseq([2, 2, 4], inf),
            \amp, 0.2
        )
    ]).play(TempoClock(110/60));
};
)
```

### 和弦转位、声部进行与切分节奏

相比始终使用原位和弦，选择相邻声部移动较小的 Voicing 可以使和声连接更加自然。

| 和弦 | 钢琴音高 | 钢琴配置 |
| --- | --- | --- |
| Dm7 | A3 C4 D4 F4 | 第二转位 |
| G7 | G3 B3 D4 F4 | 原位 |
| Cmaj7 | G3 B3 C4 E4 | 第二转位 |

注意：转位取决于整体最低音。若贝斯演奏根音，上表描述的是钢琴内部的配置，并不意味着整个乐队处于相应转位。

以八分音符为时间网格，钢琴起音位置为第一小节的 1&、2&、3&，第二小节的 1、2&、4。贝斯采用四分音符 Walking Bass。

Sonic Pi 可以通过 chord_invert 计算转位，通过 sleep 控制起音间隔：

```ruby
use_bpm 110

dm7 = chord_invert(chord(:d3, :minor7), 2)
g7 = chord(:g3, :dom7)
cmaj7 = chord_invert(chord(:c3, :major7), 2)

live_loop :piano do
  use_synth :piano
  sleep 0.5
  play dm7, sustain: 0.3
  sleep 1
  play dm7, sustain: 0.3
  sleep 1
  play g7, sustain: 0.3
  sleep 1.5
  play cmaj7, sustain: 0.3
  sleep 1.5
  play cmaj7, sustain: 0.3
  sleep 1.5
  play cmaj7, sustain: 0.3
  sleep 1
end

live_loop :bass do
  use_synth :fm
  play_pattern_timed [:d2, :f2, :g2, :b2,
                      :c2, :e2, :g2, :b2], 1
end
```

Alda 通过休止符与音符时值表达相同的起音网格：

```text
(tempo! 110)
piano:
  [
    r8 o3 a8/>c/d/f
    r8 o3 a8/>c/d/f
    r8 o3 g8/b/>d/f r4 |
    o3 g8/b/>c/e r4
    o3 g8/b/>c/e r4
    o3 g8/b/>c/e r8 |
  ]*4

acoustic-bass:
  o2 [d4 f4 g4 b4 | c4 e4 g4 b4]*4
```

Strudel 可以直接书写八分音符模式：

```javascript
setcpm(110 / 4)

stack(
  note(`<
    [~ [a3,c4,d4,f4] ~ [a3,c4,d4,f4]
     ~ [g3,b3,d4,f4] ~ ~]
    [[g3,b3,c4,e4] ~ ~ [g3,b3,c4,e4]
     ~ ~ [g3,b3,c4,e4] ~]
  >`).sound("piano"),
  note("<[d2 f2 g2 b2] [c2 e2 g2 b2]>")
    .sound("gm_acoustic_bass")
)
```

或者将和声、配置与节奏拆分为独立的模式。下面的自动 Voicing 不保证与手写配置完全一致：

```javascript
setcpm(110 / 4)

const harmony = chord("<[Dm7 G7] Cmaj7>")
const rhythm = "<[~ x ~ x ~ x ~ ~] [x ~ ~ x ~ ~ x ~]>"

stack(
  harmony.anchor("f4").voicing()
    .struct(rhythm).sound("piano"),
  note("<[d2 f2 g2 b2] [c2 e2 g2 b2]>")
    .sound("gm_acoustic_bass")
)
```

SuperCollider 使用音高数组与休止事件构建相同的节奏：

```supercollider
(
s.waitForBoot {
    var dm7 = [57, 60, 62, 65];
    var g7 = [55, 59, 62, 65];
    var cmaj7 = [55, 59, 60, 64];

    Ppar([
        Pbind(
            \midinote, Pseq([
                Rest(), dm7, Rest(), dm7,
                Rest(), g7, Rest(), Rest(),
                cmaj7, Rest(), Rest(), cmaj7,
                Rest(), Rest(), cmaj7, Rest()
            ], inf),
            \dur, 0.5,
            \legato, 0.6,
            \amp, 0.15
        ),
        Pbind(
            \midinote, Pseq([
                38, 41, 43, 47, 36, 40, 43, 47
            ], inf),
            \dur, 1,
            \amp, 0.2
        )
    ]).play(TempoClock(110/60));
};
)
```

### 避免机械的柱式和弦

切分节奏并不能独自解决伴奏的呆板感。真实爵士 Comping 还需要音符密度、声部独立性、力度及留白的变化。

#### 琶音

```javascript
setcpm(110 / 4)

stack(
  chord("<[Dm7 G7] Cmaj7>")
    .voicing().arp("0 2 1 3").sound("piano"),
  note("<[d2 f2 g2 b2] [c2 e2 g2 b2]>")
    .sound("gm_acoustic_bass")
)
```

琶音使和弦音依次出现，但过于规则的琶音同样可能显得机械。

#### 柱式和弦与分解和弦混合

```javascript
setcpm(110 / 4)

stack(
  note(`<
    [~ [a3,c4] f4 [c4,d4,f4]
     ~ [g3,b3] d4 f4]
    [[g3,b3,e4] ~ b3 d4
     [c4,e4] ~ g4 e4]
  >`).sound("piano").gain("0.6 0.8 0.5 0.7"),
  note("<[d2 f2 g2 b2] [c2 e2 g2 b2]>")
    .sound("gm_acoustic_bass").gain(0.8)
)
```

这里混合单音、双音、三音和弦及旋律填充。

#### 钢琴内部的独立声部

```javascript
setcpm(110 / 4)

stack(
  // Lower piano voices
  note(`<
    [~ [a3,c4] ~ ~ ~ [g3,b3] ~ ~]
    [[g3,b3] ~ ~ ~ ~ [b3,e4] ~ ~]
  >`).sound("piano").gain(0.65),

  // Upper melodic voice
  note(`<
    [~ ~ f4 a4 ~ f4 d4 ~]
    [e4 ~ g4 a4 ~ g4 e4 d4]
  >`).sound("piano").gain(0.75),

  // Walking bass
  note("<[d2 f2 g2 b2] [c2 e2 g2 b2]>")
    .sound("gm_acoustic_bass").gain(0.85)
)
```

将钢琴的高低声部拆分，可以产生呼应与复调效果，而非反复触发完整和弦。进一步的音乐设计包括：

| 技法 | 目的 |
| --- | --- |
| Broken Chords | 改变和弦音的起音顺序 |
| Shell Voicing | 突出三音与七音，减少音符密度 |
| Rootless Voicing | 为贝斯保留低频及根音空间 |
| Anticipation | 提前引入下一个和弦 |
| Voice Leading | 保持各声部的旋律性 |
| Call and Response | 让声部彼此回应 |
| Swing | 改变细分拍的时间比例 |
| Humanization | 微调力度及起音 |
| Space | 有意识地留白 |

这些示例是音乐结构实验，不是经过试听验证的成品。尤其是 Swing、包络及实际音符持续时间需要结合音源调整。

## 音源与听感：区分作曲和声音渲染

上述示例使用的声音来源不同，不能据此直接比较音质。Strudel 的钢琴与 GM 原声贝斯使用采样音色；Sonic Pi 示例的贝斯使用 FM 合成器；Alda 的表现依赖 MIDI 音源；SuperCollider 示例则使用默认合成器。

在 Strudel 中可以通过改变 sound 而保持其余模式不变来进行对照：

```javascript
setcpm(110 / 4)

const piano = chord("<[Dm7 G7] Cmaj7>")
  .voicing().struct("~ x ~ x x ~ x ~")
const bass = note("<[d2 f2 g2 b2] [c2 e2 g2 b2]>")

stack(
  piano.sound("piano"),
  bass.sound("gm_acoustic_bass")
)

// Replace the stack above with the following for comparison:
// stack(piano.sound("triangle"), bass.sound("sine"))
```

该实验保持音乐模式不变，但不同音源的包络、响度及频谱仍可能不同。Strudel 的优势是将 Web Audio API 的采样、合成、效果及调度封装在音乐模式接口之下，而非证明其底层 DSP 比 SuperCollider 更强。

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

### AI 与程序的职责划分

对于 LLM 辅助作曲，Strudel 的优势在于和声、节奏、力度、音色等参数可以独立定义并组合。对于确定性的乐谱编辑，Alda 仍有优势；对于底层声音设计，SuperCollider 的 OSC 客户端与音频服务器架构更适合外部控制。Sonic Pi 则适合实时演奏程序。

一种可探索的架构是：

```text
LLM：创意、结构、风格决策
  ↓
Music Theory Engine（如 Tonal.js）：和声计算与规则检查
  ↓
Strudel Pattern Engine：音乐模式、变换与调度
  ↓
Web Audio / MIDI / OSC：输出与外部音源
```

Strudel 的模式可以查询指定时间范围内的事件，从而构建自动化检查：验证音域、起音时间、和弦音及声部移动，检查局部修改是否影响其他声部。程序可以承担确定性计算，AI 则专注于创造性决策。这是建议的系统架构，并非现成集成或经过模型基准测试的结论。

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
- [Strudel — Samples](https://strudel.cc/learn/samples/)
- [Strudel — Synths](https://strudel.cc/learn/synths/)
- [Strudel — Audio Effects](https://strudel.cc/learn/effects/)
- [Tonal.js](https://github.com/tonaljs/tonal)
