import SwiftUI

enum TicketState { case empty, filling, golden }
enum TicketStyle { case hero, collection, mini }

struct GoldenTicketView: View {
    let date: Date
    let goal: Int
    let completed: Int
    let claimedAt: Date?
    var style: TicketStyle = .hero
    var onClaimAnimationFinished: (() -> Void)? = nil
    /** fade the lower part out where the ticket tucks behind Home's sticker sheet */
    var blendsIntoSheet = false
    var castsShadow = true

    @Environment(\.calendar) private var calendar
    @Environment(\.locale) private var locale
    @Environment(\.timeZone) private var timeZone
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.ticketIsVisible) private var hostIsVisible
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    @Environment(\.ticketPreviewReduceMotion) private var previewReduceMotion
    @State private var isPresented = false
    @State private var isInViewport = true
    @State private var claim: TicketClaim?
    @State private var displayed: TicketProgress?
    @State private var stripProgress: CGFloat = 0
    @State private var pendingStrip: TicketProgress?
    @State private var idleClock = TicketClock()
    @State private var tilt: Tilt?
    @State private var haptics: TicketHaptics?

    private var progress: TicketProgress {
        TicketProgress(day: calendar.startOfDay(for: date), goal: goal, completed: completed)
    }

    private var visibleProgress: TicketProgress { displayed ?? progress }
    private var reduceMotion: Bool { systemReduceMotion || previewReduceMotion }

    private var isActive: Bool { isPresented && isInViewport && hostIsVisible && scenePhase == .active }
    private var hasMotion: Bool { isActive && !reduceMotion && style == .hero && visibleProgress.state == .golden && claim == nil }
    private var hasTimeline: Bool { isActive && (claim != nil || hasMotion) }

    var body: some View {
        let dateText = dateText
        return Color.clear
            .aspectRatio(TicketTokens.width / TicketTokens.height, contentMode: .fit)
            .overlay {
                GeometryReader { proxy in
                    let scale = proxy.size.width / TicketTokens.width
                    if scale > 0 {
                        if hasTimeline {
                            TimelineView(.animation) { timeline in
                                ticket(scale: scale, now: timeline.date, dateText: dateText)
                            }
                        } else {
                            ticket(scale: scale, now: .now, dateText: dateText)
                        }
                    }
                }
                .accessibilityHidden(true)
            }
            .onGeometryChange(for: Bool.self) { proxy in
                guard let viewport = proxy.bounds(of: .scrollView) else { return true }
                let intersection = CGRect(origin: .zero, size: viewport.size).intersection(proxy.frame(in: .scrollView))
                return !intersection.isNull && intersection.width > 0 && intersection.height > 0
            } action: { isInViewport = $0 }
            .onAppear {
                if displayed == nil {
                    displayed = progress
                    stripProgress = CGFloat(progress.completed)
                }
                isPresented = true
            }
            .onDisappear {
                isPresented = false
                suspendEffects()
            }
            .onChange(of: isActive, initial: true) { _, active in
                if active {
                    if style == .hero {
                        let feedback = TicketHaptics()
                        feedback.prepare()
                        haptics = feedback
                    }
                    resumeClaim()
                    if let pendingStrip { showStrip(pendingStrip) }
                } else {
                    suspendEffects()
                }
            }
            .onChange(of: hasMotion, initial: true) { _, listen in
                if listen {
                    idleClock.resume(at: .now)
                    let sensor = tilt ?? Tilt()
                    sensor.start(interval: 1 / 30, maximumAngle: TicketTokens.maximumTilt * .pi / 180)
                    tilt = sensor
                } else {
                    idleClock.pause(at: .now)
                    tilt?.stop()
                }
            }
            .onChange(of: reduceMotion) { _, reduced in
                if claim?.clock.startedAt == nil {
                    claim?.reduceMotion = reduced
                } else if reduced, claim?.reduceMotion == false {
                    finishClaim()
                }
            }
            .onChange(of: progress) { old, new in
                update(from: old, to: new)
            }
            .task(id: claim) {
                guard let claim, claim.clock.startedAt != nil else { return }
                let remaining = max(0, claim.duration - claim.clock.elapsed(at: .now))
                do { try await Task.sleep(for: .seconds(remaining)) }
                catch { return }
                guard self.claim == claim, !Task.isCancelled else { return }
                finishClaim()
            }
            .accessibilityRepresentation { accessibilityTitle }
    }

    private func update(from old: TicketProgress, to new: TicketProgress) {
        if old.day == new.day, old.goal == new.goal {
            if old.completed == new.goal - 1, new.state == .golden {
                pendingStrip = nil
                displayed = new
                stripProgress = CGFloat(old.completed)
                claim = TicketClaim(reduceMotion: reduceMotion, clock: TicketClock())
                if isActive { resumeClaim() }
                return
            }
            if new.completed > old.completed, new.state != .golden {
                if isActive { showStrip(new) }
                else { pendingStrip = new }
                return
            }
        }
        if claim != nil { haptics?.cancelPlayback() }
        claim = nil
        pendingStrip = nil
        displayed = new
        stripProgress = CGFloat(new.completed)
        idleClock = TicketClock()
    }

    private func showStrip(_ progress: TicketProgress) {
        pendingStrip = nil
        feedback().playTalk()
        let animation = !reduceMotion && style != .mini ? Animation.easeOut(duration: TicketTokens.wipeDuration) : nil
        withAnimation(animation) {
            displayed = progress
            stripProgress = CGFloat(progress.completed)
        }
    }

    private func resumeClaim() {
        guard let claim, claim.clock.startedAt == nil else { return }
        let elapsed = claim.clock.elapsed(at: .now)
        if elapsed < TicketTokens.buildup { feedback().playClaim(elapsed: elapsed) }
        self.claim?.clock.resume(at: .now)
    }

    private func feedback() -> TicketHaptics {
        if let haptics { return haptics }
        let feedback = TicketHaptics()
        haptics = feedback
        return feedback
    }

    private func finishClaim() {
        guard claim != nil else { return }
        claim = nil
        idleClock = TicketClock()
        onClaimAnimationFinished?()
    }

    private func suspendEffects() {
        tilt?.stop()
        haptics?.stop()
        haptics = nil
        claim?.clock.pause(at: .now)
        idleClock.pause(at: .now)
    }

    private func ticket(scale: CGFloat, now: Date, dateText: String) -> some View {
        let progress = visibleProgress
        let frame = claim.map { TicketClaimFrame(claim: $0, now: now) }
        let elapsed = idleClock.elapsed(at: now)
        let allowIdleEffects = style == .hero && !reduceMotion && claim == nil
        let glowAmount = frame?.glow ?? (progress.state == .golden ? 1 : 0)
        let isHero = style == .hero
        let angle = frame?.angle ?? 0
        let lightTilt = (tilt?.lean ?? .zero) * Float(TicketTokens.maximumTilt * .pi / 180)

        let content = Color.clear
            .frame(width: TicketTokens.width * scale, height: TicketTokens.height * scale)
            .overlay {
                Group {
                    if let blend = frame?.crossfade {
                        face(scale: scale, dateText: dateText,
                             golden: false, completed: progress.goal - 1)
                            .overlay {
                                face(scale: scale, dateText: dateText, golden: true)
                                    .opacity(blend)
                            }
                    } else {
                        let golden = frame?.showsGold ?? (progress.state == .golden)
                        face(scale: scale, dateText: dateText, golden: golden,
                             completed: frame == nil || golden ? progress.completed : progress.goal - 1,
                             tilt: lightTilt, flash: frame?.flash ?? 0)
                            .scaleEffect(x: angle > 90 && angle < 270 ? -1 : 1)
                    }
                }
                .rotation3DEffect(.degrees(angle), axis: (x: 0, y: 1, z: 0),
                                  perspective: TicketTokens.width * scale / TicketTokens.perspectiveDistance)
                .scaleEffect(frame?.scale ?? 1)
                .offset(x: (frame?.shake ?? 0) * scale, y: 0) // stays put: no idle float
            }
            .background {
                if isHero, glowAmount > 0 {
                    TicketRadiance(scale: scale,
                                   glow: allowIdleEffects ? 0.75 + 0.25 * TicketPhase.wave(elapsed, period: TicketTokens.glowPeriod) : 0.75)
                        .opacity(glowAmount)
                }
            }
        if blendsIntoSheet { return AnyView(content.mask(ticketFadeMask)) }
        return AnyView(content)
    }

    private var ticketFadeMask: LinearGradient {
        LinearGradient(stops: [
            .init(color: .white, location: 0),
            .init(color: .white, location: 0.38),
            .init(color: .clear, location: 0.60),
        ], startPoint: .top, endPoint: .bottom)
    }

    private func face(scale: CGFloat, dateText: String, golden: Bool,
                      completed: Int? = nil, tilt: SIMD2<Float> = .zero,
                      shine: Float? = nil, flash: Double = 0) -> some View {
        let progress = visibleProgress
        let completed = completed ?? progress.completed
        let strips = claim == nil && displayed != nil ? stripProgress : CGFloat(completed)
        return TicketFace(
            scale: scale, style: style, goal: progress.goal, completed: completed, golden: golden,
            strips: golden ? 0 : strips, dateText: dateText,
            tilt: tilt, shine: shine, flash: flash, castsShadow: castsShadow
        )
    }

    private var dateFormat: Date.FormatStyle {
        Date.FormatStyle(date: .omitted, time: .omitted, locale: locale, calendar: calendar, timeZone: timeZone)
    }

    private var dateText: String {
        let day = date.formatted(dateFormat.day())
        let month = date.formatted(dateFormat.month(.abbreviated))
        return day + " " + month.prefix(1).uppercased(with: locale) + month.dropFirst()
    }

    private var claimedTime: String? {
        claimedAt?.formatted(Date.FormatStyle(date: .omitted, time: .shortened,
                                              locale: locale, calendar: calendar, timeZone: timeZone))
    }

    private var accessibilityTitle: Text {
        let day = date.formatted(dateFormat.day()) + " " + date.formatted(dateFormat.month(.wide))
        if progress.state == .golden {
            if let claimedTime { return Text("Golden Ticket for \(day), claimed at \(claimedTime).") }
            return Text("Golden Ticket for \(day).")
        }
        return Text("Ticket for \(day), \(progress.completed) of \(progress.goal) talks.")
    }
}

private struct TicketVisibility: EnvironmentKey {
    static let defaultValue = true
}

private struct TicketPreviewReduceMotion: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var ticketIsVisible: Bool {
        get { self[TicketVisibility.self] }
        set { self[TicketVisibility.self] = newValue }
    }

    var ticketPreviewReduceMotion: Bool {
        get { self[TicketPreviewReduceMotion.self] }
        set { self[TicketPreviewReduceMotion.self] = newValue }
    }
}

private struct TicketProgress: Equatable {
    let day: Date
    let goal: Int
    let completed: Int

    init(day: Date, goal: Int, completed: Int) {
        self.day = day
        self.goal = min(10, max(1, goal))
        self.completed = min(self.goal, max(0, completed))
    }

    var state: TicketState { completed == 0 ? .empty : completed == goal ? .golden : .filling }
}

private struct TicketClock: Equatable {
    private(set) var startedAt: Date?
    private var accumulated: TimeInterval = 0

    init(startedAt: Date? = nil) { self.startedAt = startedAt }

    func elapsed(at date: Date) -> TimeInterval {
        accumulated + (startedAt.map { max(0, date.timeIntervalSince($0)) } ?? 0)
    }

    mutating func pause(at date: Date) {
        accumulated = elapsed(at: date)
        startedAt = nil
    }

    mutating func resume(at date: Date) {
        if startedAt == nil { startedAt = date }
    }
}

private struct TicketClaim: Equatable {
    var reduceMotion: Bool
    var clock: TicketClock
    var duration: Double {
        TicketTokens.buildup + (reduceMotion ? TicketTokens.crossfadeDuration : TicketTokens.flipDuration)
            + TicketTokens.settleDuration
    }
}

private struct TicketClaimFrame {
    var angle = 0.0
    var scale = 1.0
    var shake = 0.0
    var flash = 0.0
    var glow = 0.0
    var crossfade: Double?
    var showsGold: Bool { angle >= 90 }

    init(claim: TicketClaim, now: Date) {
        let elapsed = claim.clock.elapsed(at: now)
        let afterPeak = elapsed - TicketTokens.buildup
        let revealTime = claim.reduceMotion ? TicketTokens.crossfadeDuration : TicketTokens.flipDuration
        glow = TicketPhase.smooth((afterPeak - revealTime) / TicketTokens.settleDuration)

        if claim.reduceMotion {
            crossfade = TicketPhase.smooth(afterPeak / revealTime)
        } else if afterPeak < 0 {
            let progress = elapsed / TicketTokens.buildup
            scale += 0.03 * TicketPhase.smooth(progress)
            shake = sin(progress * 6 * .pi) * progress
        } else {
            let progress = min(1, afterPeak / revealTime)
            angle = 360 * TicketPhase.flip(progress)
            scale += 0.03 * (1 - progress) + 0.065 * sin(.pi * progress)
            let flashPhase = afterPeak / TicketTokens.flashDuration
            if flashPhase < 1 { flash = 0.6 * sin(.pi * flashPhase) }
        }
    }
}

private enum TicketPhase {
    static func wave(_ elapsed: Double, period: Double) -> Double {
        (1 - cos(2 * .pi * elapsed / period)) / 2
    }

    static func smooth(_ value: Double) -> Double {
        let t = max(0, min(1, value))
        return t * t * (3 - 2 * t)
    }

    static func flip(_ progress: Double) -> Double {
        guard progress > 0, progress < 1 else { return progress }
        func cubic(_ t: Double, _ first: Double, _ second: Double) -> Double {
            let inverse = 1 - t
            return 3 * inverse * inverse * t * first + 3 * inverse * t * t * second + t * t * t
        }
        var lower = 0.0
        var upper = 1.0
        for _ in 0..<12 {
            let middle = (lower + upper) / 2
            if cubic(middle, 0.3, 0.4) < progress { lower = middle } else { upper = middle }
        }
        return cubic((lower + upper) / 2, 1.4, 1)
    }
}

private struct TicketFace: View {
    let scale: CGFloat
    let style: TicketStyle
    let goal: Int
    let completed: Int
    let golden: Bool
    let strips: CGFloat
    let dateText: String
    let tilt: SIMD2<Float>
    let shine: Float?
    let flash: Double
    let castsShadow: Bool

    private var bleed: CGFloat { TicketTokens.bleed * scale }
    private var shape: TicketShape { TicketShape(bleed: bleed) }
    private var ink: Color { golden ? TicketTokens.goldInk : TicketTokens.paperInk }

    var body: some View {
        let width = TicketTokens.width * scale
        let height = TicketTokens.height * scale
        Rectangle()
            .fill(golden ? AnyShapeStyle(TicketTokens.gold) : AnyShapeStyle(TicketTokens.paper))
            .modifier(TicketMaterialEffect(scale: scale, goal: goal, golden: golden,
                                           strips: style == .mini ? 0 : strips, tilt: tilt, style: style))
            .overlay {
                if style == .mini {
                    GlobeMark(radius: TicketTokens.miniGlobeRadius, scale: scale,
                              strokeScale: TicketTokens.miniGlobeStrokeScale)
                        .foregroundStyle(ink)
                } else {
                    TicketInk(scale: scale, dateText: dateText, golden: golden)
                        .frame(width: width, height: height)
                }
            }
            .overlay {
                if let shine {
                    Rectangle()
                        .fill(.white)
                        .colorEffect(ShaderLibrary.ticketShine(
                            .float4(Float(scale), Float(TicketTokens.bleed),
                                    Float(TicketTokens.height / 2), tan(TicketTokens.shineAngle + tilt.x)),
                            .float2(shine, TicketTokens.shineWidth)
                        ))
                }
            }
            .overlay { if flash > 0 { Rectangle().fill(.white.opacity(flash)) } }
            .frame(width: width + 2 * bleed, height: height + 2 * bleed)
            .clipShape(shape)
            .background {
                if castsShadow {
                    let shadowScale = style == .hero ? scale : scale * TicketTokens.compactShadowScale
                    ZStack {
                        shape.fill(TicketTokens.paper)
                            .shadow(color: golden ? TicketTokens.goldShadow : TicketTokens.paperShadow,
                                    radius: TicketTokens.ambientBlur * shadowScale, y: TicketTokens.ambientY * shadowScale)
                        shape.fill(TicketTokens.paper)
                            .shadow(color: TicketTokens.contactShadow, radius: TicketTokens.contactBlur * shadowScale,
                                    y: TicketTokens.contactY * shadowScale)
                    }
                }
            }
            .frame(width: width, height: height)
    }
}

private struct TicketMaterialEffect: ViewModifier, Animatable {
    let scale: CGFloat
    let goal: Int
    let golden: Bool
    var strips: CGFloat
    let tilt: SIMD2<Float>
    let style: TicketStyle

    var animatableData: CGFloat {
        get { strips }
        set { strips = newValue }
    }

    func body(content: Content) -> some View {
        let gold = TicketTokens.goldColors
        let stops = TicketTokens.goldLocations
        content.colorEffect(ShaderLibrary.ticketMaterial(
            .float2(Float(TicketTokens.width), Float(TicketTokens.height)),
            .float4(Float(scale), Float(TicketTokens.bleed), Float(TicketTokens.edgeAmplitude), Float(TicketTokens.edgeWavelength)),
            .float4(Float(goal), Float(strips), golden ? 1 : 0, style == .hero ? 0 : 1),
            .float4(tilt.x, tilt.y, Float(TicketTokens.stripGap), TicketTokens.edgeElevation),
            .float4(Float(stops[1]), Float(stops[2]), Float(stops[3]), Float(stops[4])),
            .color(gold[0]), .color(gold[1]), .color(gold[2]), .color(gold[3]), .color(gold[4]), .color(gold[5]),
            .color(TicketTokens.goldStain), .color(TicketTokens.paperStain)
        ), isEnabled: style != .mini)
    }
}

private struct TicketInk: View {
    let scale: CGFloat
    let dateText: String
    let golden: Bool

    private var ink: Color { golden ? TicketTokens.goldInk : TicketTokens.paperInk }

    var body: some View {
        let tokens = TicketTokens.self
        ZStack {
            RoundedRectangle(cornerRadius: tokens.borderRadius * scale)
                .stroke(ink.opacity(0.75), lineWidth: tokens.hairline * scale)
                .frame(width: (tokens.width - 2 * tokens.borderInset) * scale,
                       height: (tokens.height - 2 * tokens.borderInset) * scale)
            perforations
            GlobeMark(radius: tokens.topGlobeRadius, scale: scale)
                .position(x: tokens.topGlobe.x * scale, y: tokens.topGlobe.y * scale)
            ForEach(tokens.sideColumns, id: \.self) { x in
                GlobeMark(radius: tokens.sideGlobeRadius, scale: scale)
                    .position(x: x * scale, y: tokens.height * scale / 2)
            }
            // printed into the metal, not laid over it: multiply-blend lets the material's
            // grain and relief shading show through the glyphs, with a letterpressed edge
            line(at: tokens.dateBaseline, tracking: tokens.dateTracking,
                 font: TicketFont.hero(size: tokens.dateSize * scale)) {
                Text(verbatim: dateText)
                    .shadow(color: ink.opacity(0.35), radius: 0, y: -1 * scale)
                    .shadow(color: tokens.relief.opacity(0.7), radius: 0, y: 1.4 * scale)
                    .blendMode(.multiply)
                    .opacity(0.9)
            }
        }
        .foregroundStyle(ink)
        .shadow(color: tokens.relief.opacity(golden ? 0.45 : 0.60),
                radius: 0, y: tokens.reliefOffset * scale)
    }

    private func line(at baseline: CGFloat, tracking: CGFloat = 0, font: Font,
                      @ViewBuilder text: () -> some View) -> some View {
        TicketBaseline(y: baseline * scale, maximumWidth: TicketTokens.inkColumnWidth * scale) {
            text()
                .font(font)
                .tracking(tracking * scale)
                .lineLimit(1)
                .minimumScaleFactor(0.72)
                .accessibilityHidden(true)
        }
    }

    private var perforations: some View {
        Canvas { context, _ in
            let transform = CGAffineTransform(scaleX: scale, y: scale)
            context.fill(TicketPrintGeometry.dots.applying(transform), with: .color(ink))
            context.stroke(TicketPrintGeometry.waves.applying(transform), with: .color(ink),
                           style: StrokeStyle(lineWidth: TicketTokens.hairline * scale, lineCap: .round))
        }
    }
}

private nonisolated enum TicketPrintGeometry {
    static let dots = Path { path in
        let radius = TicketTokens.sideDotRadius
        for x in TicketTokens.sideColumns {
            for y in TicketTokens.sideDotYs {
                path.addEllipse(in: CGRect(x: x - radius, y: CGFloat(y) - radius, width: 2 * radius, height: 2 * radius))
            }
        }
    }

    static let waves = Path { path in
        let range = TicketTokens.sideLineRange
        for x in TicketTokens.sideColumns {
            for side in [-TicketTokens.sideLineOffset, TicketTokens.sideLineOffset] {
                path.move(to: CGPoint(x: x + side, y: range.lowerBound))
                for y in stride(from: range.lowerBound + 1, through: range.upperBound, by: 1) {
                    let offset = TicketTokens.sideLineAmplitude * sin((y - range.lowerBound) / TicketTokens.sideLinePeriodScale)
                    path.addLine(to: CGPoint(x: x + side + offset, y: y))
                }
            }
        }
    }
}

private struct TicketBaseline: Layout {
    let y: CGFloat
    let maximumWidth: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let text = subviews.first else { return }
        let proposal = ProposedViewSize(width: maximumWidth, height: nil)
        let dimensions = text.dimensions(in: proposal)
        text.place(at: CGPoint(x: bounds.midX, y: bounds.minY + y - dimensions[.firstTextBaseline]),
                   anchor: .top, proposal: proposal)
    }
}

private struct TicketRadiance: View {
    let scale: CGFloat
    let glow: Double

    var body: some View {
        ZStack {
            Ellipse()
                .fill(EllipticalGradient(colors: [TicketTokens.glow, .clear]))
                .frame(width: TicketTokens.glowSize.width * scale, height: TicketTokens.glowSize.height * scale)
                .opacity(glow)
            Ellipse()
                .fill(TicketTokens.underglow)
                .frame(width: TicketTokens.underglowSize.width * scale, height: TicketTokens.underglowSize.height * scale)
                .blur(radius: TicketTokens.underglowBlur * scale)
                .offset(y: (TicketTokens.height / 2 + TicketTokens.underglowOffset) * scale)
        }
        .allowsHitTesting(false)
    }
}
