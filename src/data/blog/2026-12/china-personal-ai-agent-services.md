---
title: "中国大陆个人 AI 助手：开放 API、MCP 与生活服务"
description: "梳理中国大陆面向个人 AI Agent 的餐饮、购物、地图、充电、出行和物流服务，区分官方接口、商家接口与第三方自动化方案。"
pubDatetime: 2026-12-15T19:12:00Z
tags:
  - ai
  - mcp
  - api
  - automation
---

判断一个生活服务是否真正 AI-friendly，不在于它有没有自己的 AI 助手，而在于用户能否带着自己的 AI 来使用服务（Bring Your Own Agent，BYOA）。

传统 App 将数据、业务能力和界面绑定在一起。开放 API 与 MCP 则允许用户保留自己喜欢的交互方式，并在不同服务之间组合数据和执行能力。

本文以 2026 年 12 月 16 日（北京时间）公开资料为参考，重点关注个人消费者，而非商家或企业合作伙伴。官方文档列出的能力不等同于已经完成实际调用测试。

## 优先接入的生活服务

如果要构建一个中国大陆日常生活的个人 AI 助手，可以优先接入以下服务：

<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 360 350" width="100%" role="img" aria-label="个人 AI 助手的九项优先接入服务：高德、新电途、麦当劳、瑞幸、美团、滴滴、快递100、飞常准、Playwright" style="display:block;max-width:640px;height:auto;margin:1.5rem auto;font-family:inherit">
  <rect x="1" y="1" width="358" height="348" rx="14" fill="none" stroke="currentColor" stroke-opacity=".18"/>
  <g transform="translate(60 14)">
    <g transform="translate(-15 4) scale(1.25)" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M20 10c0 6-8 12-8 12S4 16 4 10a8 8 0 1 1 16 0Z"/><circle cx="12" cy="10" r="2.5"/></g>
    <text x="0" y="55" text-anchor="middle" font-size="15" font-weight="600" fill="currentColor">高德</text>
    <text x="0" y="75" text-anchor="middle" font-size="12" fill="currentColor" opacity=".65">地图</text>
  </g>
  <g transform="translate(180 14)">
    <g transform="translate(-15 4) scale(1.25)" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><rect x="2" y="6" width="18" height="12" rx="2"/><path d="M22 10v4M12 8l-4 5h5l-3 4"/></g>
    <text x="0" y="55" text-anchor="middle" font-size="15" font-weight="600" fill="currentColor">新电途</text>
    <text x="0" y="75" text-anchor="middle" font-size="12" fill="currentColor" opacity=".65">充电</text>
  </g>
  <g transform="translate(300 14)">
    <g transform="translate(-15 4) scale(1.25)" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M3 10a9 7 0 0 1 18 0ZM3 14h18M4 18h16a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2Z"/><path d="M8 6h.01M15 5h.01"/></g>
    <text x="0" y="55" text-anchor="middle" font-size="15" font-weight="600" fill="currentColor">麦当劳</text>
    <text x="0" y="75" text-anchor="middle" font-size="12" fill="currentColor" opacity=".65">餐饮</text>
  </g>
  <g transform="translate(60 126)">
    <g transform="translate(-15 4) scale(1.25)" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M3 8h15v8a5 5 0 0 1-5 5H8a5 5 0 0 1-5-5ZM18 9h2a3 3 0 0 1 0 6h-2M7 2v3M12 2v3"/></g>
    <text x="0" y="55" text-anchor="middle" font-size="15" font-weight="600" fill="currentColor">瑞幸</text>
    <text x="0" y="75" text-anchor="middle" font-size="12" fill="currentColor" opacity=".65">咖啡</text>
  </g>
  <g transform="translate(180 126)">
    <g transform="translate(-15 4) scale(1.25)" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><circle cx="5" cy="17" r="4"/><circle cx="19" cy="17" r="4"/><path d="m5 17 5-9 4 9H5m9 0 5-8-2-5h-3M7 8h5"/></g>
    <text x="0" y="55" text-anchor="middle" font-size="15" font-weight="600" fill="currentColor">美团</text>
    <text x="0" y="75" text-anchor="middle" font-size="12" fill="currentColor" opacity=".65">本地生活</text>
  </g>
  <g transform="translate(300 126)">
    <g transform="translate(-15 4) scale(1.25)" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="m4 10 2-5h12l2 5M3 18v2M21 18v2"/><rect x="2" y="10" width="20" height="8" rx="2"/><path d="M6 14h2m8 0h2"/></g>
    <text x="0" y="55" text-anchor="middle" font-size="15" font-weight="600" fill="currentColor">滴滴</text>
    <text x="0" y="75" text-anchor="middle" font-size="12" fill="currentColor" opacity=".65">出行</text>
  </g>
  <g transform="translate(60 238)">
    <g transform="translate(-15 4) scale(1.25)" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="m12 2 9 5v10l-9 5-9-5V7Zm0 10 9-5M12 12 3 7m9 5v10M7 4.5l10 5.5"/></g>
    <text x="0" y="55" text-anchor="middle" font-size="15" font-weight="600" fill="currentColor">快递100</text>
    <text x="0" y="75" text-anchor="middle" font-size="12" fill="currentColor" opacity=".65">物流</text>
  </g>
  <g transform="translate(180 238)">
    <g transform="translate(-15 4) scale(1.25)" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="m22 2-7 20-4-9-9-4 20-7ZM22 2 11 13"/></g>
    <text x="0" y="55" text-anchor="middle" font-size="15" font-weight="600" fill="currentColor">飞常准</text>
    <text x="0" y="75" text-anchor="middle" font-size="12" fill="currentColor" opacity=".65">航旅</text>
  </g>
  <g transform="translate(300 238)">
    <g transform="translate(-15 4) scale(1.25)" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="M2 3h3l3 13h11l3-10H6"/><circle cx="9" cy="21" r="1.5"/><circle cx="18" cy="21" r="1.5"/></g>
    <text x="0" y="55" text-anchor="middle" font-size="15" font-weight="600" fill="currentColor">Playwright</text>
    <text x="0" y="75" text-anchor="middle" font-size="12" fill="currentColor" opacity=".65">综合购物</text>
  </g>
</svg>

其中 Playwright 是网页自动化工具，而不是购物平台或官方商业接口；用于没有合适开放接口但具备网页版的服务。

| 服务 | 接入方式 | 主要用途 |
| --- | --- | --- |
| [高德地图](https://lbs.amap.com/api/mcp-server/) | 官方 API、MCP、CLI、Skill | 地点搜索、路线规划 |
| [新电途](https://www.longshine.com/newsInfo/1022) | 官方 MCP（阿里云百炼） | 充电站检索 |
| [麦当劳中国](https://open.mcd.cn/mcp) | 官方 MCP | 菜单、优惠券、点餐 |
| [瑞幸咖啡](https://open01.luckincoffeecdn.com/mcp) | 官方 AI 开放入口 | 咖啡点餐等能力，具体权限待核实 |
| [美团](https://developer.meituan.com/) | 官方 MCP、Skill | 部分本地生活服务 |
| [滴滴](https://mcp.didichuxing.com/claw) | 官方 MCP、Skill | 估价、叫车、订单管理 |
| [快递100](https://api.kuaidi100.com/document/mcp-summary) | 官方 API、MCP、Skill | 物流查询、运费及时效预估 |
| [飞常准](https://cmcp.variflight.com/) | 官方 MCP | 航班动态、行程、票价和预订 |
| [Playwright](https://playwright.dev/) | 浏览器自动化 | 综合购物及其他网页服务 |

## 餐饮与本地生活

麦当劳中国的官方 MCP 是消费者业务开放的典型案例。个人登录开放平台获取 Token 后，可以将远程 MCP Server 配置到兼容客户端。官方工具覆盖餐品、优惠券和点餐等业务，具体授权范围以控制台为准。

远程端点：`https://mcp.mcd.cn`。

瑞幸也设有 AI 开放平台，但本次未能读取其完整工具说明，不能据此保证所有点餐和优惠能力均可供个人调用。

美团的开放平台包含商家业务接口及面向个人的部分 Skill。个人开发者可关注跑腿、排队和酒旅等场景；外卖点餐、团购购买、大众点评评价等通用买家接口尚未确认。[Skill 广场](https://skills.meituan.com/plaza)列出的能力与 MCP 商家接口需要分别判断。

## 地图、充电与复杂出行

高德地图支持地点检索、地理编码和路线规划等服务。个人开发者可按开放平台要求申请 Web 服务 Key，再配置官方 MCP。调用额度、费用以控制台为准。

新电途于 2025 年 5 月 14 日发布充电站查询 MCP，首先通过阿里云百炼提供服务。它是专业聚合数据源，但是否能返回实时单价、分时电价和空闲数量，以及是否能脱离百炼直接接入通用客户端，仍需实测。

[四维图新充电站 API](https://lbs.navinfo.com/docs/webapi/chargingstation.html)也是值得研究的补充，个人准入、费用及实际价格数据覆盖率尚未确认。

一种实用组合是让 AI 用高德查询商家、计算候选路线，用充电平台补充价格和运营状态，再通过 Apple 地图导航。判断充电站是否顺路，应比较经该站的实际行驶时间与原路线时间，而非仅比较直线距离。对于导航链接，优先传递完整地址并核对目的地。

滴滴官方 MCP 分为 Beta、Pro 和 Pro+：Beta 面向普通用户并提供跳转呼叫链接；Pro 面向独立开发者，支持更多订单操作；Pro+ 面向企业。不能把企业版权限直接视为个人权限。

## 物流与航旅

快递100提供物流轨迹、费用与时效查询等接口；寄件和账户权限、费用需要按具体产品核实。

飞常准明确支持普通用户登录，提供航班动态、票价比较、个人行程及经确认后的机票订单创建能力。携程的 Agent 授权接口也值得关注，但完整权限尚未核实。12306 存在第三方 MCP 实现，不应将其视为官方消费者 API。

## 综合购物：仍然存在缺口

| 平台 | 面向个人的开放情况 |
| --- | --- |
| 淘宝 / 天猫 | 推广及商家 API 不等于买家接口；曾有个人 MCP，当前恢复情况未确认 |
| 京东、拼多多、1688 | 有联盟或商业开放平台，完整个人购物接口未确认 |
| 肯德基中国 | 有社区 H5 接口封装，未确认官方个人 MCP |
| 沃尔玛中国、山姆会员店 | 未发现通用个人购物 MCP |
| 闲鱼、盒马、星巴克中国 | 未确认官方个人 Agent 接口 |

对于这些服务，优先尝试官方接口；其次使用功能完整的网页版及 Playwright。原生 App 的 Accessibility Tree 转 HTML 是一种备选思路，但其可行性取决于应用暴露的控件结构，不能保证可用。

## 接入原则

优先级为：官方 MCP → 官方 API → 网页 DOM 自动化 → 原生应用界面自动化。Skill 可以封装其中任意一种能力，但本身不代表获得了新的数据权限。

个人助手应以最小权限接入服务，先验证只读查询，再测试需要授权的写入操作。下单、付款、叫车等具有现实后果的操作应保留用户确认；Token 不应提交到公开代码仓库。

## 参考与持续追踪

- [麦当劳中国官方 MCP 文档](https://github.com/M-China/mcd-mcp-server)
- [美团技术服务合作中心](https://developer.meituan.com/)
- [朗新新电途 MCP 发布公告](https://www.longshine.com/newsInfo/1022)
- [MCP 开放观察](https://mcpcoverage.com/)（第三方状态跟踪）
- [Awesome China MCP](https://github.com/zackchewa/awesome-china-mcp)（社区索引）

开放状态会随平台政策、授权范围和版本变化。本文没有进行实际账号授权、下单或付费测试，不应作为接口可用性的保证。
