---
title: "使用 NetworkManager 让所有 Wi-Fi 优先于有线网络"
description: "通过全局 Route Metric 配置，让 Linux 自动优先使用 Wi-Fi，而无需逐个修改无线连接。"
pubDatetime: 2026-12-27T11:52:00Z
tags:
  - linux
  - networking
  - networkmanager
---

在使用 NetworkManager 的 Linux 系统中（例如 Debian 13 Desktop），有线网络的默认 Route Metric 通常为 100，Wi-Fi 为 600。同一路由表中，对于相同目标前缀的路由，Metric 越小，优先级越高。

## 全局配置

以 root 身份创建配置文件：

```bash
nano /etc/NetworkManager/conf.d/90-wifi-metric.conf
```

写入：

```ini
[connection-wifi]
match-device=type:wifi
ipv4.route-metric=50
ipv6.route-metric=50
```

重新加载配置：

```bash
nmcli general reload conf
```

断开并重新连接 Wi-Fi，使配置生效。此操作可能短暂中断网络。

该规则适用于所有使用默认 Metric 的 Wi-Fi 连接，包括以后新增的连接，不需要修改有线网络配置。

## 验证

```bash
ip -4 route show default
ip -6 route show default
```

当 Wi-Fi 和有线网络均具有默认路由，且有线网络的 Metric 为 100 时，Wi-Fi 的 Metric 50 将优先。

如果某个连接已经显式设置 Metric，需要将其恢复为自动值（-1），才能继承全局配置：

```bash
nmcli con mod "连接名称" ipv4.route-metric -1 ipv6.route-metric -1
```

重新连接后验证。VPN、TUN 或策略路由可能改变实际出口，可通过 `ip rule` 和 `ip route show table all` 检查。

## 恢复默认

```bash
rm /etc/NetworkManager/conf.d/90-wifi-metric.conf
nmcli general reload conf
```

重新连接 Wi-Fi 即可恢复原有默认规则。

参考：[NetworkManager.conf 官方文档](https://networkmanager.dev/docs/api/latest/NetworkManager.conf.html)。
