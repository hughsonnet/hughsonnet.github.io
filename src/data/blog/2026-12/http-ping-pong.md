---
title: "HTTP Ping-Pong：轻量级健康检查接口的原理"
description: "通过 HTTP /ping 接口理解应用层健康检查、反向代理链路及服务可观测性，并使用 Go 实现最小示例。"
pubDatetime: 2026-12-12T03:39:51Z
tags:
  - http
  - backend
  - go
  - observability
---

## HTTP Ping-Pong

许多后端服务提供轻量级的健康检查接口（Health Check Endpoint）。例如，Remark42 评论系统收到对 `/ping` 的 HTTP GET 请求时，会返回纯文本 `pong`。

```bash
curl https://comments.example.com/ping
```

输出：

```text
pong
```

其中 `comments.example.com` 为示例域名。

这个过程不需要渲染 HTML，也不需要执行 JavaScript。浏览器可以直接显示服务器返回的纯文本响应。

Ping-Pong 的命名借用了乒乓球的往返概念：客户端发出请求，服务端返回响应，以此确认服务能够正常通信。

## 请求链路

以通过 Cloudflare Tunnel 暴露的 Remark42 服务为例：

1. 客户端解析域名并建立 HTTPS 连接。
2. Cloudflare Edge 接收 HTTP 请求。
3. Cloudflare Tunnel 将请求转发至服务器上的 cloudflared。
4. cloudflared 将请求转发至本机 Remark42 HTTP 服务。
5. Remark42 返回响应，沿代理链路传回客户端。

收到正常且未经缓存的 `pong` 响应，说明此次请求经过的 DNS、HTTPS、隧道路由和应用 HTTP 接口基本可用。

但这并不代表数据库、用户认证、评论发布等业务功能也全部正常。

## 使用 Go 实现

Go 标准库中的 `net/http` 足以实现一个最小的健康检查接口：

```go
package main

import (
    "log"
    "net/http"
)

func main() {
    http.HandleFunc("GET /ping", func(w http.ResponseWriter, r *http.Request) {
        w.Header().Set("Content-Type", "text/plain; charset=utf-8")
        w.Header().Set("Cache-Control", "no-store")
        w.Write([]byte("pong"))
    })

    log.Fatal(http.ListenAndServe("127.0.0.1:8080", nil))
}
```

该示例使用 Go 1.22 起支持的 HTTP 方法路由语法，并非 Remark42 的实际源码。

运行：

```bash
go run main.go
```

在另一个终端测试：

```bash
curl -i http://127.0.0.1:8080/ping
```

正常情况下，服务返回 HTTP 200 和 `pong`。监听回环地址可以避免直接暴露服务端口；如需公网访问，可以通过反向代理提供 HTTPS。

`Cache-Control: no-store` 用于避免缓存健康检查响应，以免旧响应掩盖后端故障。实际部署时也应确保代理层不强制缓存该接口。

## HTTP Ping 与 ICMP Ping

| 特性 | ICMP Ping | HTTP Ping |
| --- | --- | --- |
| 协议 | ICMP | HTTP / HTTPS |
| 检查对象 | 网络主机 | 应用服务 |
| 响应方 | 网络协议栈 | HTTP 服务 |
| 验证 HTTPS | 否 | 使用 HTTPS 时可以 |
| 验证反向代理路由 | 否 | 可以检查实际经过的路由 |

ICMP Ping 成功不代表 HTTP 服务正常；反之，服务器禁用 ICMP 响应也不意味着 HTTP 服务不可用。

## 常见健康检查接口

| Endpoint | 常见用途 |
| --- | --- |
| `/ping` | 基础应用层连通性检查 |
| `/health`、`/healthz` | 服务健康状态 |
| `/livez` | 服务是否存活（Liveness） |
| `/readyz` | 服务是否准备好接收请求（Readiness） |
| `/metrics` | 运行指标 |
| `/version` | 版本信息 |

这些路径是常见约定，并非 HTTP 强制标准。具体行为取决于应用实现。

对于简单服务，一个轻量级的 `/ping` 接口通常就足以辅助人工诊断和基础监控。对于依赖数据库、消息队列等组件的应用，则可以另外设计 Readiness 检查，以区分进程存活与业务就绪状态。

## References

- [Go net/http](https://pkg.go.dev/net/http)
- [Remark42](https://remark42.com/)
- [Cloudflare Tunnel](https://developers.cloudflare.com/cloudflare-one/connections/connect-networks/)
