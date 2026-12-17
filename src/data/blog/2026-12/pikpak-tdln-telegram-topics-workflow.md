---
title: "用 PikPak CLI 与 tdl-next 搭建 Telegram Topics 文件归档工作流"
description: "在 Linux 服务器上组合 PikPak CLI、tdl-next 与 FFmpeg，将云端文件按 Telegram Topics 分类归档，并处理视频封装、文件大小限制、图片原始质量和重复上传。"
pubDatetime: 2026-12-17T10:39:00Z
tags:
  - pikpak
  - telegram
  - tdl-next
  - linux
  - ffmpeg
  - automation
---

## 目标与架构

目标是把 PikPak 中指定目录的文件自动归档到 Telegram，并在 Telegram 内按类别浏览。整个流程由两个 CLI 负责云端读取和消息上传，FFmpeg 负责必要的视频重新封装：

- **PikPak CLI**：列出云端文件、读取元数据、下载原始文件。
- **tdl-next（命令 `tdln`）**：通过 MTProto 登录 Telegram，将文件上传到指定群组及 Topic。
- **FFmpeg / FFprobe**：检测媒体编码；对适合的 MKV 文件执行无损 Remux。
- **自动化脚本**：负责扫描、大小检查、去重、路由、清理和状态记录。

最终数据流：

```text
PikPak 指定目录
      │
      ▼
读取文件列表与大小
      │
      ▼
大小检查、重复检查
      │
      ▼
下载到临时目录
      │
      ▼
FFprobe 检测媒体
      │
      ├── MKV：无损封装为 MP4
      └── MP4 / 其他文件：按规则处理
      │
      ▼
按类别选择 Telegram Topic
      │
      ▼
tdln 上传
      │
      ▼
确认成功、记录状态、清理临时文件
```

这里采用 **PikPak CLI 下载到本地临时目录**，不使用 Rclone Mount 或 FUSE。它实现简单、便于调试，但需要服务器有足够的临时磁盘空间；传输期间文件会实际落盘。

## 1. 安装 CLI

### PikPak CLI

Linux / macOS 可使用官方安装脚本：

```bash
curl -fsSL https://download.mypikpak.com/cli/install.sh | bash
```

安装后检查：

```bash
pikpak version
```

默认安装目录为 `~/.local/bin`。如果安装脚本无法修改 Shell 启动配置，可在当前会话添加 PATH：

```bash
export PATH="$HOME/.local/bin:$PATH"
```

自动化任务建议使用可执行文件的绝对路径，避免 Cron 环境没有加载交互式 Shell 配置。

### tdl-next

```bash
curl -fsSL https://raw.githubusercontent.com/beautifulrem/tdl-next/main/scripts/install.sh | sh
```

检查版本：

```bash
tdln version
```

tdl-next 以独立二进制发布，内置 SQLite 和 TLS 实现，不需要单独部署数据库或 OpenSSL 运行时。官方 Linux x86-64 预编译版本要求 glibc 2.28 或更新版本；安装脚本会在解压前校验发布包的 SHA-256。

## 2. 分别完成 PikPak 与 Telegram 登录

### PikPak

在没有图形浏览器的远程服务器上执行：

```bash
pikpak auth login
pikpak auth status
```

CLI 会提供授权链接和短代码，可在另一台设备上完成授权。PikPak 官方说明，CLI 登录不需要把账号密码输入终端；完全无人值守的任务可以改用 Personal Access Token（PAT）。

自动化环境应通过受保护的环境变量或权限受限的凭据文件提供 PAT，不要把真实 Token 写进脚本、Git 仓库或日志。

### Telegram

使用二维码登录：

```bash
tdln login -T qr
```

在 Telegram 客户端打开 **Settings → Devices → Link Desktop Device**，扫描终端显示的二维码。随后检查账号和连接状态：

```bash
tdln account ls
tdln doctor --strict
```

## 3. 用私人超级群组和 Topics 分类

Telegram Topics 属于开启了论坛功能的超级群组。每个 Topic 有独立的消息历史、共享媒体和通知设置，适合将一个归档空间划分为多个类别。

创建一个私人群组，在群组设置中启用 Topics，然后按实际文件类别建立话题，例如：

- Movies & Videos
- Architecture
- Nature
- Photography
- Music
- Software
- Others

不需要为每个类别创建独立群组。一个私人超级群组即可容纳全部分类。

### 获取群组与 Topic ID

```bash
tdln chat ls -o table
```

tdl-next 会列出可访问的对话及论坛话题。记录目标群组的 `Target` 和各 Topic 的 ID。上传时同时指定群组和 Topic：

```bash
tdln up \
  -p "$HOME/data/images/Architecture" \
  -c "$GROUP_TARGET" \
  --topic "$TOPIC_ID" \
  --group
```

其中 `--chat`（简写 `-c`）指定群组，`--topic` 指定话题。tdl-next 官方 Quickstart 和 CLI 参考均提供了向论坛话题上传的用法。

## 4. PikPak 文件列表与下载

### 读取文件列表

```bash
pikpak ls -F json
```

列出指定文件夹时使用文件夹 ID：

```bash
pikpak ls "$FOLDER_ID" -F json
```

自动化脚本需要准确比较文件大小时，使用原始 JSON：

```bash
pikpak ls --raw -p "$FOLDER_ID"
```

`--raw` 返回 API 原始字段，其中 `size` 是字节数；列表可能分页，需要将 `next_page_token` 传给下一次 `-t` 请求。不要把单页结果误认为整个目录的完整清单。

### 下载到指定目录

`pikpak download` 默认下载到当前工作目录，并保留云端原始文件名。下载到某个目录时，先切换工作目录：

```bash
mkdir -p "$HOME/data"
cd "$HOME/data"
pikpak download "$FILE_ID"
```

`-o` / `--output` 指定的是单个文件的完整输出路径，不是目录。例如：

```bash
pikpak download "$FILE_ID" -o "$HOME/data/example.mp4"
```

## 5. 视频处理：MKV 无损 Remux

MKV 是容器格式。若其中的视频和音频编码已被 MP4 容器支持，通常不需要重新编码，只需重新封装（Remux）。

例如，源文件为 H.264 视频、AAC 音频的 MKV：

```bash
ffmpeg -i "$HOME/data/input.mkv" \
  -map 0:v:0 \
  -map 0:a:0? \
  -sn \
  -c copy \
  -movflags +faststart \
  "$HOME/data/output.mp4"
```

参数含义：

- `-map 0:v:0`：保留第一条视频轨道。
- `-map 0:a:0?`：存在时保留第一条音频轨道。
- `-sn`：不保留字幕轨道。
- `-c copy`：复制音视频数据，不重新编码。
- `-movflags +faststart`：将 MP4 的索引元数据（`moov`）移动到文件前部，改善在线播放时的读取体验。

检查输出：

```bash
ffprobe -v error \
  -show_entries format=format_name:stream=codec_type,codec_name,width,height \
  -of json "$HOME/data/output.mp4"
```

这不是对所有 MKV 都适用的万能转换。若源编码不适合 MP4，Remux 可能失败；此时应保留原文件并记录失败，不要在归档流程中擅自重新编码。当前规则只处理已确认兼容的编码组合。

tdl-next 上传 MP4 时，会检查 MP4 元数据位置；只有 `moov` 位于媒体数据 `mdat` 之前，才会标记为支持流式播放。使用 `+faststart` 可以满足这一布局要求。

## 6. 文件大小策略

Telegram 官方 FAQ 当前说明，普通账号单文件上限为 2 GB，Premium 可达到 4 GB。本工作流不依赖 Premium 能力，统一采用保守的 2 GB 策略上限：

```text
MAX_FILE_SIZE = 2,000,000,000 bytes
```

处理顺序：

1. 从 PikPak 文件列表读取原始字节数。
2. 原始文件超过阈值时直接跳过，不下载。
3. 下载和 Remux 完成后，再检查最终文件大小。
4. 最终文件超过阈值时不上传，并记录原因。

tdl-next 的传输分块大小是网络传输参数，不等于把一个视频拆成多个独立视频文件。本流程不自动切割超限视频，而是跳过并保留在 PikPak 中。

## 7. 图片归档：保留原始文件

tdl-next 提供两种不同的上传方式：

- 默认 Document：作为文件上传，保留原始文件内容，适合归档和后续下载。
- `--photo`：作为 Telegram 照片上传，Telegram 会按照片媒体处理；不应将它视为逐字节无损的原始文件备份。

如果优先考虑原始分辨率、文件格式和 EXIF 等元数据，使用默认 Document 模式，不添加 `--photo`。

`--group` 可以把同类文件分组发送，每组最多 10 项。对一个分类目录执行：

```bash
tdln up \
  -p "$HOME/data/images/Architecture" \
  -c "$GROUP_TARGET" \
  --topic "$ARCHITECTURE_TOPIC_ID" \
  --group
```

不同类别分别上传到对应 Topic。Document 分组的界面呈现与普通照片网格不同，建议先用少量样本在常用客户端验证。若使用 `--photo`，tdl-next 会拒绝超过 10 MiB 的图片；这也是不适合把它作为原始图片归档默认模式的原因。

## 8. 重复文件检查

tdl-next 的 `chat export` 可以导出群组或指定 Topic 中的媒体消息：

```bash
tdln chat export \
  -c "$GROUP_TARGET" \
  --topic "$TOPIC_ID" \
  -o "$HOME/topic-history.json"
```

导出记录包含消息 ID 和媒体文件名，可以先生成名称索引：

```bash
jq -r '.messages[].file | select(length > 0)' \
  "$HOME/topic-history.json"
```

这只能做文件名级别的初筛。导出记录不包含媒体内容哈希和文件大小，因此不能仅凭同名判断内容相同。

建议自动化程序维护一个轻量 SQLite 状态库，至少记录：

- PikPak 文件 ID、原始名称和原始大小；
- 处理后的文件名、大小和 SHA-256；
- 目标群组与 Topic ID；
- 上传状态、Telegram 消息 ID（若上传回执可取得）；
- 跳过或失败原因。

对于已经存在于历史消息中的文件名，可以先标记为疑似重复；对脚本之后处理的文件，则用 SHA-256 建立可靠的内容索引。tdl-next 自身也会保存上传状态和幂等回执，有助于重复运行和失败恢复，但不能替代对任意历史媒体的内容哈希检查。

## 9. 自动化执行顺序

将上述步骤组合后，建议采用以下状态流程：

1. 扫描指定 PikPak 文件夹，并完整处理分页。
2. 读取文件 ID、名称和字节数。
3. 超过 2 GB 的文件标记为 `skipped_size`。
4. 根据文件类型和目标分类选择 Topic。
5. 检查历史名称索引及本地状态库。
6. 下载到临时目录，保留原始文件名。
7. 对 MKV 执行 FFprobe 检测；仅对兼容编码执行无损 Remux。
8. 再次检查待上传文件大小。
9. 使用 `tdln up --chat ... --topic ...` 上传；图片默认采用 Document 模式，按需使用 `--group`。
10. 确认 Telegram 上传成功后记录消息信息并清理临时文件。

初期不应在上传失败时删除本地文件。确认上传回执后再清理；tdl-next 的 `--rm` 也只删除本地源文件，不会删除 PikPak 云端原文件。对于 Remux 产生的临时 MP4 和下载得到的原始 MKV，自动化程序应在确认上传成功后统一清理。

定时任务应使用绝对可执行文件路径、明确的工作目录和受保护的认证环境变量。日志记录文件 ID、处理阶段、目标 Topic、结果和错误原因，不记录访问令牌或下载直链。

## 当前验证状态

已完成 CLI 安装，并验证了单个 H.264 / AAC MKV 文件通过 FFmpeg 无损 Remux 为 MP4，再由 tdl-next 上传的流程。

尚待验证的部分包括：新建私人超级群组并启用 Topics、通过 `tdln chat ls` 获取实际 Topic ID、Document 分组在目标客户端中的展示效果，以及完整的无人值守扫描、去重和失败恢复。

## References

- [PikPak CLI 官方页面](https://pikpakdrive.com/en-US/cli)
- [PikPak CLI 官方 FAQ](https://mypikpak.com/en-US/faq)
- [PikPak CLI 官方 Agent Skill / 命令参考](https://github.com/pikcloud/skills/blob/main/skills/pikpak-cli/SKILL.md)
- [tdl-next 安装文档](https://github.com/beautifulrem/tdl-next/blob/main/docs/zh/installation.md)
- [tdl-next CLI 参考](https://github.com/beautifulrem/tdl-next/blob/main/docs/zh/cli.md)
- [tdl-next Quickstart](https://github.com/beautifulrem/tdl-next/blob/main/docs/quickstart.md)
- [Telegram Forum Topics API](https://core.telegram.org/api/forum)
- [Telegram FAQ](https://telegram.org/faq)
- [FFmpeg Documentation](https://ffmpeg.org/ffmpeg.html)
