import AppKit
import SwiftUI

struct MascotActionSprites {
    let run: [NSImage]
    let tea: [NSImage]
    let think: [NSImage]
    let bug: [NSImage]
    let code: [NSImage]
    let nap: [NSImage]
    let music: [NSImage]
    let stretch: [NSImage]
}

enum CompanionSpriteStore {
    static let caiyuSprites: [IslandMood: NSImage] = loadSet(prefix: "caiyu")
    static let caiyuCupSprites: [IslandMood: NSImage] = loadSet(prefix: "caiyu_cup")
    static let caiyuActions: MascotActionSprites = loadActionSet(prefix: "caiyu")

    static func avatarImage(for theme: IslandTheme = .caiyu) -> NSImage? {
        _ = theme
        return caiyuSprites[.done] ?? caiyuSprites[.working]
    }

    static func prewarmAll() {
        _ = caiyuSprites
        _ = caiyuCupSprites
        _ = caiyuActions
    }

    static func prewarmAvatars() {
        prewarmAll()
    }

    /// Clean, feet-anchored 120Hz crossfade sprite renderer.
    static func drawFluidSprite(
        ctx: inout GraphicsContext,
        sprite: NSImage,
        nextSprite: NSImage? = nil,
        blend: Double = 0,
        center: CGPoint,
        drawSide: CGFloat,
        scaleX: CGFloat = 1,
        scaleY: CGFloat = 1,
        tiltRad: Double = 0,
        flipX: CGFloat = 1,
        nextFlipX: CGFloat? = nil,
        echoOffset: CGPoint = .zero,
        echoOpacity: Double = 0
    ) {
        _ = echoOffset
        _ = echoOpacity
        let clampedBlend = min(max(blend, 0), 1)
        let shouldBlend = (nextSprite != nil && nextSprite !== sprite && clampedBlend > 0.01)
        let pivotY = drawSide * 0.42
        let drawRect = CGRect(x: -drawSide * 0.5, y: -drawSide * 0.5 - pivotY, width: drawSide, height: drawSide)

        let smoothB = clampedBlend * clampedBlend * (3.0 - 2.0 * clampedBlend)
        ctx.drawLayer { layerCtx in
            if shouldBlend {
                layerCtx.opacity = 1.0 - smoothB * 0.42
            }
            layerCtx.translateBy(x: center.x, y: center.y + pivotY)
            layerCtx.rotate(by: Angle(radians: tiltRad))
            layerCtx.scaleBy(x: scaleX * flipX, y: scaleY)
            let resolved = layerCtx.resolve(Image(nsImage: sprite))
            layerCtx.draw(resolved, in: drawRect)
        }

        if shouldBlend, let target = nextSprite {
            let targetFlip = nextFlipX ?? flipX
            ctx.drawLayer { nextCtx in
                nextCtx.opacity = smoothB
                nextCtx.translateBy(x: center.x, y: center.y + pivotY)
                nextCtx.rotate(by: Angle(radians: tiltRad))
                nextCtx.scaleBy(x: scaleX * targetFlip, y: scaleY)
                let resolvedNext = nextCtx.resolve(Image(nsImage: target))
                nextCtx.draw(resolvedNext, in: drawRect)
            }
        }
    }

    private static func loadActionSet(prefix: String) -> MascotActionSprites {
        let tea = (1...4).compactMap { loadImage(named: "\(prefix)_tea_\($0)") }
        let think = (1...4).compactMap { loadImage(named: "\(prefix)_think_\($0)") }
        let bug = (1...4).compactMap { loadImage(named: "\(prefix)_bug_\($0)") }
        let code = (1...4).compactMap { loadImage(named: "\(prefix)_code_\($0)") }
        let nap = (1...4).compactMap { loadImage(named: "\(prefix)_nap_\($0)") }
        let music = (1...4).compactMap { loadImage(named: "\(prefix)_music_\($0)") }
        let stretch = (1...4).compactMap { loadImage(named: "\(prefix)_stretch_\($0)") }
        return MascotActionSprites(
            run: [],
            tea: tea,
            think: think,
            bug: bug,
            code: code,
            nap: nap,
            music: music,
            stretch: stretch
        )
    }

    private static func loadSet(prefix: String) -> [IslandMood: NSImage] {
        var map: [IslandMood: NSImage] = [:]
        let names: [(IslandMood, String)] = [
            (.idle, "\(prefix)_idle"),
            (.working, "\(prefix)_working"),
            (.attention, "\(prefix)_attention"),
            (.done, "\(prefix)_done")
        ]
        for (mood, name) in names {
            if let img = loadImage(named: name) {
                map[mood] = img
            }
        }
        return map
    }

    private static func loadImage(named name: String) -> NSImage? {
        if let url = Bundle.main.url(forResource: name, withExtension: "png"),
           let img = NSImage(contentsOf: url) {
            return img
        }
        if let resourceURL = Bundle.main.resourceURL {
            for bundleName in ["CaiIsle_CaiIsle.bundle"] {
                let nested = resourceURL
                    .appendingPathComponent(bundleName, isDirectory: true)
                    .appendingPathComponent("\(name).png")
                if let img = NSImage(contentsOf: nested) {
                    return img
                }
            }
        }
        if let url = Bundle.module.url(forResource: name, withExtension: "png"),
           let img = NSImage(contentsOf: url) {
            return img
        }
        return nil
    }
}

/// Default high-profile 4-state hand-drawn CaiYu chibi portrait (with click & periodic 7-action mini-theater),
/// plus an optional low-key 4-state storybook sticker milk-tea cup mode (click cup to summon CaiYu).
struct CompanionRendererView: View {
    let theme: IslandTheme
    let mood: IslandMood
    let size: CGFloat
    var displayMode: CompanionDisplayMode = .portrait
    var stageWidth: CGFloat? = nil
    var isCompactStage: Bool = false
    var allowExcursionHandoff: Bool = false
    var pokeNonce: Int = 0
    var sharedLastPokeTime: TimeInterval? = nil
    var sharedLastMoodCameoTime: TimeInterval? = nil
    var sharedLastDoneEnteredTime: TimeInterval? = nil
    var isPaused: Bool = false
    var timelineInterval: TimeInterval? = nil
    var useCustomTimelineInterval: Bool = false
    var staticTime: Double? = nil
    var forceEasterEgg: Bool = false

    @State private var localLastPokeTime: TimeInterval = -100
    @State private var localLastMoodCameoTime: TimeInterval = -100
    @State private var localLastDoneEnteredTime: TimeInterval = -100

    private static let pokeCameoDuration: Double = 4.2
    private static let moodCameoDuration: Double = 3.8
    private static let autoCameoCycle: Double = 48.0
    private static let autoCameoWindow: Double = 5.5
    private static let portraitAutoActionCycle: Double = 30.0
    private static let portraitAutoActionWindow: Double = 5.2

    var body: some View {
        let effectiveWidth = stageWidth ?? size
        Group {
            if let staticTime {
                canvasView(
                    time: staticTime,
                    pokeAge: forceEasterEgg ? 0.8 : 99,
                    moodCameoAge: 99,
                    doneAge: mood == .done ? 0.52 : 99
                )
            } else {
                let resolvedInterval = useCustomTimelineInterval
                    ? timelineInterval
                    : (mood == .idle ? 0.033 : nil)
                TimelineView(.animation(minimumInterval: resolvedInterval, paused: isPaused)) { timeline in
                    let now = timeline.date.timeIntervalSinceReferenceDate
                    let pokeOrigin = sharedLastPokeTime ?? localLastPokeTime
                    let moodOrigin = sharedLastMoodCameoTime ?? localLastMoodCameoTime
                    let doneOrigin = sharedLastDoneEnteredTime ?? localLastDoneEnteredTime
                    canvasView(
                        time: now,
                        pokeAge: now - pokeOrigin,
                        moodCameoAge: now - moodOrigin,
                        doneAge: now - doneOrigin
                    )
                }
            }
        }
        .frame(width: effectiveWidth, height: size)
        .onChange(of: pokeNonce) { _, _ in
            if sharedLastPokeTime == nil {
                localLastPokeTime = Date().timeIntervalSinceReferenceDate
            }
        }
        .onChange(of: mood) { oldMood, newMood in
            if oldMood != newMood {
                let now = Date().timeIntervalSinceReferenceDate
                if sharedLastMoodCameoTime == nil && isCompactStage && (newMood == .attention || newMood == .done) {
                    localLastMoodCameoTime = now
                }
                if sharedLastDoneEnteredTime == nil && newMood == .done {
                    localLastDoneEnteredTime = now
                }
            }
        }
    }

    private enum CameoAction {
        case moodPose
        case teaSip
        case thinking
        case bugHunt
        case coding
        case napStartle
        case musicVibe
        case stretchRefresh
    }

    private struct CameoState {
        let alpha: Double
        let entryProgress: Double
        let exitProgress: Double
        let localProgress: Double
        let isClickSummoned: Bool
        let action: CameoAction
    }

    private static func smoothstep(_ t: Double) -> Double {
        let x = min(1, max(0, t))
        return x * x * (3.0 - 2.0 * x)
    }

    /// Restrained Apple-like underdamped spring curve (`0 -> ~1.06 -> 1.0`) for tactile cameo pop-in.
    private static func springEntryScale(_ progress: Double) -> CGFloat {
        let p = min(1, max(0, progress))
        if p >= 1 { return 1.0 }
        let damped = 1.0 - exp(-6.8 * p) * cos(p * 8.4)
        return CGFloat(0.74 + 0.26 * damped)
    }

    private func evaluateCameo(time: Double, pokeAge: Double, moodCameoAge: Double, w: CGFloat, s: CGFloat) -> CameoState {
        func buildState(
            age: Double,
            duration: Double,
            fadeIn: Double,
            fadeOut: Double,
            isClick: Bool,
            action: CameoAction
        ) -> CameoState? {
            guard age >= 0 && age < duration else { return nil }
            let entry = min(1.0, age / max(0.01, fadeIn))
            let exit = age > (duration - fadeOut)
                ? min(1.0, max(0.0, (age - (duration - fadeOut)) / max(0.01, fadeOut)))
                : 0.0
            let alpha: Double
            if age < fadeIn {
                alpha = Self.smoothstep(entry)
            } else if exit > 0 {
                alpha = 1.0 - Self.smoothstep(exit)
            } else {
                alpha = 1.0
            }
            guard alpha > 0.008 else { return nil }
            return CameoState(
                alpha: alpha,
                entryProgress: entry,
                exitProgress: exit,
                localProgress: min(1, max(0, age / duration)),
                isClickSummoned: isClick,
                action: action
            )
        }

        if forceEasterEgg {
            let action: CameoAction
            let progress: Double
            if isCompactStage && mood == .working {
                action = .bugHunt
                progress = 0.62
            } else if !isCompactStage && pokeNonce > 0 {
                let slot = ((pokeNonce - 1) % 7) + 1
                switch slot {
                case 1: (action, progress) = (.teaSip, 0.56)
                case 2: (action, progress) = (.thinking, 0.62)
                case 3: (action, progress) = (.bugHunt, 0.62)
                case 4: (action, progress) = (.coding, 0.62)
                case 5: (action, progress) = (.musicVibe, 0.58)
                case 6: (action, progress) = (.stretchRefresh, 0.36)
                default: (action, progress) = (.napStartle, 0.84)
                }
            } else {
                switch mood {
                case .idle: (action, progress) = (.napStartle, 0.62)
                case .working: (action, progress) = (.bugHunt, 0.62)
                case .attention: (action, progress) = (.thinking, 0.62)
                case .done: (action, progress) = (.teaSip, 0.56)
                }
            }
            return CameoState(
                alpha: 1.0,
                entryProgress: 1.0,
                exitProgress: 0.0,
                localProgress: progress,
                isClickSummoned: !isCompactStage,
                action: action
            )
        }

        // 1. User click-to-summon Easter Egg cycles cleanly through all 7 animated 4-frame stories:
        //    1: Milk Tea Sip | 2: Thinking Lightbulb | 3: QA Bug Hunt | 4: Focused Coding
        //    5: Headphones Music | 6: Big Stretch | 7: Drowsy Nap & Startle
        let clickSlot = pokeNonce <= 1 ? 1 : (((pokeNonce - 1) % 7) + 1)
        let clickAction: CameoAction = switch clickSlot {
        case 1: .teaSip
        case 2: .thinking
        case 3: .bugHunt
        case 4: .coding
        case 5: .musicVibe
        case 6: .stretchRefresh
        default: .napStartle
        }
        if let pokeState = buildState(
            age: pokeAge,
            duration: Self.pokeCameoDuration,
            fadeIn: 0.30,
            fadeOut: 0.46,
            isClick: true,
            action: clickAction
        ) {
            return pokeState
        }

        // 2. Status-change brief greeting cameo (only in low-key teaCup mode so CaiYu pops out of the cup;
        //    in portrait mode CaiYu is already visible with dedicated alert/celebration portraits!)
        if displayMode == .teaCup && isCompactStage {
            let moodGreetingAction: CameoAction = switch mood {
            case .attention: .thinking
            case .done: .teaSip
            case .working: .bugHunt
            case .idle: .napStartle
            }
            if let moodState = buildState(
                age: moodCameoAge,
                duration: Self.moodCameoDuration,
                fadeIn: 0.32,
                fadeOut: 0.48,
                isClick: false,
                action: moodGreetingAction
            ) {
                return moodState
            }
        }

        // 3. Occasional automatic mini-theater
        //    - Portrait mode: every 30s during idle/working/done (never overrides urgent red `!` paddle during attention)
        //    - TeaCup mode: every 48s inside the compact left notch wing
        let allowAutoTheater = (displayMode == .portrait && mood != .attention) || (displayMode == .teaCup && isCompactStage)
        if allowAutoTheater {
            let cycle = displayMode == .portrait ? Self.portraitAutoActionCycle : Self.autoCameoCycle
            let win = displayMode == .portrait ? Self.portraitAutoActionWindow : Self.autoCameoWindow
            let mod = time.truncatingRemainder(dividingBy: cycle)
            let c = mod < 0 ? mod + cycle : mod
            let start = cycle - win
            if c >= start {
                let age = c - start
                let cycleIdx = abs(Int(floor(time / cycle)))
                let autoAction: CameoAction = switch mood {
                case .attention:
                    .thinking
                case .working:
                    switch cycleIdx % 3 {
                    case 0: .bugHunt
                    case 1: .coding
                    default: .thinking
                    }
                case .idle:
                    switch cycleIdx % 4 {
                    case 0: .napStartle
                    case 1: .musicVibe
                    case 2: .stretchRefresh
                    default: .teaSip
                    }
                case .done:
                    switch cycleIdx % 4 {
                    case 0: .teaSip
                    case 1: .stretchRefresh
                    case 2: .musicVibe
                    default: .teaSip
                    }
                }
                if let autoState = buildState(
                    age: age,
                    duration: win,
                    fadeIn: 0.38,
                    fadeOut: 0.48,
                    isClick: false,
                    action: autoAction
                ) {
                    return autoState
                }
            }
        }

        return CameoState(
            alpha: 0,
            entryProgress: 0,
            exitProgress: 0,
            localProgress: 0,
            isClickSummoned: false,
            action: .moodPose
        )
    }

    private func canvasView(time: Double, pokeAge: Double, moodCameoAge: Double, doneAge: Double) -> some View {
        Canvas(opaque: false, rendersAsynchronously: staticTime == nil) { ctx, canvasSize in
            let s = min(canvasSize.width, canvasSize.height)
            let w = canvasSize.width
            let u = s / 36.0
            let cameo = evaluateCameo(time: time, pokeAge: pokeAge, moodCameoAge: moodCameoAge, w: w, s: s)

            // 1. Default Stage Layer:
            //    - `.portrait` (default): Always-on high-profile 4-state CaiYu chibi portrait + continuous mood glow
            //    - `.teaCup` (optional): Low-key 4-state hand-drawn sticker milk-tea cup
            if displayMode == .portrait {
                // Keep soft diffused mood backlight continuous across both base portrait & 7-action mini-theater
                drawPortraitMoodBacklight(ctx: &ctx, cx: w * 0.5, cy: s * 0.54, s: s, t: time, mood: mood)

                let basePortraitAlpha = max(0, 1.0 - cameo.alpha * 1.15)
                if basePortraitAlpha > 0.01 {
                    ctx.drawLayer { baseCtx in
                        baseCtx.opacity = basePortraitAlpha
                        let retreat = CGFloat(cameo.alpha)
                        let gentleScale = 1.0 - retreat * 0.08
                        baseCtx.translateBy(x: w * 0.5, y: s * 0.54)
                        baseCtx.scaleBy(x: gentleScale, y: gentleScale)
                        baseCtx.translateBy(x: -w * 0.5, y: -s * 0.54)
                        drawCaiYuBasePortrait(
                            ctx: &baseCtx,
                            w: w,
                            s: s,
                            t: time,
                            mood: mood,
                            doneAge: doneAge
                        )
                    }
                }
            } else {
                let cupAlpha = max(0, 1.0 - cameo.alpha * 1.25)
                if cupAlpha > 0.01 {
                    ctx.drawLayer { teaCtx in
                        teaCtx.opacity = cupAlpha
                        let retreat = CGFloat(cameo.alpha)
                        let scaleDown = 1.0 - retreat * 0.20
                        let dropY = retreat * 2.4 * u
                        teaCtx.translateBy(x: w * 0.5, y: s * 0.54 + dropY)
                        teaCtx.scaleBy(x: scaleDown, y: scaleDown)
                        teaCtx.translateBy(x: -w * 0.5, y: -s * 0.54)
                        drawStorybookStickerMilkTeaCup(
                            ctx: &teaCtx,
                            cx: w * 0.5,
                            cy: s * 0.54,
                            s: s,
                            t: time,
                            mood: mood,
                            doneAge: doneAge
                        )
                    }
                }
            }

            // 2. Click-Triggered & Periodic 7-Action Mini-Theater (100% strictly inside the notch/card box!)
            if cameo.alpha > 0.01 {
                // Soft warm rose-blush gold halo bloom during entrance
                if cameo.entryProgress > 0.02 && cameo.entryProgress < 0.98 {
                    let haloEnv = sin(cameo.entryProgress * .pi)
                    let haloR = s * CGFloat(0.32 + 0.18 * cameo.entryProgress)
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: w * 0.5 - haloR, y: s * 0.52 - haloR, width: haloR * 2, height: haloR * 2)),
                        with: .radialGradient(
                            Gradient(colors: [
                                Color(red: 0.98, green: 0.76, blue: 0.80).opacity(0.26 * haloEnv),
                                .clear
                            ]),
                            center: CGPoint(x: w * 0.5, y: s * 0.52),
                            startRadius: s * 0.04,
                            endRadius: haloR
                        )
                    )
                }

                let hopPop: CGFloat = cameo.isClickSummoned && pokeAge >= 0 && pokeAge < 0.58
                    ? CGFloat(sin((pokeAge / 0.58) * .pi)) * 0.075
                    : 0
                let entryScale: CGFloat = displayMode == .portrait
                    ? (0.90 + 0.10 * Self.springEntryScale(cameo.entryProgress))
                    : Self.springEntryScale(cameo.entryProgress)
                let exitScale: CGFloat = displayMode == .portrait
                    ? CGFloat(1.0 - 0.06 * Self.smoothstep(cameo.exitProgress))
                    : CGFloat(1.0 - 0.16 * Self.smoothstep(cameo.exitProgress))
                let combinedScale = entryScale * exitScale
                let entryRiseY: CGFloat = displayMode == .portrait
                    ? CGFloat((1.0 - Self.smoothstep(cameo.entryProgress)) * 1.2) * u
                    : CGFloat((1.0 - Self.smoothstep(cameo.entryProgress)) * 3.0) * u
                let exitDropY: CGFloat = displayMode == .portrait
                    ? CGFloat(Self.smoothstep(cameo.exitProgress) * 1.0) * u
                    : CGFloat(Self.smoothstep(cameo.exitProgress) * 2.2) * u

                ctx.drawLayer { petCtx in
                    petCtx.opacity = cameo.alpha
                    petCtx.translateBy(x: w * 0.5, y: s * 0.54 + entryRiseY + exitDropY)
                    petCtx.scaleBy(x: combinedScale, y: combinedScale)
                    petCtx.translateBy(x: -w * 0.5, y: -s * 0.54)
                    drawCaiYuCameo(
                        ctx: &petCtx,
                        w: w,
                        s: s,
                        t: time,
                        mood: mood,
                        cameo: cameo,
                        pokeHop: hopPop
                    )
                }
            }
        }
    }

    // MARK: - Default High-Profile 4-State CaiYu Portrait (Always On!)

    private func drawPortraitMoodBacklight(
        ctx: inout GraphicsContext,
        cx: CGFloat,
        cy: CGFloat,
        s: CGFloat,
        t: Double,
        mood: IslandMood
    ) {
        let idleBreath = 0.08 + 0.03 * (0.5 + 0.5 * sin(t * 0.9))
        let glowColor: Color = switch mood {
        case .idle: Color(red: 0.98, green: 0.86, blue: 0.90).opacity(idleBreath)
        case .working: Color(red: 1.0, green: 0.80, blue: 0.52).opacity(0.24)
        case .attention: Color(red: 1.0, green: 0.40, blue: 0.46).opacity(0.30)
        case .done: Color(red: 0.36, green: 0.92, blue: 0.66).opacity(0.26)
        }
        let glowR = s * 0.50
        ctx.fill(
            Path(ellipseIn: CGRect(x: cx - glowR, y: cy - glowR * 0.90, width: glowR * 2, height: glowR * 1.80)),
            with: .radialGradient(
                Gradient(colors: [glowColor, .clear]),
                center: CGPoint(x: cx, y: cy),
                startRadius: s * 0.05,
                endRadius: glowR
            )
        )
    }

    private func drawCaiYuBasePortrait(
        ctx: inout GraphicsContext,
        w: CGFloat,
        s: CGFloat,
        t: Double,
        mood: IslandMood,
        doneAge: Double
    ) {
        guard let sprite = CompanionSpriteStore.caiyuSprites[mood] ?? CompanionSpriteStore.caiyuSprites[.done] else {
            return
        }
        let u = s / 36.0
        let cx = w * 0.5
        let cy = s * 0.54

        var offsetY: CGFloat = 0
        var scaleX: CGFloat = 1.0
        var scaleY: CGFloat = 1.0
        var tiltRad: Double = 0
        switch mood {
        case .idle:
            let breath = CGFloat(sin(t * 1.75))
            offsetY = breath * s * 0.012
            scaleX = 1.0 + breath * 0.015
            scaleY = 1.0 - breath * 0.014
        case .working:
            let tap = CGFloat(abs(sin(t * 4.8)))
            offsetY = -tap * s * 0.014
            tiltRad = sin(t * 2.4) * 0.018
        case .attention:
            let hop = CGFloat(abs(sin(t * 3.1)))
            offsetY = -hop * s * 0.022
            tiltRad = sin(t * 3.1) * 0.024
            // Periodic gentle attention nudge
            let c = t.truncatingRemainder(dividingBy: 2.2)
            let pos = c < 0 ? c + 2.2 : c
            if pos < 0.34 {
                let env = sin((pos / 0.34) * .pi)
                tiltRad += sin(pos * 36.0) * 0.032 * env
            }
        case .done:
            let bounce = CGFloat(abs(sin(t * 3.4)))
            offsetY = -bounce * s * 0.020
            scaleX = 1.0 - bounce * 0.010
            scaleY = 1.0 + bounce * 0.014
            tiltRad = sin(t * 1.9) * 0.024
        }

        let drawSide = s * (isCompactStage ? 1.08 : 1.05)
        let center = CGPoint(x: cx, y: cy + offsetY)

        // Live behind/around mood accents
        if mood == .done && doneAge >= 0 && doneAge < 1.15 {
            let entryGlow = sin((doneAge / 1.15) * .pi) * 0.28
            let haloR = drawSide * 0.56
            ctx.fill(
                Path(ellipseIn: CGRect(x: center.x - haloR, y: center.y - haloR, width: haloR * 2, height: haloR * 2)),
                with: .radialGradient(
                    Gradient(colors: [Color(red: 0.56, green: 0.98, blue: 0.78).opacity(entryGlow), .clear]),
                    center: center,
                    startRadius: drawSide * 0.1,
                    endRadius: haloR
                )
            )
        }

        CompanionSpriteStore.drawFluidSprite(
            ctx: &ctx,
            sprite: sprite,
            center: center,
            drawSide: drawSide,
            scaleX: scaleX,
            scaleY: scaleY,
            tiltRad: tiltRad
        )

        // Subtle live foreground mood sparkle / alert cues (zero clutter on compact bar)
        switch mood {
        case .idle:
            break
        case .working:
            if !isCompactStage {
                drawMiniStar(
                    ctx: &ctx,
                    center: CGPoint(x: center.x + drawSide * 0.34, y: center.y - drawSide * 0.22),
                    radius: 2.1 * u,
                    color: Color(red: 1.0, green: 0.86, blue: 0.44),
                    t: t * 1.15
                )
            }
        case .attention:
            // Expanding coral red radar pulse ring emanating from CaiYu's `!` paddle on left
            let paddleCenter = CGPoint(x: center.x - drawSide * 0.24, y: center.y - drawSide * 0.12)
            let beatCycle = (t.truncatingRemainder(dividingBy: 1.65) + 1.65).truncatingRemainder(dividingBy: 1.65) / 1.65
            let ringR = drawSide * CGFloat(0.11 + beatCycle * 0.24)
            let ringAlpha = pow(max(0, 1.0 - beatCycle), 1.75) * (isCompactStage ? 0.62 : 0.55)
            if ringAlpha > 0.02 {
                ctx.stroke(
                    Path(ellipseIn: CGRect(x: paddleCenter.x - ringR, y: paddleCenter.y - ringR, width: ringR * 2, height: ringR * 2)),
                    with: .color(Color(red: 1.0, green: 0.38, blue: 0.42).opacity(ringAlpha)),
                    style: StrokeStyle(lineWidth: max(0.8, 1.05 * u))
                )
            }
        case .done:
            drawMiniStar(
                ctx: &ctx,
                center: CGPoint(x: center.x + drawSide * 0.36, y: center.y - drawSide * 0.16),
                radius: (isCompactStage ? 2.1 : 2.5) * u,
                color: Color(red: 1.0, green: 0.86, blue: 0.48),
                t: t * 1.1
            )
            if !isCompactStage {
                drawMiniStar(
                    ctx: &ctx,
                    center: CGPoint(x: center.x - drawSide * 0.36, y: center.y - drawSide * 0.22),
                    radius: 2.2 * u,
                    color: Color(red: 0.42, green: 0.94, blue: 0.72),
                    t: t * 1.1 + 1.4
                )
            }
        }
    }

    // MARK: - 4-State Hand-Drawn Storybook Sticker Milk-Tea Cup (Optional Low-Key Mode)

    private func drawStorybookStickerMilkTeaCup(
        ctx: inout GraphicsContext,
        cx: CGFloat,
        cy: CGFloat,
        s: CGFloat,
        t: Double,
        mood: IslandMood,
        doneAge: Double
    ) {
        let u = s / 36.0

        // Restrained physical motion per mood
        var rattleRad: Double = 0
        var rattleX: CGFloat = 0
        var bobY: CGFloat = 0
        var scaleX: CGFloat = 1.0
        var scaleY: CGFloat = 1.0
        switch mood {
        case .idle:
            let breath = sin(t * 1.1)
            bobY = CGFloat(breath) * 0.25 * u
        case .working:
            let wave = sin(t * 2.2)
            bobY = CGFloat(wave) * 0.55 * u
            scaleX = 1.0 - CGFloat(wave) * 0.010
            scaleY = 1.0 + CGFloat(wave) * 0.012
        case .attention:
            // Playful subtle alert tilt + periodic brisk micro-rattle
            rattleRad = -0.075
            let c = t.truncatingRemainder(dividingBy: 2.2)
            let pos = c < 0 ? c + 2.2 : c
            if pos < 0.38 {
                let env = sin((pos / 0.38) * .pi)
                rattleRad += sin(pos * 44.0) * 0.068 * env
                rattleX = CGFloat(sin(pos * 44.0) * env) * 0.85 * u
            }
        case .done:
            let wave = sin(t * 2.5)
            bobY = CGFloat(wave) * 0.65 * u
            scaleX = 1.0 - CGFloat(wave) * 0.012
            scaleY = 1.0 + CGFloat(wave) * 0.014
        }

        // Soft diffused mood backlight behind the hand-drawn sticker milk tea cup
        let idleBreath = 0.045 + 0.025 * (0.5 + 0.5 * sin(t * 0.78))
        let glowColor: Color = switch mood {
        case .idle: Color.white.opacity(idleBreath)
        case .working: Color(red: 1.0, green: 0.78, blue: 0.50).opacity(0.24)
        case .attention: Color(red: 1.0, green: 0.40, blue: 0.48).opacity(0.28)
        case .done: Color(red: 0.38, green: 0.90, blue: 0.64).opacity(0.26)
        }
        let glowR = s * 0.48
        ctx.fill(
            Path(ellipseIn: CGRect(x: cx - glowR, y: cy - glowR * 0.88, width: glowR * 2, height: glowR * 1.76)),
            with: .radialGradient(
                Gradient(colors: [glowColor, .clear]),
                center: CGPoint(x: cx, y: cy),
                startRadius: s * 0.05,
                endRadius: glowR
            )
        )

        // Draw high-DPI storybook hand-drawn sticker cup sprite anchored cleanly to base
        let cupCenter = CGPoint(x: cx + rattleX, y: cy + 0.8 * u + bobY)
        let drawSide = s * (isCompactStage ? 0.96 : 0.92)
        let idleOpacity: Double = mood == .idle ? (0.76 + 0.06 * (0.5 + 0.5 * sin(t * 0.78))) : 1.0

        if let cupImg = CompanionSpriteStore.caiyuCupSprites[mood] ?? CompanionSpriteStore.caiyuCupSprites[.done] {
            ctx.drawLayer { layerCtx in
                layerCtx.opacity = idleOpacity
                let pivotY = drawSide * 0.42
                let drawRect = CGRect(x: -drawSide * 0.5, y: -drawSide * 0.5 - pivotY, width: drawSide, height: drawSide)
                layerCtx.translateBy(x: cupCenter.x, y: cupCenter.y + pivotY)
                layerCtx.rotate(by: Angle(radians: rattleRad))
                layerCtx.scaleBy(x: scaleX, y: scaleY)
                let resolved = layerCtx.resolve(Image(nsImage: cupImg))
                layerCtx.draw(resolved, in: drawRect)
            }
        }

        // Restrained live 120Hz mood cues layered gracefully around the hand-drawn dome lid
        let lidTopY = cupCenter.y - drawSide * 0.34
        switch mood {
        case .idle:
            break

        case .working:
            // 2 silky rising white steam wisps on upper-left of dome lid (balancing the tilted straw on right)
            for idx in 0..<2 {
                let offset = CGFloat(idx == 0 ? -5.8 : -2.2) * u
                let phase = t * 2.5 + Double(idx) * 1.35
                let rawRise = (t * 0.50 + Double(idx) * 0.45).truncatingRemainder(dividingBy: 1.0)
                let rise = rawRise < 0 ? rawRise + 1.0 : rawRise
                let sx = cupCenter.x + offset
                let y0 = lidTopY + 1.6 * u - CGFloat(rise) * 2.0 * u
                let curlH = (5.0 + CGFloat(idx == 1 ? 1.4 : 0)) * u * CGFloat(0.78 + 0.22 * sin(rise * .pi))
                let y1 = y0 - curlH
                var steam = Path()
                steam.move(to: CGPoint(x: sx, y: y0))
                steam.addCurve(
                    to: CGPoint(x: sx + CGFloat(sin(phase)) * 1.15 * u, y: y1),
                    control1: CGPoint(x: sx - 1.3 * u, y: y0 - curlH * 0.36),
                    control2: CGPoint(x: sx + 1.3 * u, y: y0 - curlH * 0.72)
                )
                let bell = pow(sin(rise * .pi), 1.35)
                let alpha = bell * (0.54 + 0.28 * (0.5 + 0.5 * sin(phase)))
                if alpha > 0.015 {
                    ctx.stroke(
                        steam,
                        with: .color(Color(red: 1.0, green: 0.96, blue: 0.92).opacity(alpha)),
                        style: StrokeStyle(lineWidth: max(0.85, 1.12 * u), lineCap: .round)
                    )
                }
            }

        case .attention:
            // Apple-style heartbeat coral red notification dot with expanding radar pulse ring at upper-right
            let dotCenter = CGPoint(x: cupCenter.x + drawSide * 0.36, y: cupCenter.y - drawSide * 0.32)
            let beatCycle = (t.truncatingRemainder(dividingBy: 1.65) + 1.65).truncatingRemainder(dividingBy: 1.65) / 1.65
            let pulseBump: Double = beatCycle < 0.22
                ? sin((beatCycle / 0.22) * .pi) * 0.16
                : (beatCycle >= 0.28 && beatCycle < 0.48 ? sin(((beatCycle - 0.28) / 0.20) * .pi) * 0.10 : 0)
            let dotR = 2.6 * u * CGFloat(1.0 + pulseBump)

            let ringR = dotR * CGFloat(1.0 + beatCycle * 2.15)
            let ringAlpha = pow(max(0, 1.0 - beatCycle), 1.85) * 0.50
            if ringAlpha > 0.02 {
                ctx.stroke(
                    Path(ellipseIn: CGRect(x: dotCenter.x - ringR, y: dotCenter.y - ringR, width: ringR * 2, height: ringR * 2)),
                    with: .color(Color(red: 1.0, green: 0.38, blue: 0.42).opacity(ringAlpha)),
                    style: StrokeStyle(lineWidth: max(0.75, 1.0 * u))
                )
            }

            ctx.fill(
                Path(ellipseIn: CGRect(x: dotCenter.x - dotR * 1.9, y: dotCenter.y - dotR * 1.9, width: dotR * 3.8, height: dotR * 3.8)),
                with: .color(Color(red: 1.0, green: 0.36, blue: 0.40).opacity(0.28))
            )
            ctx.fill(
                Path(ellipseIn: CGRect(x: dotCenter.x - dotR, y: dotCenter.y - dotR, width: dotR * 2, height: dotR * 2)),
                with: .color(Color(red: 1.0, green: 0.38, blue: 0.42))
            )

        case .done:
            // Completion burst shimmer + 3 delicate twinkling golden & mint 4-point star sparkles
            let entryGlow: Double = (doneAge >= 0 && doneAge < 1.15) ? sin((doneAge / 1.15) * .pi) * 0.24 : 0
            if entryGlow > 0.01 {
                let haloR = drawSide * 0.56
                ctx.fill(
                    Path(ellipseIn: CGRect(x: cupCenter.x - haloR, y: cupCenter.y - haloR, width: haloR * 2, height: haloR * 2)),
                    with: .radialGradient(
                        Gradient(colors: [Color(red: 0.58, green: 0.98, blue: 0.78).opacity(entryGlow), .clear]),
                        center: cupCenter,
                        startRadius: drawSide * 0.1,
                        endRadius: haloR
                    )
                )
            }
            drawMiniStar(ctx: &ctx, center: CGPoint(x: cupCenter.x + drawSide * 0.38, y: cupCenter.y - drawSide * 0.24), radius: 2.7 * u, color: Color(red: 1.0, green: 0.86, blue: 0.48), t: t * 1.05)
            drawMiniStar(ctx: &ctx, center: CGPoint(x: cupCenter.x - drawSide * 0.39, y: cupCenter.y + drawSide * 0.12), radius: 2.3 * u, color: Color(red: 1.0, green: 0.88, blue: 0.56), t: t * 1.05 + 1.1)
            drawMiniStar(ctx: &ctx, center: CGPoint(x: cupCenter.x - drawSide * 0.32, y: cupCenter.y + drawSide * 0.30), radius: 1.9 * u, color: Color(red: 0.40, green: 0.94, blue: 0.70), t: t * 1.05 + 2.1)
        }
    }

    // MARK: - CaiYu Hidden Easter Egg Cameo (Strictly Inside Box!)

    private func drawCaiYuCameo(
        ctx: inout GraphicsContext,
        w: CGFloat,
        s: CGFloat,
        t: Double,
        mood: IslandMood,
        cameo: CameoState,
        pokeHop: CGFloat
    ) {
        guard let baseSprite = CompanionSpriteStore.caiyuSprites[mood] ?? CompanionSpriteStore.caiyuSprites[.done] else { return }
        let actions = CompanionSpriteStore.caiyuActions

        var sprite: NSImage = baseSprite
        var nextSprite: NSImage? = nil
        var blend: Double = 0
        let offsetX: CGFloat = 0
        var offsetY: CGFloat = -pokeHop * s
        var scaleX: CGFloat = 1.0
        var scaleY: CGFloat = 1.0
        var tiltRad: Double = 0
        let flipX: CGFloat = 1.0

        if cameo.action == .teaSip && actions.tea.count >= 4 {
            // Cozy 4-frame milk-tea sipping sequence:
            // 0.00..0.24 Hold tea cup -> 0.24..0.44 Lift straw -> 0.44..0.72 Blissful sip (^ ^ + heart) -> 0.72..1.00 Happy V-sign + sparkles
            let p = cameo.localProgress
            let sipFrames = actions.tea
            if p < 0.24 {
                sprite = sipFrames[0]
                if p > 0.18 {
                    nextSprite = sipFrames[1]
                    blend = (p - 0.18) / 0.06
                }
                let breath = CGFloat(sin(t * 2.2))
                offsetY += breath * s * 0.008
                tiltRad = sin(t * 1.6) * 0.012
            } else if p < 0.44 {
                sprite = sipFrames[1]
                if p > 0.38 {
                    nextSprite = sipFrames[2]
                    blend = (p - 0.38) / 0.06
                }
                let lift = CGFloat(Self.smoothstep((p - 0.24) / 0.20))
                offsetY -= lift * s * 0.010
                tiltRad = -0.016 * Double(lift)
            } else if p < 0.72 {
                sprite = sipFrames[2]
                if p > 0.65 {
                    nextSprite = sipFrames[3]
                    blend = (p - 0.65) / 0.07
                }
                let sipSway = sin((p - 0.44) / 0.28 * .pi)
                offsetY -= CGFloat(sipSway) * s * 0.012
                scaleX = 1.0 + CGFloat(sipSway) * 0.012
                scaleY = 1.0 - CGFloat(sipSway) * 0.010
                tiltRad = -0.022 * sipSway
            } else {
                sprite = sipFrames[3]
                let glowP = min(1.0, (p - 0.72) / 0.28)
                let happySettle = sin(glowP * .pi)
                offsetY -= CGFloat(happySettle) * s * 0.014
                tiltRad = 0.018 * happySettle
            }
        } else if cameo.action == .thinking && actions.think.count >= 4 {
            // Thoughtful 4-frame eureka sequence:
            // 0.00..0.26 Ponder -> 0.26..0.50 Sparkle think -> 0.50..0.78 Eureka lightbulb -> 0.78..1.00 Proud smile + sparkles
            let p = cameo.localProgress
            let thinkFrames = actions.think
            if p < 0.26 {
                sprite = thinkFrames[0]
                if p > 0.20 {
                    nextSprite = thinkFrames[1]
                    blend = (p - 0.20) / 0.06
                }
                let ponderP = min(1.0, p / 0.26)
                offsetY += CGFloat(sin(t * 2.0)) * s * 0.007
                tiltRad = -0.016 * sin(ponderP * .pi)
            } else if p < 0.50 {
                sprite = thinkFrames[1]
                if p > 0.44 {
                    nextSprite = thinkFrames[2]
                    blend = (p - 0.44) / 0.06
                }
                let pushP = Self.smoothstep((p - 0.26) / 0.24)
                let lift = sin(pushP * .pi)
                offsetY -= CGFloat(lift) * s * 0.012
                tiltRad = 0.014 * lift
            } else if p < 0.78 {
                sprite = thinkFrames[2]
                if p > 0.71 {
                    nextSprite = thinkFrames[3]
                    blend = (p - 0.71) / 0.07
                }
                let ideaP = min(1.0, (p - 0.50) / 0.28)
                let pop = sin(min(1.0, ideaP / 0.55) * .pi)
                offsetY -= CGFloat(pop) * s * 0.022
                scaleX = 1.0 - CGFloat(pop) * 0.014
                scaleY = 1.0 + CGFloat(pop) * 0.022
                tiltRad = -0.020 * pop
            } else {
                sprite = thinkFrames[3]
                let settleP = min(1.0, (p - 0.78) / 0.22)
                let nod = sin(settleP * .pi)
                offsetY -= CGFloat(nod) * s * 0.010
                tiltRad = 0.014 * nod
            }
        } else if cameo.action == .bugHunt && actions.bug.count >= 4 {
            // Signature QA Detective Bug Hunt sequence:
            // 0.00..0.24 Magnifying glass ready -> 0.24..0.52 Curious scan -> 0.52..0.78 Caught the cute bug! -> 0.78..1.00 Mint PASS checkmark ✓
            let p = cameo.localProgress
            let frames = actions.bug
            if p < 0.24 {
                sprite = frames[0]
                if p > 0.18 {
                    nextSprite = frames[1]
                    blend = (p - 0.18) / 0.06
                }
                offsetY += CGFloat(sin(t * 2.1)) * s * 0.007
            } else if p < 0.52 {
                sprite = frames[1]
                if p > 0.45 {
                    nextSprite = frames[2]
                    blend = (p - 0.45) / 0.07
                }
                let scanSway = sin(t * 4.0)
                offsetY -= CGFloat(abs(scanSway)) * s * 0.008
                tiltRad = 0.018 * scanSway
            } else if p < 0.78 {
                sprite = frames[2]
                if p > 0.71 {
                    nextSprite = frames[3]
                    blend = (p - 0.71) / 0.07
                }
                let spotP = min(1.0, (p - 0.52) / 0.26)
                let pop = sin(min(1.0, spotP / 0.55) * .pi)
                offsetY -= CGFloat(pop) * s * 0.020
                scaleX = 1.0 - CGFloat(pop) * 0.014
                scaleY = 1.0 + CGFloat(pop) * 0.020
                tiltRad = -0.016 * pop
            } else {
                sprite = frames[3]
                let passP = min(1.0, (p - 0.78) / 0.22)
                let cheer = sin(passP * .pi)
                offsetY -= CGFloat(cheer) * s * 0.018
                tiltRad = 0.018 * cheer
            }
        } else if cameo.action == .coding && actions.code.count >= 4 {
            // Focused MacBook coding sequence:
            // 0.00..0.22 Poised over laptop -> 0.22..0.50 Typing </> -> 0.50..0.76 Deep flow { } -> 0.76..1.00 Enter press + green check
            let p = cameo.localProgress
            let frames = actions.code
            if p < 0.22 {
                sprite = frames[0]
                if p > 0.17 {
                    nextSprite = frames[1]
                    blend = (p - 0.17) / 0.05
                }
                offsetY += CGFloat(sin(t * 2.2)) * s * 0.006
            } else if p < 0.50 {
                sprite = frames[1]
                if p > 0.44 {
                    nextSprite = frames[2]
                    blend = (p - 0.44) / 0.06
                }
                let tap = CGFloat(abs(sin(t * 8.5)))
                offsetY -= tap * s * 0.009
                tiltRad = sin(t * 3.8) * 0.010
            } else if p < 0.76 {
                sprite = frames[2]
                if p > 0.70 {
                    nextSprite = frames[3]
                    blend = (p - 0.70) / 0.06
                }
                let fastTap = CGFloat(abs(sin(t * 11.0)))
                offsetY -= fastTap * s * 0.011
                tiltRad = 0.015 + sin(t * 5.0) * 0.010
            } else {
                sprite = frames[3]
                let doneP = min(1.0, (p - 0.76) / 0.24)
                let hop = sin(min(1.0, doneP / 0.55) * .pi)
                offsetY -= CGFloat(hop) * s * 0.018
                scaleY = 1.0 + CGFloat(hop) * 0.016
                tiltRad = -0.014 * hop
            }
        } else if cameo.action == .napStartle && actions.nap.count >= 4 {
            // Comedic drowsy nod-off & startled glasses-straighten wake-up:
            // 0.00..0.26 Polite yawn -> 0.26..0.52 Nodding forward -> 0.52..0.74 Sleepy zZ -> 0.74..1.00 Startled awake (!)
            let p = cameo.localProgress
            let frames = actions.nap
            if p < 0.26 {
                sprite = frames[0]
                if p > 0.20 {
                    nextSprite = frames[1]
                    blend = (p - 0.20) / 0.06
                }
                let yawn = sin(min(1.0, p / 0.26) * .pi)
                scaleY = 1.0 + CGFloat(yawn) * 0.016
                tiltRad = -0.015 * yawn
            } else if p < 0.52 {
                sprite = frames[1]
                if p > 0.46 {
                    nextSprite = frames[2]
                    blend = (p - 0.46) / 0.06
                }
                let droop = Self.smoothstep((p - 0.26) / 0.26)
                offsetY += CGFloat(droop) * s * 0.011
                tiltRad = 0.022 * droop
            } else if p < 0.74 {
                sprite = frames[2]
                if p > 0.70 {
                    nextSprite = frames[3]
                    blend = (p - 0.70) / 0.04
                }
                let sway = sin(t * 2.2)
                offsetY += CGFloat(0.012 + 0.006 * sway) * s
                tiltRad = 0.028 + 0.012 * sway
            } else {
                sprite = frames[3]
                let joltP = min(1.0, (p - 0.74) / 0.26)
                let snap = joltP < 0.45 ? sin((joltP / 0.45) * .pi) : 0
                offsetY -= CGFloat(snap) * s * 0.034
                scaleX = 1.0 - CGFloat(snap) * 0.024
                scaleY = 1.0 + CGFloat(snap) * 0.032
                tiltRad = -0.022 * snap
            }
        } else if cameo.action == .musicVibe && actions.music.count >= 4 {
            // Chill headphones groove:
            // 0.00..0.22 Put on headphones -> 0.22..0.50 Sway left ♪ -> 0.50..0.78 Sway right ♫ -> 0.78..1.00 Relaxed beat nod
            let p = cameo.localProgress
            let frames = actions.music
            let beat = CGFloat(abs(sin(t * 4.4)))
            if p < 0.22 {
                sprite = frames[0]
                if p > 0.16 {
                    nextSprite = frames[1]
                    blend = (p - 0.16) / 0.06
                }
                offsetY -= beat * s * 0.008
            } else if p < 0.50 {
                sprite = frames[1]
                if p > 0.43 {
                    nextSprite = frames[2]
                    blend = (p - 0.43) / 0.07
                }
                let groove = sin((p - 0.22) / 0.28 * .pi)
                offsetY -= beat * s * 0.014
                tiltRad = -0.028 * groove
            } else if p < 0.78 {
                sprite = frames[2]
                if p > 0.71 {
                    nextSprite = frames[3]
                    blend = (p - 0.71) / 0.07
                }
                let groove = sin((p - 0.50) / 0.28 * .pi)
                offsetY -= beat * s * 0.014
                tiltRad = 0.028 * groove
            } else {
                sprite = frames[3]
                offsetY -= beat * s * 0.010
                tiltRad = sin(t * 4.4) * 0.014
            }
        } else if cameo.action == .stretchRefresh && actions.stretch.count >= 4 {
            // Big satisfying stretch & refresh:
            // 0.00..0.22 Lift arms -> 0.22..0.54 Full overhead stretch (^ ^ + puff) -> 0.54..0.78 Relax arms -> 0.78..1.00 Refreshed sparkles
            let p = cameo.localProgress
            let frames = actions.stretch
            if p < 0.22 {
                sprite = frames[0]
                if p > 0.16 {
                    nextSprite = frames[1]
                    blend = (p - 0.16) / 0.06
                }
                let lift = Self.smoothstep(p / 0.22)
                offsetY -= CGFloat(lift) * s * 0.008
            } else if p < 0.54 {
                sprite = frames[1]
                if p > 0.47 {
                    nextSprite = frames[2]
                    blend = (p - 0.47) / 0.07
                }
                let stretchEnv = sin((p - 0.22) / 0.32 * .pi)
                offsetY -= CGFloat(stretchEnv) * s * 0.018
                scaleX = 1.0 - CGFloat(stretchEnv) * 0.020
                scaleY = 1.0 + CGFloat(stretchEnv) * 0.036
            } else if p < 0.78 {
                sprite = frames[2]
                if p > 0.71 {
                    nextSprite = frames[3]
                    blend = (p - 0.71) / 0.07
                }
                let sigh = sin((p - 0.54) / 0.24 * .pi)
                offsetY += CGFloat(sigh) * s * 0.008
                tiltRad = 0.012 * sigh
            } else {
                sprite = frames[3]
                let freshP = min(1.0, (p - 0.78) / 0.22)
                let bounce = sin(freshP * .pi)
                offsetY -= CGFloat(bounce) * s * 0.014
                tiltRad = -0.014 * bounce
            }
        } else {
            // Calm, authentic matching mood pose (sleeping / laptop / lightbulb thinking / coffee peace sign)
            switch mood {
            case .idle:
                let breath = CGFloat(sin(t * 1.9))
                offsetY += breath * s * 0.012
                scaleX = 1.0 + breath * 0.016
                scaleY = 1.0 - breath * 0.015
            case .working:
                let tap = CGFloat(abs(sin(t * 5.0)))
                offsetY -= tap * s * 0.014
                tiltRad = sin(t * 2.5) * 0.018
            case .attention:
                let nod = CGFloat(abs(sin(t * 3.0)))
                offsetY -= nod * s * 0.024
                tiltRad = sin(t * 3.0) * 0.026
            case .done:
                let bounce = CGFloat(abs(sin(t * 3.6)))
                offsetY -= bounce * s * 0.020
                tiltRad = sin(t * 1.9) * 0.026
            }
        }

        let cx = w * 0.5 + offsetX
        let cy = s * 0.54 + offsetY
        let drawSide = s * (isCompactStage ? 1.06 : 1.04)

        CompanionSpriteStore.drawFluidSprite(
            ctx: &ctx,
            sprite: sprite,
            nextSprite: nextSprite,
            blend: blend,
            center: CGPoint(x: cx, y: cy),
            drawSide: drawSide,
            scaleX: scaleX,
            scaleY: scaleY,
            tiltRad: tiltRad,
            flipX: flipX
        )
    }

    private func drawMiniStar(ctx: inout GraphicsContext, center: CGPoint, radius: CGFloat, color: Color, t: Double) {
        let twinkle = CGFloat(0.65 + 0.35 * sin(t * 4.0))
        let r = radius * twinkle
        let inner = r * 0.28
        var star = Path()
        star.move(to: CGPoint(x: center.x, y: center.y - r))
        star.addQuadCurve(to: CGPoint(x: center.x + r, y: center.y), control: CGPoint(x: center.x + inner, y: center.y - inner))
        star.addQuadCurve(to: CGPoint(x: center.x, y: center.y + r), control: CGPoint(x: center.x + inner, y: center.y + inner))
        star.addQuadCurve(to: CGPoint(x: center.x - r, y: center.y), control: CGPoint(x: center.x - inner, y: center.y + inner))
        star.addQuadCurve(to: CGPoint(x: center.x, y: center.y - r), control: CGPoint(x: center.x - inner, y: center.y - inner))
        star.closeSubpath()
        ctx.fill(star, with: .color(color.opacity(0.90)))
    }
}
