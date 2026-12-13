---
title: 'AI 音乐转录模型选型：SheetSage2、MuScriptor 与 Basic Pitch'
description: '根据主旋律、和弦、多乐器 MIDI 转录及轻量部署等实际需求选择音乐转录模型。'
pubDatetime: 2026-12-13T11:34:00Z
tags: ['AI', 'Music', 'MIDI']
---

## Model Selection

| 使用场景 | 优先选择 |
| --- | --- |
| 完整歌曲的主旋律 MIDI | SheetSage2-AR |
| 歌曲和弦进行 | SheetSage2-AR |
| 调性、节拍与曲式 | SheetSage2-AR |
| 完整歌曲转多轨 MIDI | MuScriptor-large |
| 爵士乐队各乐器扒谱 | MuScriptor-large |
| 鼓组 MIDI | MuScriptor-large |
| 独奏吉他 | Basic Pitch |
| 吉他推弦、揉弦 | Basic Pitch |
| 低资源音符识别 | Basic Pitch |
| 浏览器端本地推理 | Basic Pitch |

## SheetSage2

SheetSage2 面向音乐语义分析，能够从完整歌曲中提取主旋律、和弦、节拍、调性及曲式结构。主旋律可以转换为包含具体音高和时间信息的 MIDI 音符。

其优势是从复杂混音中识别具有音乐意义的主旋律和和声，而非完整还原每件乐器的演奏。根据和弦标签生成的 MIDI 伴奏不等同于原曲实际演奏的 Voicing。

适合歌曲分析、Lead Sheet 制作及重新编曲。

## MuScriptor

MuScriptor 面向多乐器自动音乐转录（Automatic Music Transcription, AMT），从混音中识别乐器类别、音符及其起止时间，生成多轨 MIDI。

相比不区分乐器的复音转录模型，它更适合还原 Bass Line、钢琴伴奏、吉他及鼓组等独立演奏内容。但密集混音、复杂和声及鼓组识别仍可能出现漏音、误音和时间偏差，需要人工校正。

## Basic Pitch

Spotify 的 Basic Pitch 是轻量级复音 Audio-to-MIDI 模型，支持 Pitch Bend，适合独奏吉他等需要保留推弦、揉弦和连续音高变化的场景。

它支持 CPU 推理，并提供 TypeScript 实现，可用于浏览器端部署。对于完整乐队混音，它不直接区分不同乐器，因而不宜将其作为多轨转录的首选。独奏吉他的推荐是基于模型特点的选型起点，并不意味着它在所有吉他录音上准确率最高。

## Conclusion

三个模型分别侧重音乐语义、多乐器演奏事件和轻量复音转录，具有互补性。

完整歌曲可优先使用 SheetSage2 分析音乐结构，使用 MuScriptor 提取多轨 MIDI；单乐器录音或分离后的音轨可尝试 Basic Pitch。音源分离可能引入伪影，因此应通过实际音频对比直接转录和分离后转录的效果。

目前没有统一数据集及音符级指标下的三者公平对照结果，以上为面向任务的选型建议，而非绝对准确率排名。实时处理能力也需根据具体硬件和延迟要求验证。商业部署前应分别核查代码与模型权重的许可证。

## References

- [SheetSage2](https://huggingface.co/m-a-p/SheetSage2)
- [MuScriptor-large](https://huggingface.co/MuScriptor/muscriptor-large)
- [Spotify Basic Pitch](https://github.com/spotify/basic-pitch)
- [Basic Pitch TypeScript](https://github.com/spotify/basic-pitch-ts)
