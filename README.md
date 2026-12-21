# 才屿（CaiIsle）

一款纯原生 **macOS** 极简刘海栏 AI 助手状态岛，基于最新省电低占用底座打造，支持 **高调人像常驻 + 7 组 4 帧专属手绘小剧场 + 可选低调图标模式**，无缝融入 Mac 刘海与屏幕顶部边缘。

> 🎨 当前仓库已完成独立底座初始化与编译验证，正在接入 **才屿** 专属定制人物与动效精灵图（`Sources/AITrafficLightApp/Resources/caiyu_*.png`）。

## ✨ 核心特性

- **高调人像常驻 & 7 组 4 帧互动小剧场**：刘海栏、展开面板与菜单栏均支持专属 4 态人物形象，点击人物按序轮播 7 套 4 帧手绘动作，同时在 `··· → 显示形象` 保留低调图标一键切换。
- **全平台 AI Agent 状态监控**：支持 Antigravity、Codex、Claude Code、WorkBuddy、Cursor、千问办公、OpenCode、Cline / Roo，红/黄/绿三色红绿灯实时同步，按各模型公司官方 Logo 配色展示今日 Token 用量与预算提醒。
- **极致省电低 CPU 架构**：内置无锁高速 ASCII ISO-8601 解析、Codex/Claude 解析结果缓存、自适应分级帧率与异步 `Canvas` 渲染。
- **多端联动**：支持手机/手表推送（Bark / 钉钉 / 飞书 / 企微 / ActivitySmith / PushWard / ntfy / Webhook）与 ESP32 桌面副屏。

## 🛠 本地编译与运行

需要 macOS 14.0+ 与 Swift 5.9+（Xcode 或 Command Line Tools）：

```bash
./scripts/build_app.sh
open build/CaiIsle.app
```
