---
title: "改善 Samba 与 Apple 设备的 SMB 兼容性"
description: "通过 Samba 的 fruit 和 streams_xattr 模块改善 Apple 客户端兼容性。"
pubDatetime: 2026-12-25T17:00:00Z
tags:
  - linux
  - samba
  - smb
---

在 Linux 上通过 Samba 向 iPhone 或 Mac 提供 SMB 文件共享时，可以启用 Apple 兼容性扩展。

编辑 `/etc/samba/smb.conf`，在 `[global]` 段添加以下配置（也可以仅在需要的共享段配置）：

```ini
vfs objects = fruit streams_xattr
```

如果已有 `vfs objects` 配置，应合并模块列表，而不是重复定义。Debian 上若缺少相关模块，可安装 `samba-vfs-modules`。

检查配置并重启服务：

```bash
sudo testparm
sudo systemctl restart smbd
```

`fruit` 提供 Apple SMB 兼容性扩展，`streams_xattr` 支持通过扩展属性保存备用数据流。此配置并非所有 iOS SMB 连接问题的通用修复，也不需要启用 SMB1。

参考：[Samba vfs_fruit 文档](https://www.samba.org/samba/docs/current/man-html/vfs_fruit.8.html)。
