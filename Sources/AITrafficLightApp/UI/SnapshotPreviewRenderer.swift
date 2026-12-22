import AITrafficLightCore
import AppKit
import SwiftUI

@MainActor
enum SnapshotPreviewRenderer {
    static func renderAll(to outputDir: URL) throws {
        try FileManager.default.createDirectory(at: outputDir, withIntermediateDirectories: true)

        try savePNG(
            view: logoStatesMatrixView,
            to: outputDir.appendingPathComponent("01_macbook_4_states.png")
        )
        try savePNG(
            view: caiyuEasterEggMatrixView,
            to: outputDir.appendingPathComponent("02_caiyu_easter_egg.png")
        )
        try savePNG(
            view: notchCompactShowcaseView,
            to: outputDir.appendingPathComponent("03_notch_compact_macbook.png")
        )
        try savePNG(
            view: expandedIslandPreview(mood: .working, isNotch: true, forceEasterEgg: false),
            to: outputDir.appendingPathComponent("04_expanded_macbook_working.png")
        )
        try savePNG(
            view: expandedIslandPreview(mood: .attention, isNotch: true, forceEasterEgg: false),
            to: outputDir.appendingPathComponent("05_expanded_macbook_attention.png")
        )
        try savePNG(
            view: expandedIslandPreview(mood: .done, isNotch: false, forceEasterEgg: false),
            to: outputDir.appendingPathComponent("06_expanded_macbook_done.png")
        )
        try savePNG(
            view: expandedIslandPreview(mood: .working, isNotch: true, forceEasterEgg: true, pokeCount: 3),
            to: outputDir.appendingPathComponent("07_expanded_caiyu_summoned.png")
        )
        try savePNG(
            view: caiyuAllActionsShowcaseView,
            to: outputDir.appendingPathComponent("08_caiyu_7_actions.png")
        )
    }

    private static var logoStatesMatrixView: some View {
        let moods: [(IslandMood, String)] = [
            (.idle, "待机 · 息屏静置"),
            (.working, "运行 · 亮屏码流微光"),
            (.attention, "暂停 · 微颤红点提示"),
            (.done, "完工 · 翠绿对勾星芒")
        ]
        return VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text("才屿 CaiIsle · 日常 4 态 Mac 笔记本 Logo")
                    .font(.system(size: 19, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("平时由一台极简银白 Mac 笔记本安静传达 AI 状态，点击召唤小才人物彩蛋")
                    .font(.system(size: 11.5))
                    .foregroundStyle(.white.opacity(0.60))
            }

            HStack(spacing: 14) {
                ForEach(moods, id: \.0) { mood, caption in
                    VStack(spacing: 8) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color(white: 0.07))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .strokeBorder(Color.white.opacity(0.12), lineWidth: 0.7)
                                )
                            CompanionRendererView(theme: .caiyu, mood: mood, size: 64, staticTime: 1.45, forceEasterEgg: false)
                        }
                        .frame(width: 122, height: 92)

                        HStack(spacing: 5) {
                            Circle().fill(mood.accentColor).frame(width: 6.5, height: 6.5)
                            Text(caption)
                                .font(.system(size: 10.5, weight: .medium, design: .rounded))
                                .foregroundStyle(.white.opacity(0.84))
                        }
                    }
                }
            }
        }
        .padding(26)
        .background(Color(white: 0.09))
        .preferredColorScheme(.dark)
    }

    private static var caiyuEasterEggMatrixView: some View {
        let moods: [(IslandMood, String)] = [
            (.idle, "待机彩蛋 · 打盹惊醒"),
            (.working, "运行彩蛋 · 丝滑发版"),
            (.attention, "暂停彩蛋 · 托腮亮灯"),
            (.done, "完工彩蛋 · 慢品咖啡")
        ]
        return VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text("小才彩蛋 · 点击笔记本召唤 / 偶发框内露脸")
                    .font(.system(size: 19, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("点一下 Mac 笔记本即可原地召唤小才互动；日常也会偶尔在左框悄悄客串几秒，绝不往下掉出刘海")
                    .font(.system(size: 11.5))
                    .foregroundStyle(.white.opacity(0.60))
            }

            HStack(spacing: 14) {
                ForEach(moods, id: \.0) { mood, caption in
                    VStack(spacing: 8) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color(white: 0.07))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .strokeBorder(Color.white.opacity(0.12), lineWidth: 0.7)
                                )
                            CompanionRendererView(theme: .caiyu, mood: mood, size: 64, staticTime: 1.15, forceEasterEgg: true)
                        }
                        .frame(width: 122, height: 92)

                        Text(caption)
                            .font(.system(size: 10.5, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.82))
                    }
                }
            }
        }
        .padding(26)
        .background(Color(white: 0.09))
        .preferredColorScheme(.dark)
    }

    private static var caiyuAllActionsShowcaseView: some View {
        let actions: [(Int, String)] = [
            (1, "慢品咖啡"),
            (2, "托腮亮灯"),
            (3, "丝滑发版"),
            (4, "专注敲码"),
            (5, "耳机听歌"),
            (6, "伸大懒腰"),
            (7, "打盹惊醒")
        ]
        return VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text("才屿 CaiIsle · 小才 7 组 4 帧专属动效全景")
                    .font(.system(size: 19, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("点击顶部 Mac 笔记本按序轮播 7 组原位 4 帧小剧场；日常状态自动按空闲 / 进行中 / 待处理 / 已完成智能切换")
                    .font(.system(size: 11.5))
                    .foregroundStyle(.white.opacity(0.60))
            }

            HStack(spacing: 11) {
                ForEach(actions, id: \.0) { slot, caption in
                    VStack(spacing: 8) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(Color(white: 0.07))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .strokeBorder(Color.white.opacity(0.12), lineWidth: 0.7)
                                )
                            CompanionRendererView(
                                theme: .caiyu,
                                mood: .working,
                                size: 62,
                                pokeNonce: slot,
                                staticTime: 1.25,
                                forceEasterEgg: true
                            )
                        }
                        .frame(width: 96, height: 86)

                        Text(caption)
                            .font(.system(size: 10.5, weight: .medium, design: .rounded))
                            .foregroundStyle(.white.opacity(0.86))
                    }
                }
            }
        }
        .padding(24)
        .background(Color(white: 0.09))
        .preferredColorScheme(.dark)
    }

    private static var notchCompactShowcaseView: some View {
        let rows: [(String, IslandMood, Bool, Double)] = [
            ("待机 · 极简息屏 Mac 笔记本（零干扰）", .idle, false, 1.4),
            ("运行 · 暖琥珀亮屏代码条 Mac 笔记本", .working, false, 1.4),
            ("暂停 · 微颤暂停屏 + 珊瑚红提示点", .attention, false, 0.16),
            ("完工 · 翠绿对勾流光 + 柔金星芒", .done, false, 1.4),
            ("彩蛋 · 小才在刘海左框原位露脸客串", .working, true, 1.25)
        ]

        return VStack(alignment: .leading, spacing: 14) {
            Text("才屿刘海栏常驻态 · 4 态 Mac 笔记本 Logo")
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                notchCompactRow(label: row.0, mood: row.1, easterEgg: row.2, time: row.3)
            }
        }
        .padding(22)
        .background(Color(white: 0.10))
        .preferredColorScheme(.dark)
    }

    private static func notchCompactRow(label: String, mood: IslandMood, easterEgg: Bool, time: Double) -> some View {
        let coord = MonitorCoordinator()
        coord.theme = .caiyu
        coord.hasNotchScreen = true
        coord.dockMode = .notch
        coord.notchPhysicalWidth = 176
        coord.notchHeight = 32
        coord.previewMoodOverride = mood
        coord.isDrawerOpen = false

        let size = IslandMetrics.compactIslandSize(for: coord)

        return VStack(alignment: .leading, spacing: 5) {
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(.white.opacity(0.76))

            ZStack(alignment: .top) {
                LinearGradient(
                    colors: [Color(red: 0.56, green: 0.78, blue: 0.88), Color(red: 0.72, green: 0.86, blue: 0.94)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .frame(width: 540, height: 50)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                DynamicIslandView(
                    coordinator: coord,
                    onTapExpand: { _ in },
                    onHoverChanged: { _ in },
                    onCycleDockMode: {},
                    onResetPosition: {},
                    onClose: {},
                    staticTime: time,
                    forceEasterEgg: easterEgg
                )
                .frame(width: size.width, height: size.height + 6, alignment: .top)
            }
            .frame(width: 540, height: 50, alignment: .top)
        }
    }

    private static func expandedIslandPreview(
        mood: IslandMood,
        isNotch: Bool,
        forceEasterEgg: Bool,
        pokeCount: Int = 0,
        openUsagePopover: Bool = false
    ) -> some View {
        let coord = MonitorCoordinator()
        coord.theme = .caiyu
        coord.hasNotchScreen = isNotch
        coord.dockMode = isNotch ? .notch : .topIsland
        coord.notchPhysicalWidth = 176
        coord.notchHeight = 32
        coord.previewMoodOverride = mood
        coord.isDrawerOpen = true
        coord.setPreviewUsageSnapshot(
            UsageSnapshot(
                updatedAt: Date(),
                todayTotalTokens: 12_400_000,
                todayInputTokens: 3_120_000,
                todayOutputTokens: 680_000,
                todayCacheTokens: 8_600_000,
                todayEstimatedCostUSD: 3.42,
                byApp: [
                    PlatformUsageSummary(app: .antigravity, todayTokens: 5_800_000, todayInputTokens: 1_500_000, todayOutputTokens: 310_000, todayCacheTokens: 3_990_000, todayCostUSD: 1.45, sessionCount: 4),
                    PlatformUsageSummary(app: .claude, todayTokens: 4_100_000, todayInputTokens: 980_000, todayOutputTokens: 220_000, todayCacheTokens: 2_900_000, todayCostUSD: 1.28, sessionCount: 3),
                    PlatformUsageSummary(app: .codex, todayTokens: 2_500_000, todayInputTokens: 640_000, todayOutputTokens: 150_000, todayCacheTokens: 1_710_000, todayCostUSD: 0.69, sessionCount: 2)
                ],
                contextByTaskKey: [:],
                codexRateLimits: nil
            )
        )
        if openUsagePopover {
            coord.isUsagePopoverOpen = true
        }
        if forceEasterEgg && pokeCount > 0 {
            for _ in 0..<pokeCount {
                coord.pokeCompanion()
            }
        }

        let size = IslandMetrics.expandedIslandSize(for: coord)
        return ZStack(alignment: .top) {
            LinearGradient(
                colors: [
                    Color(red: 0.16, green: 0.24, blue: 0.44),
                    Color(red: 0.34, green: 0.20, blue: 0.38),
                    Color(red: 0.14, green: 0.28, blue: 0.40)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            DynamicIslandView(
                coordinator: coord,
                onTapExpand: { _ in },
                onHoverChanged: { _ in },
                onCycleDockMode: {},
                onResetPosition: {},
                onClose: {},
                staticTime: 1.45,
                forceEasterEgg: forceEasterEgg
            )
            .frame(width: size.width + 36, height: size.height + 32, alignment: .top)
        }
        .frame(width: size.width + 76, height: size.height + 64, alignment: .top)
        .preferredColorScheme(.dark)
    }

    private static func savePNG<V: View>(view: V, to url: URL) throws {
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2.0
        guard let cgImage = renderer.cgImage else {
            throw NSError(domain: "SnapshotPreviewRenderer", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to render CGImage"])
        }
        let rep = NSBitmapImageRep(cgImage: cgImage)
        guard let data = rep.representation(using: .png, properties: [:]) else {
            throw NSError(domain: "SnapshotPreviewRenderer", code: 2, userInfo: [NSLocalizedDescriptionKey: "Failed to encode PNG"])
        }
        try data.write(to: url, options: .atomic)
    }
}
