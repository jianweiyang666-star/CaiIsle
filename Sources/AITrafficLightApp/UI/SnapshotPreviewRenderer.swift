import AITrafficLightCore
import AppKit
import SwiftUI

@MainActor
enum SnapshotPreviewRenderer {
    static func renderAll(to outputDir: URL) throws {
        try FileManager.default.createDirectory(at: outputDir, withIntermediateDirectories: true)

        try savePNG(
            view: caiyuPortrait4StatesView,
            to: outputDir.appendingPathComponent("01_caiyu_4_states.png")
        )
        try savePNG(
            view: teaStatesMatrixView,
            to: outputDir.appendingPathComponent("02_tea_4_states.png")
        )
        try savePNG(
            view: notchCompactShowcaseView,
            to: outputDir.appendingPathComponent("03_notch_compact_portrait_and_tea.png")
        )
        try savePNG(
            view: expandedIslandPreview(mood: .working, isNotch: true, displayMode: .portrait, forceEasterEgg: false),
            to: outputDir.appendingPathComponent("04_expanded_portrait_working.png")
        )
        try savePNG(
            view: expandedIslandPreview(mood: .attention, isNotch: true, displayMode: .portrait, forceEasterEgg: false),
            to: outputDir.appendingPathComponent("05_expanded_portrait_attention.png")
        )
        try savePNG(
            view: expandedIslandPreview(mood: .working, isNotch: true, displayMode: .portrait, forceEasterEgg: true, pokeCount: 3),
            to: outputDir.appendingPathComponent("06_expanded_portrait_bughunt.png")
        )
        try savePNG(
            view: expandedIslandPreview(mood: .done, isNotch: false, displayMode: .portrait, forceEasterEgg: false),
            to: outputDir.appendingPathComponent("07_expanded_portrait_done.png")
        )
        try savePNG(
            view: expandedIslandPreview(mood: .working, isNotch: true, displayMode: .portrait, forceEasterEgg: false, openMoreMenu: true),
            to: outputDir.appendingPathComponent("08_expanded_more_menu.png")
        )
        try savePNG(
            view: caiyuAllActionsShowcaseView,
            to: outputDir.appendingPathComponent("09_caiyu_7_actions.png")
        )
        try savePNG(
            view: expandedIslandPreview(mood: .working, isNotch: true, displayMode: .teaCup, forceEasterEgg: false),
            to: outputDir.appendingPathComponent("10_expanded_teacup_optional.png")
        )
        try savePNG(
            view: expandedIslandPreview(mood: .working, isNotch: true, displayMode: .portrait, forceEasterEgg: false, openPushDingTalk: true),
            to: outputDir.appendingPathComponent("11_expanded_push_dingtalk.png")
        )
        try savePNG(
            view: expandedIslandPreview(mood: .working, isNotch: false, displayMode: .portrait, forceEasterEgg: false, dockOverride: .floating, openMoreMenu: true),
            to: outputDir.appendingPathComponent("12_expanded_more_menu_floating.png")
        )
    }

    private static var caiyuPortrait4StatesView: some View {
        let moods: [(IslandMood, String)] = [
            (.idle, "打盹 · 枕头轻呼 zZz"),
            (.working, "干活 · 开心敲 MacBook"),
            (.attention, "等你 · 举 ! 牌 + 珊瑚脉冲"),
            (.done, "完工 · 捧奶茶比耶 + 星芒")
        ]
        return VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text("才屿 CaiIsle · 默认高调常驻 4 态小才人像")
                    .font(.system(size: 19, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("打开即常驻小才 Q 版手绘形象，4 态状态一目了然；点一下小才即可轮播 7 套 4 帧专属小剧场")
                    .font(.system(size: 11.5))
                    .foregroundStyle(.white.opacity(0.62))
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
                            CompanionRendererView(
                                theme: .caiyu,
                                mood: mood,
                                size: 64,
                                displayMode: .portrait,
                                staticTime: mood == .attention ? 0.42 : 1.45,
                                forceEasterEgg: false
                            )
                        }
                        .frame(width: 126, height: 94)

                        HStack(spacing: 5) {
                            Circle().fill(mood.accentColor).frame(width: 6.5, height: 6.5)
                            Text(caption)
                                .font(.system(size: 10.5, weight: .medium, design: .rounded))
                                .foregroundStyle(.white.opacity(0.86))
                        }
                    }
                }
            }
        }
        .padding(26)
        .background(Color(white: 0.09))
        .preferredColorScheme(.dark)
    }

    private static var teaStatesMatrixView: some View {
        let moods: [(IslandMood, String)] = [
            (.idle, "静置 · 灰棕小花杯"),
            (.working, "泡茶 · 焦糖爱心热气"),
            (.attention, "停泡 · 草莓红点脉冲"),
            (.done, "满杯 · 抹茶嫩叶星芒")
        ]
        return VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text("可选「低调奶茶模式」· 4 态手绘贴纸奶茶杯")
                    .font(.system(size: 19, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("右上角 ··· 或菜单栏可随时一键切换低调奶茶杯；点击杯子依旧可以原地召唤小才彩蛋")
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
                            CompanionRendererView(
                                theme: .caiyu,
                                mood: mood,
                                size: 64,
                                displayMode: .teaCup,
                                staticTime: 1.45,
                                forceEasterEgg: false
                            )
                        }
                        .frame(width: 126, height: 94)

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

    private static var caiyuAllActionsShowcaseView: some View {
        let actions: [(Int, String)] = [
            (1, "慢品奶茶"),
            (2, "托腮亮灯"),
            (3, "放大抓Bug"),
            (4, "专注测码"),
            (5, "耳机听歌"),
            (6, "伸大懒腰"),
            (7, "打盹惊醒")
        ]
        return VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text("才屿 CaiIsle · 小才 7 组 4 帧专属动效全景")
                    .font(.system(size: 19, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("点一下小才按序轮播 7 组原位 4 帧小剧场；日常每 30 秒也会自动表演一小段状态彩蛋")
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
                                displayMode: .portrait,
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
        let rows: [(String, IslandMood, CompanionDisplayMode, Bool, Double)] = [
            ("默认 · 空闲（打盹）— 小才抱枕头安心小憩", .idle, .portrait, false, 1.4),
            ("默认 · 进行中（干活）— 小才开心敲 MacBook", .working, .portrait, false, 1.4),
            ("默认 · 待处理（等你）— 小才举 ! 牌 + 珊瑚红脉冲", .attention, .portrait, false, 0.36),
            ("默认 · 已完成（完工）— 小才捧奶茶比耶 + 星芒", .done, .portrait, false, 1.4),
            ("可选 · 低调奶茶模式（泡茶）— 随时可一键切回手绘奶茶杯", .working, .teaCup, false, 1.4)
        ]

        return VStack(alignment: .leading, spacing: 14) {
            Text("刘海栏常驻态 · 默认高调小才人像（4 态）+ 可选低调奶茶杯")
                .font(.system(size: 17, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                notchCompactRow(label: row.0, mood: row.1, displayMode: row.2, easterEgg: row.3, time: row.4)
            }
        }
        .padding(22)
        .background(Color(white: 0.10))
        .preferredColorScheme(.dark)
    }

    private static func notchCompactRow(
        label: String,
        mood: IslandMood,
        displayMode: CompanionDisplayMode,
        easterEgg: Bool,
        time: Double
    ) -> some View {
        let coord = MonitorCoordinator()
        coord.theme = .caiyu
        coord.displayMode = displayMode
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
        displayMode: CompanionDisplayMode,
        forceEasterEgg: Bool,
        pokeCount: Int = 0,
        dockOverride: DockMode? = nil,
        openUsagePopover: Bool = false,
        openMoreMenu: Bool = false,
        openPushDingTalk: Bool = false
    ) -> some View {
        let coord = MonitorCoordinator()
        coord.theme = .caiyu
        coord.displayMode = displayMode
        coord.hasNotchScreen = isNotch
        coord.dockMode = dockOverride ?? (isNotch ? .notch : .topIsland)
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
        if openMoreMenu {
            coord.isAccessibilityTrusted = false
            coord.isMoreMenuOpen = true
        }
        if openPushDingTalk {
            coord.setPreviewPushConfig(RemotePushConfig(enabled: true, channel: .dingtalk, endpointURL: "https://oapi.dingtalk.com/robot/send?access_token=demo", secret: "SECdemo"))
            coord.isPushSettingsOpen = true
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
                staticTime: mood == .attention ? 0.38 : 1.45,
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
