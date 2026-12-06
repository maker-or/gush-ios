import SwiftUI

enum HomeSurface: String, CaseIterable, Identifiable {
    case wall, dusk, mat, sky

    var id: Self { self }

    var title: String {
        switch self {
        case .wall: "Whitewashed wall"
        case .dusk: "Dusk"
        case .mat: "Cutting mat"
        case .sky: "Sky"
        }
    }

    func colorScheme(matColor: Int) -> ColorScheme {
        self == .mat && MatColor.luminance(matColor) < 0.179 ? .dark : .light
    }
}

enum MatColor {
    static let green = 0x85A47A
    static let swatches: [(name: String, rgb: Int)] = [
        ("Green", green), ("Sand", 0xD8C5A0), ("Peach", 0xE1A88E), ("Lilac", 0xB7A6CE),
        ("Powder blue", 0x9DBDD2), ("Forest", 0x34584D), ("Indigo", 0x434F79), ("Charcoal", 0x404448)
    ]

    static func color(_ rgb: Int) -> Color {
        let (red, green, blue) = components(rgb)
        return Color(.sRGB, red: red, green: green, blue: blue)
    }

    static func luminance(_ rgb: Int) -> Double {
        let (red, green, blue) = components(rgb)
        func linear(_ channel: Double) -> Double {
            channel <= 0.04045 ? channel / 12.92 : pow((channel + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
    }

    private static func components(_ rgb: Int) -> (Double, Double, Double) {
        (Double((rgb >> 16) & 255) / 255, Double((rgb >> 8) & 255) / 255, Double(rgb & 255) / 255)
    }
}

struct HomeSurfaceBackground: View {
    let surface: HomeSurface
    let matColor: Int

    var body: some View {
        Group {
            switch surface {
            case .wall:
                WhitewashedPosterWall()
            case .dusk:
                GushBackground()
            case .mat:
                MatBackground(
                    color: MatColor.color(matColor),
                    ink: HomeSurface.mat.colorScheme(matColor: matColor) == .dark
                        ? Color(red: 1, green: 0.97, blue: 0.83)
                        : Color(red: 0.08, green: 0.19, blue: 0.13)
                )
            case .sky:
                Color(red: 0.68, green: 0.81, blue: 0.92)
                    .overlay {
                        GeometryReader { geometry in
                            Image(.homeSky)
                                .resizable()
                                .scaledToFill()
                                .frame(width: geometry.size.width, height: geometry.size.height)
                                .clipped()
                        }
                    }
                    .overlay {
                        LinearGradient(
                            stops: [.init(color: .white.opacity(0.25), location: 0),
                                    .init(color: .clear, location: 0.42),
                                    .init(color: .white.opacity(0.35), location: 1)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    }
                    .overlay(Color.black.opacity(0.12))
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/**
 * A warm whitewashed poster wall: old wheatpasted bills and random Gush stickers from days past,
 * painted over with a milky whitewash veil so they still show faintly behind today's fresh stack.
 */
struct WhitewashedPosterWall: View {
    private struct GhostSticker: Identifiable {
        let id: Int
        let kind: StickerKind
        let x: CGFloat
        let y: CGFloat
        let width: CGFloat
        let rotation: Double
    }

    private static let wallPaper = Color(red: 0.955, green: 0.945, blue: 0.922)

    private static let ghosts: [GhostSticker] = [
        GhostSticker(id: 0, kind: .label("late|pasta"), x: 0.13, y: 0.16, width: 0.27, rotation: -13),
        GhostSticker(id: 1, kind: .diecut("I ♥ SUN"), x: 0.10, y: 0.32, width: 0.25, rotation: 9),
        GhostSticker(id: 2, kind: .disc("daydream"), x: 0.88, y: 0.23, width: 0.21, rotation: -11),
        GhostSticker(id: 3, kind: .chrome(block: "window", script: "seat"), x: 0.82, y: 0.37, width: 0.24, rotation: 7),
        GhostSticker(id: 4, kind: .texts("omw|still here"), x: 0.11, y: 0.51, width: 0.27, rotation: -7),
        GhostSticker(id: 5, kind: .collage("no|notes"), x: 0.88, y: 0.50, width: 0.24, rotation: 12),
        GhostSticker(id: 6, kind: .pixel("brb!"), x: 0.13, y: 0.71, width: 0.22, rotation: 8),
        GhostSticker(id: 7, kind: .badge("so good"), x: 0.86, y: 0.68, width: 0.22, rotation: -9),
        GhostSticker(id: 8, kind: .arcade("high|score"), x: 0.17, y: 0.89, width: 0.24, rotation: -6),
        GhostSticker(id: 9, kind: .candy("golden hour"), x: 0.83, y: 0.89, width: 0.26, rotation: 11),
    ]

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let thumbnail = w < 100

            ZStack {
                Self.wallPaper

                // Faded posters pasted on the wall underneath the whitewash
                Image(.posterWall)
                    .resizable()
                    .scaledToFill()
                    .frame(width: w, height: h)
                    .clipped()
                    .saturation(0.45)
                    .contrast(0.75)
                    .opacity(0.48)

                // Old random stickers left on the wall, muted and whitewashed
                if !thumbnail {
                    ZStack {
                        ForEach(Self.ghosts) { item in
                            StickerView(kind: item.kind, width: w * item.width, lift: 0)
                                .rotationEffect(.degrees(item.rotation))
                                .position(x: w * item.x, y: h * item.y)
                        }
                    }
                    .compositingGroup()
                    .saturation(0.38)
                    .blur(radius: 0.5)
                    .opacity(0.24)
                }

                // Uneven milky whitewash coat + soft center halo so fresh stickers pop
                LinearGradient(
                    colors: [
                        Self.wallPaper.opacity(0.40),
                        Self.wallPaper.opacity(0.56),
                        Self.wallPaper.opacity(0.46),
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                RadialGradient(
                    colors: [Self.wallPaper.opacity(0.52), .clear],
                    center: UnitPoint(x: 0.5, y: 0.54),
                    startRadius: w * 0.08,
                    endRadius: w * 0.58
                )
            }
            .frame(width: w, height: h)
        }
    }
}

private struct MatBackground: View {
    let color: Color
    let ink: Color

    var body: some View {
        color
            .overlay {
                LinearGradient(colors: [.white.opacity(0.11), .clear, .black.opacity(0.09)],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
            }
            .overlay {
                Canvas { context, size in
                    // Staggered, irregular flecks give the mat a fine rubber texture.
                    var light = Path()
                    var dark = Path()
                    let columns = Int(size.width / 4) + 1
                    let rows = Int(size.height / 4) + 1
                    var seed: UInt32 = 43
                    for row in 0..<rows {
                        for column in 0..<columns {
                            seed = 1_664_525 &* seed &+ 1_013_904_223
                            let x = CGFloat(column * 4) + CGFloat(seed >> 30)
                            let y = CGFloat(row * 4) + CGFloat((seed >> 26) & 3)
                            let width = (seed & 16) == 0 ? 0.7 : 1.1
                            let grain = CGRect(x: x, y: y, width: width, height: 0.65)
                            if (seed & 32) == 0 {
                                light.addEllipse(in: grain)
                            } else {
                                dark.addEllipse(in: grain)
                            }
                        }
                    }
                    context.fill(light, with: .color(.white.opacity(0.21)))
                    context.fill(dark, with: .color(.black.opacity(0.15)))
                }
            }
            .overlay {
                CuttingMatGrid(ink: ink)
            }
    }
}

private struct CuttingMatGrid: View {
    let ink: Color

    var body: some View {
        Canvas { context, size in
            let thumbnail = size.width < 100
            let step: CGFloat = thumbnail ? 8 : 27
            let margin: CGFloat = thumbnail ? 5 : 14
            let top: CGFloat = thumbnail ? 5 : 62
            let bottom: CGFloat = thumbnail ? 5 : 26
            let columns = max(0, Int((size.width - margin * 2) / step))
            let rows = max(0, Int((size.height - top - bottom) / step))
            guard columns > 0, rows > 0 else { return }

            let grid = CGRect(
                x: (size.width - CGFloat(columns) * step) / 2,
                y: top,
                width: CGFloat(columns) * step,
                height: CGFloat(rows) * step
            )

            var minor = Path()
            var major = Path()
            var ticks = Path()
            for column in 1..<columns {
                let x = grid.minX + CGFloat(column) * step
                let start = CGPoint(x: x, y: grid.minY)
                let end = CGPoint(x: x, y: grid.maxY)
                if column.isMultiple(of: 5) {
                    major.move(to: start)
                    major.addLine(to: end)
                } else {
                    minor.move(to: start)
                    minor.addLine(to: end)
                }
            }
            for row in 1..<rows {
                let y = grid.minY + CGFloat(row) * step
                let start = CGPoint(x: grid.minX, y: y)
                let end = CGPoint(x: grid.maxX, y: y)
                if row.isMultiple(of: 5) {
                    major.move(to: start)
                    major.addLine(to: end)
                } else {
                    minor.move(to: start)
                    minor.addLine(to: end)
                }
            }

            context.stroke(minor, with: .color(ink.opacity(0.23)), lineWidth: 0.55)
            context.stroke(major, with: .color(ink.opacity(0.33)), lineWidth: 0.8)
            context.stroke(Path(grid), with: .color(ink.opacity(0.55)), lineWidth: 0.85)
            guard !thumbnail else { return }

            for mark in 0...(columns * 4) {
                let x = grid.minX + CGFloat(mark) * step / 4
                let length = tickLength(mark)
                for (y, direction) in [(grid.minY, -1.0), (grid.maxY, 1.0)] {
                    ticks.move(to: CGPoint(x: x, y: y))
                    ticks.addLine(to: CGPoint(x: x, y: y + length * direction))
                }
                if mark.isMultiple(of: 4) {
                    draw("\(mark / 4)", at: CGPoint(x: x, y: grid.minY - 11), in: context)
                }
            }
            for mark in 0...(rows * 4) {
                let y = grid.minY + CGFloat(mark) * step / 4
                let length = tickLength(mark)
                for (x, direction) in [(grid.minX, -1.0), (grid.maxX, 1.0)] {
                    ticks.move(to: CGPoint(x: x, y: y))
                    ticks.addLine(to: CGPoint(x: x + length * direction, y: y))
                }
                if mark > 0, mark.isMultiple(of: 8) {
                    draw("\(mark / 4)", at: CGPoint(x: grid.minX - 8, y: y - 5), in: context)
                }
            }
            context.stroke(ticks, with: .color(ink.opacity(0.55)), lineWidth: 0.55)

            let corner = CGPoint(x: grid.maxX, y: grid.maxY)
            let span = min(grid.width, grid.height) * 0.42
            for degrees in [30, 45, 60] {
                let angle = Double(degrees) * .pi / 180
                let end = CGPoint(x: corner.x - span * cos(angle), y: corner.y - span * sin(angle))
                let guide = Path { path in
                    path.move(to: corner)
                    path.addLine(to: end)
                }
                context.stroke(guide, with: .color(ink.opacity(0.40)),
                               style: StrokeStyle(lineWidth: 0.65, dash: [3, 3]))
                draw("\(degrees)°", at: CGPoint(x: end.x - 6, y: end.y - 6), in: context)
            }
        }
    }

    private func tickLength(_ mark: Int) -> CGFloat {
        if mark.isMultiple(of: 4) { return 6 }
        return mark.isMultiple(of: 2) ? 4 : 2
    }

    private func draw(_ label: String, at point: CGPoint, in context: GraphicsContext) {
        context.draw(
            Text(label).font(.system(size: 7, weight: .medium, design: .monospaced))
                .foregroundStyle(ink.opacity(0.76)),
            at: point
        )
    }
}

struct HomeSurfacePicker: View {
    @Binding var selection: HomeSurface
    @Binding var matColor: Int
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(HomeSurface.allCases) { surface in
                        Button {
                            selection = surface
                        } label: {
                            HStack(spacing: 14) {
                                HomeSurfaceBackground(surface: surface, matColor: matColor)
                                    .frame(width: 64, height: 44)
                                    .clipShape(.rect(cornerRadius: 8))
                                Text(surface.title)
                                    .foregroundStyle(.primary)
                                Spacer()
                                if selection == surface {
                                    Image(systemName: "checkmark")
                                        .fontWeight(.semibold)
                                        .foregroundStyle(Gush.orange)
                                        .accessibilityHidden(true)
                                }
                            }
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(selection == surface ? .isSelected : [])
                    }
                }

                if selection == .mat {
                    Section("Mat color") {
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(minimum: 44)), count: 4), spacing: 4) {
                            ForEach(MatColor.swatches, id: \.rgb) { swatch in
                                Button {
                                    matColor = swatch.rgb
                                } label: {
                                    let scheme = HomeSurface.mat.colorScheme(matColor: swatch.rgb)
                                    Circle()
                                        .fill(MatColor.color(swatch.rgb))
                                        .overlay {
                                            Circle().strokeBorder(.primary.opacity(0.15), lineWidth: 1)
                                        }
                                        .overlay {
                                            if matColor == swatch.rgb {
                                                Image(systemName: "checkmark")
                                                    .font(.subheadline.weight(.bold))
                                                    .foregroundStyle(scheme == .dark ? .white : .black)
                                            }
                                        }
                                        .frame(width: 36, height: 36)
                                        .frame(minWidth: 44, minHeight: 44)
                                        .contentShape(.rect)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(swatch.name)
                                .accessibilityAddTraits(matColor == swatch.rgb ? .isSelected : [])
                            }
                        }
                    }
                }
            }
            .navigationTitle("Home surface")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .sensoryFeedback(.selection, trigger: selection)
        .sensoryFeedback(.selection, trigger: matColor)
    }
}

