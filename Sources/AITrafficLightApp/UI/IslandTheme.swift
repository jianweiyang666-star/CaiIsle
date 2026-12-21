import AITrafficLightCore
import SwiftUI

public enum IslandMood: String, CaseIterable, Sendable {
    case idle
    case working
    case done
    case attention

    public static func resolve(red: Int, yellow: Int, green: Int) -> IslandMood {
        if red > 0 { return .attention }
        if yellow > 0 { return .working }
        if green > 0 { return .done }
        return .idle
    }

    public var displayName: String {
        switch self {
        case .idle: return "空闲"
        case .working: return "进行中"
        case .done: return "已完成"
        case .attention: return "待处理"
        }
    }

    public var accentColor: Color {
        switch self {
        case .idle: return Color.white.opacity(0.55)
        case .working: return Color(red: 0.96, green: 0.74, blue: 0.28)
        case .done: return Color(red: 0.24, green: 0.84, blue: 0.54)
        case .attention: return Color(red: 0.98, green: 0.38, blue: 0.38)
        }
    }

    public var ambientGlow: Color {
        switch self {
        case .idle: return Color.white.opacity(0.06)
        case .working: return Color(red: 0.96, green: 0.74, blue: 0.72).opacity(0.14)
        case .done: return Color(red: 0.24, green: 0.84, blue: 0.54).opacity(0.14)
        case .attention: return Color(red: 0.98, green: 0.38, blue: 0.38).opacity(0.16)
        }
    }
}

public enum CompanionDisplayMode: String, Codable, CaseIterable, Sendable {
    case portrait
    case teaCup

    public var label: String {
        switch self {
        case .portrait: return "高调人像"
        case .teaCup: return "低调奶茶"
        }
    }

    public var menuTitle: String {
        switch self {
        case .portrait: return "高调人像（常驻小才）"
        case .teaCup: return "低调奶茶（点杯召唤）"
        }
    }
}

public enum IslandTheme: String, Codable, CaseIterable, Identifiable, Sendable {
    case caiyu

    public var id: String { rawValue }

    public var displayName: String { "小才" }

    public var menuTitle: String { "小才" }

    public var symbolName: String { "sparkles" }

    public var chipAccent: Color {
        Color(red: 0.42, green: 0.74, blue: 0.98)
    }

    public func headline(
        mood: IslandMood,
        red: Int,
        yellow: Int,
        green: Int,
        displayMode: CompanionDisplayMode = .portrait
    ) -> String {
        switch displayMode {
        case .portrait:
            switch mood {
            case .attention:
                return red > 0 ? "等你拍板 · \(red) 条待确认" : "有对话等你确认"
            case .working:
                return yellow > 0 ? "认真干活 · \(yellow) 个进行中" : "专注干活中"
            case .done:
                return green > 0 ? "完工比耶 · \(green) 个待查看" : "任务已完工"
            case .idle:
                return "小才打盹守候中"
            }
        case .teaCup:
            switch mood {
            case .attention:
                return red > 0 ? "等你拍板 · \(red) 条待确认" : "有对话等你确认"
            case .working:
                return yellow > 0 ? "正在泡茶 · \(yellow) 个进行中" : "温润泡茶中"
            case .done:
                return green > 0 ? "这杯满杯啦 · \(green) 个待查看" : "任务已完成"
            case .idle:
                return "静置守候中"
            }
        }
    }

    public func subtitle(
        mood: IslandMood,
        red: Int,
        yellow: Int,
        green: Int,
        displayMode: CompanionDisplayMode = .portrait
    ) -> String {
        var parts: [String] = []
        if red > 0 { parts.append("\(red) 待处理") }
        if yellow > 0 { parts.append("\(yellow) 进行中") }
        if green > 0 { parts.append("\(green) 待查看") }
        if !parts.isEmpty {
            return parts.joined(separator: " · ")
        }
        return displayMode == .portrait
            ? "点一下小才，切换 7 套专属小动作"
            : "点一下奶茶杯，召唤小才彩蛋"
    }

    public func pokeMessage(count: Int) -> String {
        let pool = [
            "来口暖暖白桃奶茶，缓一下",
            "托腮灵光一闪，好主意亮灯啦",
            "放大镜就位，Bug 休想逃跑 ✓",
            "指尖飞舞，认真测用例中",
            "戴上耳机，听首甜歌松口气",
            "伸个大懒腰，元气满血复活",
            "差点打盹，拍拍脸继续盯！"
        ]
        let idx = max(0, count - 1) % pool.count
        return pool[idx]
    }
}
