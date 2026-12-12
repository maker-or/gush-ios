import SwiftUI

struct RewardGem: View {
    let cut: GemCut

    private var color: Color { cut.color }

    var body: some View {
        Canvas { context, size in
            draw(in: context, size: size)
        }
        .shadow(color: color.mix(with: .black, by: 0.44).opacity(0.30),
                radius: 2, y: 2)
        .accessibilityHidden(true)
    }

    private func draw(in context: GraphicsContext, size: CGSize) {
        var gem = context
        gem.scaleBy(x: size.width / 100, y: size.height / 100)

        let rim = cut.points
        let table = rim.map { point in
            CGPoint(x: cut.crown.x + (point.x - 50) * cut.tableScale.width,
                    y: cut.crown.y + (point.y - 50) * cut.tableScale.height)
        }
        let silhouette = cut.outline(in: CGRect(x: 0, y: 0, width: 100, height: 100))
        let base = color
        let edge = base.mix(with: .black, by: 0.59)
        gem.fill(silhouette, with: .color(edge))

        var facets = gem
        facets.clip(to: silhouette)
        for index in rim.indices {
            let next = (index + 1) % rim.count
            let previous = (index + rim.count - 1) % rim.count
            let inner = midpoint(table[index], table[next])
            let outer = midpoint(rim[index], rim[next])
            let edgeFace = polygon([rim[index], rim[next], inner])
            let bevel = polygon([rim[index], inner, table[index], midpoint(table[previous], table[index])])
            let brightness = max(0, (100 - outer.x * 0.39 - outer.y * 0.79) / 100)
            let first = base.mix(with: .white, by: 0.08 + brightness * 0.65)
            let last = base.mix(with: .black, by: (1 - brightness) * 0.52)
            facets.fill(edgeFace, with: shade(first, last, from: outer, to: inner))
            facets.fill(bevel, with: .color(index.isMultiple(of: 2) ? first : last))
        }

        let face = polygon(table)
        let top = base.mix(with: .white, by: 0.66)
        let bottom = base.mix(with: .black, by: 0.23)
        facets.fill(face, with: shade(top, bottom,
                                     from: CGPoint(x: 37, y: 22), to: CGPoint(x: 65, y: 73)))
        facets.stroke(face, with: .color(.white.opacity(0.42)), lineWidth: 0.95)

        // Two facets catch the light at different angles.
        let gleam = polygon([CGPoint(x: 23, y: 31), CGPoint(x: 48, y: 19), CGPoint(x: 72, y: 29),
                             CGPoint(x: 50, y: 27), CGPoint(x: 36, y: 39)])
        facets.fill(gleam, with: .color(.white.opacity(0.32)))
        gem.stroke(silhouette, with: .color(edge), style: StrokeStyle(lineWidth: 1.8, lineJoin: .round))
        gem.fill(glint(at: cut.glint, radius: 11), with: .color(.white.opacity(0.94)))
        gem.fill(glint(at: CGPoint(x: cut.crown.x + 19, y: cut.crown.y + 17), radius: 5),
                 with: .color(.white.opacity(0.68)))
    }

    private func glint(at center: CGPoint, radius: CGFloat) -> Path {
        let x = center.x
        let y = center.y
        let inner = radius * 0.16
        let cross = radius * 0.67
        return polygon([
            CGPoint(x: x, y: y - radius), CGPoint(x: x + inner, y: y - inner),
            CGPoint(x: x + cross, y: y), CGPoint(x: x + inner, y: y + inner),
            CGPoint(x: x, y: y + radius), CGPoint(x: x - inner, y: y + inner),
            CGPoint(x: x - cross, y: y), CGPoint(x: x - inner, y: y - inner),
        ])
    }

    private func midpoint(_ a: CGPoint, _ b: CGPoint) -> CGPoint {
        CGPoint(x: (a.x + b.x) / 2, y: (a.y + b.y) / 2)
    }

    private func shade(_ top: Color, _ bottom: Color, from start: CGPoint, to end: CGPoint) -> GraphicsContext.Shading {
        .linearGradient(Gradient(colors: [top, bottom]), startPoint: start, endPoint: end)
    }

    private func polygon(_ points: [CGPoint]) -> Path {
        Path { path in
            path.addLines(points)
            path.closeSubpath()
        }
    }
}

enum GemCut: Equatable {
    case brilliant, heart, marquise, triangle, octagon, hexagon, sapphire, kite

    static func socket(at index: Int) -> Self {
        let sequence: [Self] = [.brilliant, .hexagon, .heart, .sapphire, .marquise, .octagon, .triangle, .kite]
        return sequence[index % sequence.count]
    }

    var color: Color {
        switch self {
        case .brilliant: Color(red: 0.68, green: 0.25, blue: 0.92)
        case .heart: Color(red: 0.92, green: 0.18, blue: 0.50)
        case .marquise: Color(red: 1, green: 0.72, blue: 0.13)
        case .triangle: Color(red: 0.98, green: 0.37, blue: 0.14)
        case .octagon: Color(red: 0.45, green: 0.71, blue: 0.18)
        case .hexagon: Color(red: 0.16, green: 0.72, blue: 0.61)
        case .sapphire: Color(red: 0.22, green: 0.43, blue: 0.90)
        case .kite: Color(red: 0.80, green: 0.27, blue: 0.40)
        }
    }

    var crown: CGPoint {
        switch self {
        case .brilliant: CGPoint(x: 50, y: 36)
        case .triangle: CGPoint(x: 50, y: 56)
        default: CGPoint(x: 49, y: 46)
        }
    }

    var tableScale: CGSize {
        switch self {
        case .brilliant: CGSize(width: 0.52, height: 0.40)
        case .heart: CGSize(width: 0.58, height: 0.58)
        default: CGSize(width: 0.57, height: 0.53)
        }
    }

    var glint: CGPoint {
        switch self {
        case .brilliant: CGPoint(x: 72, y: 38)
        case .triangle: CGPoint(x: 44, y: 49)
        default: CGPoint(x: 37, y: 31)
        }
    }

    func outline(in rect: CGRect) -> Path {
        let points = points.map {
            CGPoint(x: rect.minX + $0.x * rect.width / 100, y: rect.minY + $0.y * rect.height / 100)
        }
        return Path { path in
            path.addLines(points)
            path.closeSubpath()
        }
    }

    var points: [CGPoint] {
        let vertices: [(CGFloat, CGFloat)] = switch self {
        case .brilliant: [(4, 37), (18, 17), (34, 10), (67, 10), (83, 17), (96, 37), (51, 93)]
        case .heart: [(50, 94), (30, 79), (14, 65), (6, 52), (3, 38), (5, 25), (13, 15),
                      (25, 11), (36, 12), (44, 17), (50, 25), (57, 17), (65, 12), (76, 11),
                      (87, 15), (95, 25), (97, 38), (94, 52), (86, 65), (70, 79)]
        case .marquise: [(8, 89), (6, 68), (11, 45), (22, 26), (40, 15), (63, 9), (92, 8),
                         (94, 30), (89, 54), (78, 73), (60, 85), (35, 92)]
        case .triangle: [(4, 84), (43, 11), (50, 6), (57, 11), (96, 84), (94, 92), (6, 92)]
        case .octagon: [(4, 33), (26, 8), (73, 8), (96, 33), (96, 67), (73, 92), (26, 92), (4, 67)]
        case .hexagon: [(8, 26), (50, 5), (92, 26), (92, 74), (50, 95), (8, 74)]
        case .sapphire: [(5, 42), (34, 8), (65, 8), (95, 42), (95, 61), (65, 92), (34, 92), (5, 61)]
        case .kite: [(50, 4), (96, 49), (50, 96), (4, 49)]
        }
        return vertices.map { CGPoint(x: $0.0, y: $0.1) }
    }
}
