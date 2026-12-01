import SwiftUI

/**
 * The blanks' colours: a checker of two near shades inside a die-cut edge. Themed to the surface
 * the stickers are stuck on, so each blank looks like it belongs there.
 */
struct BlankPalette {
    let light: Color
    let cell: Color
    let edge: Color
    /** a deep shade of the surface underneath, for every shadow: never plain grey */
    let shade: Color

    /** the plain grey blank, for anywhere that isn't a sheet (the reveal's card back) */
    static let plain = BlankPalette(light: Color(white: 0.965), cell: Color(white: 0.89),
                                    edge: Color(white: 0.79), shade: Color(white: 0.3))

    /**
     * On a cutting mat, tinted from the mat's own colour: light mats get pale sheets with an edge
     * in a mid tint; dark mats get sheets only a little lighter than the mat.
     */
    static func mat(_ rgb: Int) -> BlankPalette {
        let c = [Double((rgb >> 16) & 255), Double((rgb >> 8) & 255), Double(rgb & 255)].map { $0 / 255 }
        func toward(_ amount: Double) -> Color {
            let m = c.map { $0 + (1 - $0) * amount }
            return Color(.sRGB, red: m[0], green: m[1], blue: m[2])
        }
        func darker(_ amount: Double) -> Color {
            let m = c.map { $0 * (1 - amount) }
            return Color(.sRGB, red: m[0], green: m[1], blue: m[2])
        }
        if MatColor.luminance(rgb) < 0.179 {
            return BlankPalette(light: toward(0.22), cell: toward(0.12), edge: toward(0.34), shade: darker(0.6))
        }
        return BlankPalette(light: toward(0.86), cell: toward(0.7), edge: toward(0.45), shade: darker(0.5))
    }

    /** On the sky: solid paper, never glass. */
    enum Sky: String, CaseIterable {
        case cloud, blue, peach

        var palette: BlankPalette {
            let shade = Color(red: 30 / 255, green: 70 / 255, blue: 110 / 255)
            switch self {
            case .cloud: return BlankPalette(light: .white, cell: Self.hex(0xDCEBF7), edge: Self.hex(0xF2F8FD), shade: shade)
            case .blue: return BlankPalette(light: Self.hex(0xE6F1FB), cell: Self.hex(0xB5D4F4), edge: .white, shade: shade)
            case .peach: return BlankPalette(light: Self.hex(0xFFF4EA), cell: Self.hex(0xFFDCC2), edge: .white, shade: shade)
            }
        }

        var next: Sky { Self.allCases[(Self.allCases.firstIndex(of: self)! + 1) % Self.allCases.count] }

        private static func hex(_ rgb: Int) -> Color { MatColor.color(rgb) }
    }
}

/**
 * How a blank sits on its surface (being tried out: tap a blank on Home to step through them).
 * Shadows are never grey: they're a deep shade of the surface itself, so the blank blends in.
 */
enum BlankDepth: String, CaseIterable {
    /** inner shadows on the edge and round the checker, nothing outside: printed into the surface */
    case blend
    /** blend, plus a soft contact shadow in the surface's shade */
    case settled
    /** the checker sunk deeper, the edge catching light along its bottom: pressed in */
    case pressed
    /** just lying on top: a drop shadow in the surface's shade */
    case lifted
    /** no shadows at all */
    case flat
    /** glass: the surface shows blurred through, the checker half see-through */
    case glass
    /** clear glass: barely there, the checker a whisper on it */
    case clearGlass
    /** glass tinted with the blank's own edge colour */
    case tintedGlass
    /** frosted: a blurred pane of the surface, the checker printed on it */
    case frosted
    /** glass with only the checker's darker squares on it */
    case glassCells

    var isGlass: Bool { [.glass, .clearGlass, .tintedGlass, .frosted, .glassCells].contains(self) }

    var next: BlankDepth { Self.allCases[(Self.allCases.firstIndex(of: self)! + 1) % Self.allCases.count] }
}

/** One blank: a checker inside a thick die-cut edge, in its shape. Nothing written on it. */
struct BlankSheet: View {
    let side: CGFloat
    var palette: BlankPalette = .plain
    var depth: BlankDepth = .flat
    var shape: BlankShape = .square

    var body: some View {
        if depth.isGlass { glassBody } else { solidBody }
    }

    private var outer: AnyShape { shape.shape }
    /** the checker's part: the shape drawn in from the edge */
    private var inner: AnyShape { AnyShape(shape.shape.scale(0.86)) }

    @ViewBuilder
    private var glassBody: some View {
        let face = checker(lightToo: depth != .glassCells)
            .clipShape(inner)
            .frame(width: side, height: side)
        // Glass built from system materials: .glassEffect drew each pane about half as big again as
        // the blank under the rotation and positioning Home uses, so the panes are made by hand
        let rim = outer
            .stroke(LinearGradient(colors: [.white.opacity(0.85), .white.opacity(0.15), .white.opacity(0.5)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    style: StrokeStyle(lineWidth: max(2, side * 0.028), lineJoin: .round))
            .clipShape(outer)
        let sheen = outer.fill(LinearGradient(colors: [.white.opacity(0.35), .clear, .clear, .white.opacity(0.12)],
                                              startPoint: .topLeading, endPoint: .bottomTrailing))
        let shadow = palette.shade.opacity(0.22)
        switch depth {
        case .glass:
            face.opacity(0.6)
                .background { ZStack { outer.fill(.thinMaterial); sheen } }
                .overlay { rim }
                .shadow(color: shadow, radius: side * 0.03, y: side * 0.015)
        case .clearGlass:
            face.opacity(0.35)
                .background { ZStack { outer.fill(.ultraThinMaterial).opacity(0.7); sheen } }
                .overlay { rim }
                .shadow(color: shadow.opacity(0.6), radius: side * 0.02, y: side * 0.01)
        case .tintedGlass:
            face.opacity(0.7)
                .background { ZStack { outer.fill(.ultraThinMaterial); outer.fill(palette.edge.opacity(0.45)); sheen } }
                .overlay { rim }
                .shadow(color: shadow, radius: side * 0.03, y: side * 0.015)
        case .glassCells:
            face.opacity(0.9)
                .background { ZStack { outer.fill(.thinMaterial); sheen } }
                .overlay { rim }
                .shadow(color: shadow, radius: side * 0.03, y: side * 0.015)
        default:
            face.opacity(0.8)
                .background(.regularMaterial, in: outer)
                .overlay { outer.stroke(.white.opacity(0.5), lineWidth: max(2, side * 0.02)).clipShape(outer) }
                .shadow(color: shadow, radius: side * 0.02, y: side * 0.01)
        }
    }

    @ViewBuilder
    private var solidBody: some View {
        let shade = palette.shade
        ZStack {
            switch depth {
            case .blend, .settled:
                outer.fill(palette.edge.shadow(.inner(color: shade.opacity(0.45), radius: side * 0.022, x: 0, y: side * 0.01)))
            case .pressed:
                outer.fill(palette.edge
                    .shadow(.inner(color: shade.opacity(0.5), radius: side * 0.03, x: 0, y: side * 0.018))
                    .shadow(.inner(color: .white.opacity(0.45), radius: side * 0.012, x: 0, y: -side * 0.01)))
            default:
                outer.fill(palette.edge)
            }
            checker(lightToo: true)
                .clipShape(inner)
                .overlay {
                    // the well the checker sits in, shaded from its top edge
                    if depth != .flat && depth != .lifted {
                        inner
                            .stroke(shade.opacity(depth == .pressed ? 0.42 : 0.26), lineWidth: side * 0.05)
                            .offset(y: side * (depth == .pressed ? 0.014 : 0.008))
                            .blur(radius: side * (depth == .pressed ? 0.022 : 0.016))
                            .clipShape(inner)
                    }
                }
        }
        .frame(width: side, height: side)
        .shadow(color: depth == .settled ? shade.opacity(0.28) : depth == .lifted ? shade.opacity(0.38) : .clear,
                radius: side * (depth == .lifted ? 0.04 : 0.015),
                x: 0, y: side * (depth == .lifted ? 0.03 : 0.008))
    }

    private func checker(lightToo: Bool) -> some View {
        Canvas { gc, size in
            if lightToo { gc.fill(Path(CGRect(origin: .zero, size: size)), with: .color(palette.light)) }
            let cells = 9
            let cell = size.width / CGFloat(cells)
            var dark = Path()
            for row in 0..<cells {
                for column in 0..<cells where (row + column).isMultiple(of: 2) {
                    dark.addRect(CGRect(x: CGFloat(column) * cell, y: CGFloat(row) * cell, width: cell, height: cell))
                }
            }
            gc.fill(dark, with: .color(palette.cell))
        }
    }
}

/**
 * The shapes the day's blanks come in: four things you say, one for each moment of the day (the
 * same moment always gets the same shape, whatever sticker it turns into). A plain rounded square
 * for anywhere else.
 */
enum BlankShape: CaseIterable {
    /** a chat bubble, its tail at the bottom left */
    case chat
    /** a round bubble, tail low on the left */
    case round
    /** a thought cloud with its little trailing puff */
    case thought
    /** a shout: a spiky burst */
    case shout
    case square

    /** the shape for the day's nth moment */
    static func moment(_ index: Int) -> BlankShape { [.chat, .round, .thought, .shout][index % 4] }

    var shape: AnyShape {
        switch self {
        default: AnyShape(SayShape(kind: self))
        }
    }
}

/**
 * The speech shapes, drawn on a 72-unit grid centred in the frame (so -36 to 36 either way), the
 * same grid the designs were drawn on.
 */
private struct SayShape: Shape {
    let kind: BlankShape

    func path(in rect: CGRect) -> Path {
        let u = min(rect.width, rect.height) / 72
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: rect.midX + x * u, y: rect.midY + y * u) }
        func circle(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat) -> Path {
            Path(ellipseIn: CGRect(x: rect.midX + (x - r) * u, y: rect.midY + (y - r) * u, width: 2 * r * u, height: 2 * r * u))
        }
        switch kind {
        case .chat:
            var b = Path()
            b.addRoundedRect(in: CGRect(origin: p(-33, -31), size: CGSize(width: 66 * u, height: 52 * u)),
                             cornerSize: CGSize(width: 14 * u, height: 14 * u), style: .continuous)
            var tail = Path()
            tail.move(to: p(-14, 14)); tail.addLine(to: p(-22, 34)); tail.addLine(to: p(2, 18)); tail.closeSubpath()
            return b.union(tail)
        case .round:
            let body = Path(ellipseIn: CGRect(origin: p(-33, -30), size: CGSize(width: 66 * u, height: 58 * u)))
            var tail = Path()
            tail.move(to: p(-26, 6)); tail.addLine(to: p(-34, 34)); tail.addLine(to: p(-8, 22)); tail.closeSubpath()
            return body.union(tail)
        case .thought:
            var cloud = circle(-18, -4, 14)
            for (x, y, r) in [(-4, -14, 17.0), (15, -11, 15.0), (22, 5, 12.0), (5, 12, 15.0), (-14, 11, 12.0)] as [(CGFloat, CGFloat, CGFloat)] {
                cloud = cloud.union(circle(x, y, r))
            }
            return cloud.union(circle(-24, 27, 5.5)).union(circle(-31, 34, 3))
        case .shout:
            var star = Path()
            let points = 11
            for i in 0..<(points * 2) {
                let t = Double(i) * .pi / Double(points) - .pi / 2
                let r: CGFloat = i.isMultiple(of: 2) ? 35 : 25
                let pt = p(r * CGFloat(cos(t)), r * CGFloat(sin(t)))
                if i == 0 { star.move(to: pt) } else { star.addLine(to: pt) }
            }
            star.closeSubpath()
            // round the spikes a little, like a die-cut would
            return star.strokedPath(StrokeStyle(lineWidth: 4 * u, lineJoin: .round)).union(star)
        case .square:
            return Path(roundedRect: rect, cornerRadius: rect.width * 0.17, style: .continuous)
        }
    }
}

/**
 * A moment still to talk: one blank, on the mat where its sticker will go. Every blank is the same,
 * whatever it'll become. It stays still.
 */
struct BlankSlot: View {
    let side: CGFloat
    let palette: BlankPalette
    var shape: BlankShape = .square

    @AppStorage("blankDepth") private var depth = BlankDepth.blend

    var body: some View {
        BlankSheet(side: side, palette: palette, depth: depth, shape: shape)
            .contentShape(.rect)
            // while the look is being chosen: tap any blank to try the next
            .onTapGesture { withAnimation(.smooth(duration: 0.25)) { depth = depth.next } }
            .accessibilityElement()
            .accessibilityLabel("A moment still to talk")
    }
}
