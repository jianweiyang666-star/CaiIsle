# 才屿（CaiIsle）

一款纯原生 **macOS** 极简刘海栏 AI 助手状态岛，架构与 `ZhiIsle` 一致：**默认常驻 4 态极简银白 Mac 笔记本 Logo + 同款菜单栏矢量图标**，点击笔记本或状态切换时原位召唤 **小才** 人物彩蛋，无缝融入 Mac 刘海与屏幕顶部边缘。

> 🎨 当前仓库已完成 4 态 **Mac 笔记本 Logo**、菜单栏矢量图标及 `ZhiIsle` 同款底层底座，等待接入 **小才** 专属定制人物立绘与 7 组动效精灵图（`Sources/AITrafficLightApp/Resources/caiyu_*.png`）。

## ✨ 核心特性

- **4 态极简 Mac 笔记本 Logo**：`待机`（息屏静置）· `运行`（亮屏码流微光）· `暂停`（微颤暂停屏 + 珊瑚红心跳点）· `完工`（翠绿对勾流光 + 双色星芒），搭配高分模板菜单栏 Mac 笔记本图标。
- **点击召唤人物彩蛋**：点击刘海栏或展开面板中的 Mac 笔记本即可原位召唤小才 7 组 4 帧互动小剧场（独立仓库，不混入 6 动效切换器）。
- **全平台 AI Agent 状态监控**：支持 Antigravity、Codex、Claude Code、WorkBuddy、Cursor、千问办公、OpenCode、Cline / Roo，红/黄/绿三色红绿灯实时同步，按各模型公司官方 Logo 配色展示今日 Token 用量与预算提醒。
- **极致省电低 CPU 架构**：内置无锁高速 ASCII ISO-8601 解析、Codex/Claude 解析结果缓存、自适应分级帧率与异步 `Canvas` 渲染。
- **多端联动**：支持手机/手表推送（Bark / 钉钉 / 飞书 / 企微 / ActivitySmith / PushWard / ntfy / Webhook）与 ESP32 桌面副屏远程审批。

## 🛠 本地编译与运行

需要 macOS 14.0+ 与 Swift 5.9+（Xcode 或 Command Line Tools）：

```bash
./scripts/build_app.sh
open build/CaiIsle.app
```
