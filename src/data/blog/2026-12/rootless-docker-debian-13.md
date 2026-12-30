---
title: "Debian 13 配置 Rootless Docker：为 Codex 隔离宿主机权限"
description: "在 Debian 13 上并行部署 Rootless 与 Rootful Docker，移除普通用户的 docker 组权限，并配置 Codex 可用的容器开发环境。"
pubDatetime: 2026-12-30T00:00:00Z
tags: ['Docker', 'Rootless', 'Debian', 'Codex', 'Linux', 'Security']
---

## 背景

在服务器上使用 Codex CLI 时，经常需要构建镜像、启动 Compose 服务和查看容器日志。传统 Docker 的 daemon 以 root 身份运行，加入 docker 用户组实际上意味着获得近似 root 的权限。为了兼顾开发便利性与安全性，可以保留原来的 Rootful Docker，同时为普通用户部署独立的 Rootless Docker，再移除其 docker 组权限。

## 实测环境

| 项目 | 配置 |
| --- | --- |
| 系统 | Debian GNU/Linux 13 (trixie) |
| 内核 | 6.12.122+deb13-amd64 |
| Docker Engine | 29.10.2 |
| Docker Compose | v5.8.1 |
| Buildx | v0.39.1 |
| 架构 | x86_64 |
| CPU / 内存 | 4 核 / 13.58 GiB |
| 普通用户 UID | 1000 |

下文用 `devuser` 代指普通用户，执行时替换为实际用户名。假设 Docker CE 已通过官方 apt 软件源安装。

## 一、安装 Rootless Docker

安装依赖（管理员执行）：

```bash
sudo apt update
sudo apt install uidmap dbus-user-session docker-ce-rootless-extras
```

以普通用户检查 subordinate UID/GID：

```bash
grep "^$(whoami):" /etc/subuid /etc/subgid
```

两项均应有至少 65536 个可用映射 ID；如果不足，应由管理员分配不冲突的范围。

以普通用户执行以下命令，不要使用 sudo：

```bash
dockerd-rootless-setuptool.sh install --force
```

这里的 `--force` 用于保留正在运行的 Rootful Docker，不必停止原有生产服务。

设置用户服务启动以及退出登录后继续运行：

```bash
systemctl --user enable --now docker
sudo loginctl enable-linger "$USER"
```

如果普通用户无 sudo 权限，由 root 执行 `loginctl enable-linger devuser`。

## 二、验证安装

```bash
docker context use rootless
docker info
docker run --rm hello-world
```

本次实测成功拉取并运行 hello-world，关键输出如下：

```text
Context: rootless
Server Version: 29.10.2
Storage Driver: overlayfs
Cgroup Driver: systemd
Cgroup Version: 2
Security Options:
  seccomp
  rootless
  cgroupns
Hello from Docker!
```

同时检查 `DOCKER_HOST` 和 `DOCKER_CONTEXT` 环境变量是否覆盖了预期的 context。

## 三、两套 Docker 如何并存

| 项目 | Rootful | Rootless |
| --- | --- | --- |
| daemon 身份 | root | 普通用户 |
| Socket | `/var/run/docker.sock` | `/run/user/1000/docker.sock` |
| 默认数据目录 | `/var/lib/docker` | `~/.local/share/docker` |
| 容器、镜像、网络、数据卷 | 独立 | 独立 |

普通用户通过 `docker --context rootless ps` 查看开发容器；管理员通过 `sudo docker -H unix:///var/run/docker.sock ps` 管理原有服务。

两套 daemon 不应共用数据目录。若需要迁移已有服务，应重新创建容器，并备份恢复数据卷或数据库，检查 UID/GID 映射及目录权限。两个 daemon 也不能同时绑定同一宿主机地址和端口。

## 四、移除 docker 用户组权限

以 root 身份执行（替换用户名）：

```bash
gpasswd -d devuser docker
id devuser
getent group docker
```

本次实际遇到的问题是：root 执行 `id 用户名` 已经看不到 docker 组，但普通用户执行 `id` 或 `id -nG` 仍然显示 docker。

这是因为前者查询系统账户数据库，后者显示当前进程持有的凭据。修改组成员关系不会自动更新已经存在的进程。

最彻底的方法是在维护窗口重启服务器。也可以从独立 root 会话执行：

```bash
loginctl terminate-user devuser
```

注意这会结束用户会话和用户级服务，包括 Rootless Docker；相关容器可能中断。重新登录后如有需要执行 `systemctl --user start docker`。还应确保不存在其他仍持有旧组权限的进程。

重新登录普通用户后验证：

```bash
id -nG
docker context show
docker --context rootless ps
docker -H unix:///var/run/docker.sock ps
```

预期：用户组不再含 docker，Rootless Docker 正常访问，而 Rootful Docker socket 返回权限不足（假设没有其他 ACL 或授权）。管理员仍可使用原有 Docker。

本次已确认系统账户组成员被移除；旧会话仍持有 docker 组，彻底刷新及最终隔离验证尚待完成。

## 五、Host 网络支持

Docker Engine 29.5 起，Rootless Docker 的 host 网络可以直接共享宿主机网络命名空间。较早版本的 host 网络仍位于 RootlessKit 的网络命名空间。

本次安装的 29.10.2 满足版本条件，但尚未实际验证 host 网络行为。可分别执行：

```bash
readlink /proc/self/ns/net
docker --context rootless run --rm --network host alpine readlink /proc/self/ns/net
```

比较网络命名空间编号是否一致。Compose 中可使用 `network_mode: host`，此时不应再依赖 `ports` 进行映射。

Host 网络减少隔离，容器可能访问宿主机仅监听 localhost 的服务。它也不会授予宿主机 root 权限；低位端口、路由、网卡、VPN 和硬件访问等仍受系统权限限制。普通应用优先使用 bridge 网络。

## 六、处理 cgroup 警告（可选）

本次 `docker info` 出现了 `No cpuset support`、`No io.weight support` 及 `No io.max` 等警告，表示部分 CPU 核心绑定及磁盘 I/O 控制功能不可用，并不妨碍 hello-world 和常规开发容器运行。

检查控制器：

```bash
cat /sys/fs/cgroup/user.slice/user-$(id -u).slice/user@$(id -u).service/cgroup.controllers
```

如果需要完整资源控制，可由管理员针对 UID 1000 创建 systemd drop-in：

```bash
sudo mkdir -p /etc/systemd/system/user@1000.service.d
sudo tee /etc/systemd/system/user@1000.service.d/delegate.conf <<'CONF'
[Service]
Delegate=cpu cpuset io memory pids
CONF
sudo systemctl daemon-reload
```

在维护窗口重启服务器或重新启动对应的用户服务管理器，再检查 `docker info`。实际可用控制器还取决于上级 cgroup 和内核配置。本次尚未实际应用此可选调整。

对开发服务可以按需使用 Compose 资源限制：

```yaml
services:
  app:
    image: your-image
    cpus: 2.0
    mem_limit: 2g
    pids_limit: 512
```

以上仅为示例，不是整套 Rootless Docker 的总资源上限。

## 七、日常维护与 Codex 使用

```bash
systemctl --user is-enabled docker
systemctl --user is-active docker
loginctl show-user "$USER" -p Linger
journalctl --user -u docker -f
```

常用路径：

- daemon 配置：`~/.config/docker/daemon.json`
- 数据目录：`~/.local/share/docker/`
- systemd 用户服务：`~/.config/systemd/user/docker.service`
- Socket：`$XDG_RUNTIME_DIR/docker.sock`

Codex 以普通用户运行时，可以继续使用 `docker build`、`docker compose up -d`、`docker logs` 等常用命令，只需确保连接到 rootless context，且 Codex 沙箱允许相关操作。沙箱审批并不等于系统 root 权限。

不建议通过给 Docker socket 设置全员可写权限或授予无限制免密 `sudo docker` 来恢复便利性。Rootless Docker 也不是完整的安全沙箱：它仍可能访问该普通用户有权访问的文件，宿主机内核仍然共享。生产服务应保持独立授权，重要密钥和部署权限也应与开发用户分离。

## 总结

本次已经成功在 Debian 13 上安装并运行 Rootless Docker，并从系统账户配置中移除了普通用户的 docker 组成员资格。后续只需刷新旧会话，确认权限隔离、开机启动和 Codex 实际访问情况。原来的 Rootful Docker 无需迁移即可保留。

## 参考资料

- [Docker Rootless 安装](https://docs.docker.com/engine/security/rootless/)
- [Rootless 使用技巧与资源限制](https://docs.docker.com/engine/security/rootless/tips/)
- [Rootless 故障排查](https://docs.docker.com/engine/security/rootless/troubleshoot/)
- [Docker Linux 安装后配置](https://docs.docker.com/engine/install/linux-postinstall/)
- [Host 网络驱动](https://docs.docker.com/engine/network/drivers/host/)
- [UID/GID 映射](https://docs.docker.com/engine/security/rootless/uid-gid-mapping/)
