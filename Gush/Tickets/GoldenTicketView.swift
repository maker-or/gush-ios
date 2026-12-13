import SwiftUI

enum TicketState { case empty, filling, golden }
enum TicketStyle { case hero, collection, mini }

/// Home's ticket keeps its gems in sockets cut into it, instead of filling with strips.
struct TicketSockets {
    let layout: TicketGemLayout
    /** the ones still empty, pressed into the paper */
    let empty: Range<Int>
    /** whether a finished day shows as foil (it's still paper while the foil spreads over it) */
    var foiled = true
}

struct GoldenTicketView: View {
    let date: Date
    let goal: Int
    let completed: Int
    let claimedAt: Date?
    var style: TicketStyle = .hero
    var castsShadow = true
    var sockets: TicketSockets?

    @Environment(\.calendar) private var calendar
    @Environment(\.locale) private var locale
    @Environment(\.timeZone) private var timeZone
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.ticketIsVisible) private var hostIsVisible
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    @Environment(\.ticketPreviewReduceMotion) private var previewReduceMotion
    @State private var isPresented = false
    @State private var isInViewport = true
    @Environment(\.conservePower) private var conservePower
    @State private var tilt: Tilt?

    private var progress: TicketProgress {
        TicketProgress(day: calendar.startOfDay(for: date), goal: goal, completed: completed)
    }

    private var reduceMotion: Bool { systemReduceMotion || previewReduceMotion }

    private var isActive: Bool { isPresented && isInViewport && hostIsVisible && scenePhase == .active }
    private var isGolden: Bool { progress.state == .golden && sockets?.foiled != false }
    private var hasMotion: Bool { isActive && !reduceMotion && !conservePower && style == .hero && isGolden }

    var body: some View {
        let dateText = dateText
        return Color.clear
            .aspectRatio(TicketTokens.width / TicketTokens.height, contentMode: .fit)
            .overlay {
                GeometryReader { proxy in
                    let scale = proxy.size.width / TicketTokens.width
                    if scale > 0 {
                        ticket(scale: scale, dateText: dateText)
                    }
                }
                .accessibilityHidden(true)
            }
            .onGeometryChange(for: Bool.self) { proxy in
                guard let viewport = proxy.bounds(of: .scrollView) else { return true }
                let intersection = CGRect(origin: .zero, size: viewport.size).intersection(proxy.frame(in: .scrollView))
                return !intersection.isNull && intersection.width > 0 && intersection.height > 0
            } action: { isInViewport = $0 }
            .onAppear { isPresented = true }
            .onDisappear {
                isPresented = false
                tilt?.stop()
            }
            .onChange(of: hasMotion, initial: true) { _, listen in
                if listen {
                    let sensor = tilt ?? Tilt()
                    sensor.start(maximumAngle: TicketTokens.maximumTilt * .pi / 180)
                    tilt = sensor
                } else {
                    tilt?.stop()
                }
            }
            .accessibilityRepresentation {
                if sockets != nil {
                    accessibilityTitle
                        .accessibilityValue(completed == 1 ? Text("1 Gem") : Text("\(completed) Gems"))
                        .accessibilityIdentifier("sheetDate")
                } else {
                    accessibilityTitle
                }
            }
    }

    private func ticket(scale: CGFloat, dateText: String) -> some View {
        let golden = isGolden
        let lightTilt = (tilt?.lean ?? .zero) * Float(TicketTokens.maximumTilt * .pi / 180)

        return Color.clear
            .frame(width: TicketTokens.width * scale, height: TicketTokens.height * scale)
            .overlay {
                face(scale: scale, dateText: dateText, golden: golden, tilt: lightTilt)
            }
            .background {
                if style == .hero, golden {
                    TicketRadiance(scale: scale, animated: hasMotion)
                }
            }
    }

    private func face(scale: CGFloat, dateText: String, golden: Bool, tilt: SIMD2<Float>) -> some View {
        TicketFace(
            scale: scale, style: style, goal: progress.goal, golden: golden,
            strips: golden || sockets != nil ? 0 : CGFloat(progress.completed), dateText: dateText,
            tilt: tilt, castsShadow: castsShadow, sockets: sockets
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
        if sockets != nil {
            // Home's ticket: golden once the foil is on, with the count kept as its value
            if isGolden, let claimedTime { return Text("Golden Ticket for \(day), claimed at \(claimedTime).") }
            if isGolden { return Text("Golden Ticket for \(day).") }
            return Text("Ticket for \(day), \(progress.completed) of \(progress.goal) Gems.")
        }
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

private struct TicketFace: View {
    let scale: CGFloat
    let style: TicketStyle
    let goal: Int
    let golden: Bool
    let strips: CGFloat
    let dateText: String
    let tilt: SIMD2<Float>
    let castsShadow: Bool
    let sockets: TicketSockets?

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
                    TicketInk(scale: scale, dateText: dateText, golden: golden, sockets: sockets)
                        .frame(width: width, height: height)
                }
            }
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

private struct TicketMaterialEffect: ViewModifier {
    let scale: CGFloat
    let goal: Int
    let golden: Bool
    let strips: CGFloat
    let tilt: SIMD2<Float>
    let style: TicketStyle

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
    let sockets: TicketSockets?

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
            if let sockets {
                gemLetterpress(sockets)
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

    private func gemLetterpress(_ sockets: TicketSockets) -> some View {
        let layout = sockets.layout
        return Canvas { context, _ in
            for index in sockets.empty {
                let span = layout.width * scale
                let rect = CGRect(x: (TicketTokens.width / 2 + layout.offset(for: index)) * scale - span / 2,
                                  y: layout.centerY(for: index) * scale - span / 2,
                                  width: span, height: span)
                let cut = GemCut.socket(at: index).outline(in: rect)
                var recess = context
                recess.clip(to: cut)
                // The interior carries only a faint tone. The paper grain supplies the surface.
                recess.fill(cut, with: .linearGradient(
                    Gradient(colors: [ink.opacity(0.17), ink.opacity(0.05)]),
                    startPoint: CGPoint(x: rect.midX, y: rect.minY),
                    endPoint: CGPoint(x: rect.midX, y: rect.maxY)))
                recess.stroke(cut.offsetBy(dx: 0, dy: -1.15 * scale),
                              with: .color(TicketTokens.relief.opacity(0.80)), lineWidth: 1.45 * scale)
                recess.stroke(cut.offsetBy(dx: 0, dy: 1.05 * scale),
                              with: .color(ink.opacity(0.57)), lineWidth: 1.55 * scale)
            }
        }
        .blendMode(.multiply)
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
    let animated: Bool

    var body: some View {
        ZStack {
            Group {
                if animated {
                    TicketGlow()
                } else {
                    Ellipse().fill(TicketGlow.gradient).opacity(0.75)
                }
            }
            .frame(width: TicketTokens.glowSize.width * scale, height: TicketTokens.glowSize.height * scale)
            Ellipse()
                .fill(TicketTokens.underglow)
                .frame(width: TicketTokens.underglowSize.width * scale, height: TicketTokens.underglowSize.height * scale)
                .blur(radius: TicketTokens.underglowBlur * scale)
                .offset(y: (TicketTokens.height / 2 + TicketTokens.underglowOffset) * scale)
        }
        .allowsHitTesting(false)
    }
}

/// The ticket and the grid both sit under masks. Animating a SwiftUI opacity inside
/// that stack redraws the mask every frame. Let the compositor pulse one static image.
private struct TicketGlow: UIViewRepresentable {
    static let gradient = EllipticalGradient(colors: [TicketTokens.glow, .clear])

    private struct Artwork: View {
        var body: some View {
            Ellipse().fill(TicketGlow.gradient)
                .frame(width: TicketTokens.glowSize.width, height: TicketTokens.glowSize.height)
        }
    }

    private static let image: UIImage? = {
        let renderer = ImageRenderer(content: Artwork())
        // A softly fading ellipse only needs a small texture, even on a Retina display.
        renderer.scale = 0.25
        return renderer.uiImage
    }()

    func makeUIView(context: Context) -> UIImageView {
        let view = UIImageView(image: Self.image)
        view.layer.opacity = 0.75
        let pulse = CABasicAnimation(keyPath: "opacity")
        pulse.fromValue = 0.75
        pulse.toValue = 1
        pulse.duration = TicketTokens.glowPeriod / 2
        pulse.autoreverses = true
        pulse.repeatCount = .infinity
        pulse.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        view.layer.add(pulse, forKey: "glow")
        return view
    }

    func updateUIView(_ view: UIImageView, context: Context) {}
}
