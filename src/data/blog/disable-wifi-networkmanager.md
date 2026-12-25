---
title: "在 Debian 中持久关闭 Wi-Fi"
description: "使用 NetworkManager 禁用自动开启的 Wi-Fi。"
pubDatetime: 2026-12-25T17:00:00Z
tags:
  - linux
  - debian
  - networkmanager
---

在使用 NetworkManager 的 Debian 桌面系统中，如果 Wi-Fi 关闭后又自动开启，可以直接通过命令行关闭无线网络。

```bash
sudo nmcli radio wifi off
```

该设置通常会跨重启保留。此方法已在 Debian 13 上验证有效，但自动开启的具体原因尚未确定。

查看状态：

```bash
nmcli radio wifi
```

恢复 Wi-Fi：

```bash
sudo nmcli radio wifi on
```

如果问题仍然存在，可以查看 NetworkManager 日志：

```bash
sudo journalctl -fu NetworkManager
```

参考：[NetworkManager nmcli 文档](https://networkmanager.dev/docs/api/latest/nmcli.html)。
