import SwiftUI

/**
 * Which look stickers are drawn in. The toy look is on; launch with `-stickerStyle classic` to see
 * the ten older materials again (they're kept, untouched, until the toy look is settled).
 */
nonisolated enum StickerLook {
    static let toy = UserDefaults.standard.string(forKey: "stickerStyle") != "classic"
}

/**
 * A sticker in Home's cartoon look, the same material as the streak ticket and the chest: a thick
 * bright rim round a sunken face, shaded from inside, with the words printed in fat rounded capitals.
 * Tip the phone and the shade inside shifts. Every older kind draws this way while the toy look is on:
 * its material picks the shape, its words pick the colours, so the same words always look the same.
 */
struct ToySticker: View {
    let kind: StickerKind
    let width: CGFloat
    var lean: SIMD2<Float> = .zero
    /** set for a sticker that isn't open yet: a plain grey ticket, the same for every sticker */
    var blank: BlankLook?

    var body: some View {
        let size = CGSize(width: width, height: width / ToyArt.aspect(kind, blank: blank != nil))
        let shape = blank == nil ? ToyArt.shape(kind) : .ticket
        let colors = blank.map(ToyArt.blankColors) ?? ToyArt.colors(kind)
        let rim = max(3, size.height * 0.085)
        // the light stays put, so the shade inside falls away from the way the phone tips
        let fall = CGSize(width: (0.04 - CGFloat(lean.x) * 0.06) * size.height,
                          height: (0.03 - CGFloat(lean.y) * 0.06) * size.height)
        ZStack {
            // the sticker's thickness, showing under its lower edge
            shape.fill(colors.edge).offset(y: size.height * 0.045)
            shape.fill(colors.rim.shadow(.inner(color: colors.edge.opacity(0.7), radius: rim * 0.35, y: rim * 0.2)))
            ToyInset(shape: shape, amount: rim)
                .fill(colors.face
                    .shadow(.inner(color: colors.shade.opacity(0.5), radius: rim * 0.9))
                    .shadow(.inner(color: colors.shade.opacity(0.65), radius: rim, x: fall.width, y: fall.height)))
            if blank == nil {
                words(size: size, rim: rim, colors: colors, shape: shape)
            }
        }
        .frame(width: size.width, height: size.height)
    }

    private func words(size: CGSize, rim: CGFloat, colors: ToyArt.Colors, shape: ToyShape) -> some View {
        let lines = ToyArt.lines(kind)
        let face = shape.faceRect(in: CGRect(origin: .zero, size: size)).insetBy(dx: rim * 1.6, dy: rim * 1.2)
        let fontSize = face.height / (CGFloat(lines.count) * 1.05)
        return Text(lines.joined(separator: "\n"))
            .font(.system(size: fontSize, weight: .black, design: .rounded))
            .tracking(-fontSize * 0.02)
            .multilineTextAlignment(.center)
            .lineLimit(lines.count)
            .minimumScaleFactor(0.2)
            .foregroundStyle(colors.ink.shadow(.drop(color: colors.shade.opacity(0.6), radius: 0, y: fontSize * 0.05)))
            .frame(width: face.width, height: face.height)
            .position(x: face.midX, y: face.midY)
            .accessibilityHidden(true)
    }
}

/** the toy look's shapes, colours and wording for each sticker */
nonisolated enum ToyArt {
    struct Colors {
        let rim: Color
        let face: Color
        let shade: Color
        let ink: Color
        /** the darker edge under it: its thickness */
        let edge: Color
    }

    private static let gold = Color(red: 1.0, green: 0.79, blue: 0.0)
    private static let goldEdge = Color(red: 0.80, green: 0.55, blue: 0.0)
    private static let cream = Color(red: 1.0, green: 0.97, blue: 0.86)

    /** rim and face pairs, all gold-rimmed like the ticket and the chest, so a page of them reads as a set */
    static let palette: [Colors] = [
        // green, like the ticket
        Colors(rim: gold, face: Color(red: 0.05, green: 0.62, blue: 0.27), shade: Color(red: 0.01, green: 0.36, blue: 0.14),
               ink: gold, edge: goldEdge),
        // brown wood, like the chest
        Colors(rim: gold, face: Color(red: 0.69, green: 0.34, blue: 0.16), shade: Color(red: 0.36, green: 0.15, blue: 0.04),
               ink: gold, edge: goldEdge),
        // tomato red
        Colors(rim: gold, face: Color(red: 0.93, green: 0.25, blue: 0.20), shade: Color(red: 0.58, green: 0.08, blue: 0.06),
               ink: cream, edge: goldEdge),
        // sky blue
        Colors(rim: gold, face: Color(red: 0.13, green: 0.55, blue: 0.96), shade: Color(red: 0.04, green: 0.27, blue: 0.62),
               ink: cream, edge: goldEdge),
        // bubblegum pink
        Colors(rim: gold, face: Color(red: 1.0, green: 0.42, blue: 0.62), shade: Color(red: 0.70, green: 0.14, blue: 0.34),
               ink: cream, edge: goldEdge),
        // orange
        Colors(rim: gold, face: Color(red: 1.0, green: 0.52, blue: 0.10), shade: Color(red: 0.70, green: 0.27, blue: 0.0),
               ink: cream, edge: goldEdge),
    ]

    /** a sealed sticker: grey, the rim turning gold as it fills, then all gold once it's ready */
    static func blankColors(_ look: BlankLook) -> Colors {
        let grey = Color(white: 0.80)
        return Colors(rim: look.ready ? gold : grey, face: Color(white: 0.87), shade: Color(white: 0.55),
                      ink: .clear, edge: look.ready ? goldEdge : Color(white: 0.66))
    }

    static func colors(_ kind: StickerKind) -> Colors {
        palette[Int(stableHash(kind.key) % UInt64(palette.count))]
    }

    /** each older material keeps a shape of its own, so the generator's choice still shows */
    static func shape(_ kind: StickerKind) -> ToyShape {
        switch kind {
        case .label, .arcade: .ticket
        case .candy, .collage: .pill
        case .pixel, .texts: .bubble
        case .diecut, .disc: .badge
        case .badge, .chrome: .banner
        }
    }

    /** the words, in capitals, broken into the lines the older materials marked with "|" */
    static func lines(_ kind: StickerKind) -> [String] {
        let words: String = switch kind {
        case let .candy(w), let .label(w), let .diecut(w), let .pixel(w), let .disc(w), let .badge(w),
             let .collage(w), let .texts(w), let .arcade(w): w
        case let .chrome(block, script): "\(block)|\(script)"
        }
        let lines = words.uppercased().split(separator: "|").map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        guard lines.count == 1, let only = lines.first, only.count > 9, only.contains(" ") else {
            return lines.isEmpty ? [" "] : lines
        }
        // one long line: break it at the space nearest the middle
        let spaces = only.indices.filter { only[$0] == " " }
        let middle = only.index(only.startIndex, offsetBy: only.count / 2)
        let cut = spaces.min { abs(only.distance(from: $0, to: middle)) < abs(only.distance(from: $1, to: middle)) }!
        return [String(only[..<cut]), String(only[only.index(after: cut)...])]
    }

    /** width over height: room for the longest line at the size the lines allow */
    static func aspect(_ kind: StickerKind, blank: Bool = false) -> CGFloat {
        if blank { return 1.5 }
        let lines = lines(kind)
        let longest = CGFloat(lines.map(\.count).max() ?? 1)
        let text = (longest * 0.62 + 1.4) / (CGFloat(lines.count) * 1.05 + 0.9)
        let shape = shape(kind)
        let stretch: CGFloat = switch shape {
        case .bubble: 0.88 // the tail takes some height
        case .banner: 1.18 // the forked ends take some width
        case .pill: 1.1
        case .ticket, .badge: 1
        }
        return min(2.8, max(shape == .badge ? 1 : 1.2, text * stretch))
    }

    /** FNV-1a: the same words give the same colour on every launch (Swift's own hash changes) */
    private static func stableHash(_ text: String) -> UInt64 {
        text.utf8.reduce(14_695_981_039_346_656_037) { ($0 ^ UInt64($1)) &* 1_099_511_628_211 }
    }
}

/** the toy look's five outlines */
nonisolated enum ToyShape: Shape {
    /** stepped corners, like the streak ticket */
    case ticket
    case pill
    /** a speech bubble with a tail at the lower left */
    case bubble
    /** an octagon, like the chest's lock */
    case badge
    /** a ribbon with forked ends */
    case banner

    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        switch self {
        case .ticket:
            let notch = CGSize(width: h * 0.13, height: h * 0.15)
            return SteppedTicket(notch: notch, radius: h * 0.06).path(in: rect)
        case .pill:
            return Capsule().path(in: rect)
        case .bubble:
            let body = CGRect(x: rect.minX, y: rect.minY, width: w, height: h * 0.8)
            var tail = Path()
            tail.move(to: CGPoint(x: rect.minX + w * 0.16, y: body.maxY - 2))
            tail.addLine(to: CGPoint(x: rect.minX + w * 0.1, y: rect.maxY))
            tail.addLine(to: CGPoint(x: rect.minX + w * 0.36, y: body.maxY - 2))
            tail.closeSubpath()
            return Path(roundedRect: body, cornerRadius: min(w, body.height) * 0.3, style: .continuous).union(tail)
        case .badge:
            let cut = min(w, h) * 0.26
            return Self.rounded([
                CGPoint(x: rect.minX + cut, y: rect.minY), CGPoint(x: rect.maxX - cut, y: rect.minY),
                CGPoint(x: rect.maxX, y: rect.minY + cut), CGPoint(x: rect.maxX, y: rect.maxY - cut),
                CGPoint(x: rect.maxX - cut, y: rect.maxY), CGPoint(x: rect.minX + cut, y: rect.maxY),
                CGPoint(x: rect.minX, y: rect.maxY - cut), CGPoint(x: rect.minX, y: rect.minY + cut),
            ], radius: min(w, h) * 0.08)
        case .banner:
            let fork = h * 0.3
            return Self.rounded([
                CGPoint(x: rect.minX, y: rect.minY), CGPoint(x: rect.maxX, y: rect.minY),
                CGPoint(x: rect.maxX - fork, y: rect.midY), CGPoint(x: rect.maxX, y: rect.maxY),
                CGPoint(x: rect.minX, y: rect.maxY), CGPoint(x: rect.minX + fork, y: rect.midY),
            ], radius: h * 0.07)
        }
    }

    /** where the words go: the shape's middle, clear of its tail, forks and corners */
    func faceRect(in rect: CGRect) -> CGRect {
        let w = rect.width, h = rect.height
        return switch self {
        case .ticket: rect.insetBy(dx: h * 0.1, dy: 0)
        case .pill: rect.insetBy(dx: h * 0.22, dy: 0)
        case .bubble: CGRect(x: rect.minX, y: rect.minY, width: w, height: h * 0.8)
        case .badge: rect.insetBy(dx: min(w, h) * 0.06, dy: min(w, h) * 0.04)
        case .banner: rect.insetBy(dx: h * 0.3, dy: 0)
        }
    }

    /** a polygon whose every corner is softly rounded */
    private static func rounded(_ p: [CGPoint], radius: CGFloat) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: (p[p.count - 1].x + p[0].x) / 2, y: (p[p.count - 1].y + p[0].y) / 2))
        for i in p.indices {
            path.addArc(tangent1End: p[i], tangent2End: p[(i + 1) % p.count], radius: radius)
        }
        path.closeSubpath()
        return path
    }
}

/** a shape shrunk evenly by `amount` all round: the sunken face inside the rim */
nonisolated struct ToyInset: Shape {
    let shape: ToyShape
    let amount: CGFloat

    func path(in rect: CGRect) -> Path {
        let outline = shape.path(in: rect)
        return outline.subtracting(outline.strokedPath(StrokeStyle(lineWidth: amount * 2, lineJoin: .round)))
    }
}
