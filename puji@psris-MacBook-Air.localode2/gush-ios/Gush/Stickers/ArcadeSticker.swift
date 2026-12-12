import SwiftUI
import Synchronization

/**
 * The arcade sticker ("GAME | OVER"): words set in a fat 5 × 5 pixel font, each letter yellow on top
 * and orange underneath, ringed in a dark pixel outline, standing on a deep block of stripes that
 * drop away below them like an old arcade title. Built on a grid of square cells, so every edge is
 * a pixel step. Lines break at "|". Colours come from the theme (StickerTheme.arcade).
 */
nonisolated enum ArcadeArt {
    /** what each cell is painted with */
    enum Paint: Int { case top, bottom, outline, stripeA, stripeB }

    struct Layout: Sendable {
        /** (column, row, paint), drawn in order */
        let cells: [(Int, Int, Paint)]
        let columns: Int
        let rows: Int
    }

    /** how deep the block under the letters goes, in cells */
    private static let depth = 6
    private static let lineGap = 3
    /** each font pixel is drawn as a 2 × 2 block of cells, so the strokes are fat */
    private static let dot = 2
    /** a letter's width in cells, and the step to the next one */
    private static var glyphWidth: Int { 5 * dot }
    private static var advance: Int { glyphWidth + 2 }
    private static var glyphHeight: Int { 5 * dot }

    private static let font: [Character: [String]] = [
        "A": [".###.", "#...#", "#####", "#...#", "#...#"], "B": ["####.", "#...#", "####.", "#...#", "####."],
        "C": [".####", "#....", "#....", "#....", ".####"], "D": ["####.", "#...#", "#...#", "#...#", "####."],
        "E": ["#####", "#....", "####.", "#....", "#####"], "F": ["#####", "#....", "####.", "#....", "#...."],
        "G": [".####", "#....", "#.###", "#...#", ".####"], "H": ["#...#", "#...#", "#####", "#...#", "#...#"],
        "I": ["#####", "..#..", "..#..", "..#..", "#####"], "J": ["..###", "....#", "....#", "#...#", ".###."],
        "K": ["#...#", "#..#.", "###..", "#..#.", "#...#"], "L": ["#....", "#....", "#....", "#....", "#####"],
        "M": ["#...#", "##.##", "#.#.#", "#...#", "#...#"], "N": ["#...#", "##..#", "#.#.#", "#..##", "#...#"],
        "O": [".###.", "#...#", "#...#", "#...#", ".###."], "P": ["####.", "#...#", "####.", "#....", "#...."],
        "Q": [".###.", "#...#", "#.#.#", "#..#.", ".##.#"], "R": ["####.", "#...#", "####.", "#..#.", "#...#"],
        "S": [".####", "#....", ".###.", "....#", "####."], "T": ["#####", "..#..", "..#..", "..#..", "..#.."],
        "U": ["#...#", "#...#", "#...#", "#...#", ".###."], "V": ["#...#", "#...#", "#...#", ".#.#.", "..#.."],
        "W": ["#...#", "#...#", "#.#.#", "##.##", "#...#"], "X": ["#...#", ".#.#.", "..#..", ".#.#.", "#...#"],
        "Y": ["#...#", ".#.#.", "..#..", "..#..", "..#.."], "Z": ["#####", "...#.", "..#..", ".#...", "#####"],
        "0": [".###.", "#..##", "#.#.#", "##..#", ".###."], "1": [".##..", "..#..", "..#..", "..#..", ".###."],
        "2": ["####.", "....#", ".###.", "#....", "#####"], "3": ["####.", "....#", ".###.", "....#", "####."],
        "4": ["#..#.", "#..#.", "#####", "...#.", "...#."], "5": ["#####", "#....", "####.", "....#", "####."],
        "6": [".###.", "#....", "####.", "#...#", ".###."], "7": ["#####", "....#", "...#.", "..#..", "..#.."],
        "8": [".###.", "#...#", ".###.", "#...#", ".###."], "9": [".###.", "#...#", ".####", "....#", ".###."],
        "!": ["..#..", "..#..", "..#..", ".....", "..#.."], "?": [".###.", "#...#", "..##.", ".....", "..#.."],
        ".": [".....", ".....", ".....", ".....", "..#.."], "♥": [".#.#.", "#####", "#####", ".###.", "..#.."],
        "'": ["..#..", "..#..", ".....", ".....", "....."], "-": [".....", ".....", ".###.", ".....", "....."],
    ]

    private static let cache = Mutex<[String: Layout]>([:])

    static func layout(_ words: String) -> Layout {
        if let hit = cache.withLock({ $0[words] }) { return hit }
        // built outside the lock; a concurrent caller may build too, and the first stored wins
        let made = build(words)
        return cache.withLock { dict in
            if let hit = dict[words] { return hit }
            dict[words] = made
            return made
        }
    }

    private static func build(_ words: String) -> Layout {
        let lines = words.uppercased().split(separator: "|", omittingEmptySubsequences: false).map(Array.init)
        let widths = lines.map { max(0, $0.count * advance - 2) }
        let widest = widths.max() ?? 0
        // letters: which cells, and whether each is in the top or bottom of its letter
        var letter: [Int: Paint] = [:]
        func key(_ x: Int, _ y: Int) -> Int { (y + 64) * 4096 + (x + 64) }
        for (l, line) in lines.enumerated() {
            let left = (widest - widths[l]) / 2 + 1
            let top = 1 + l * (glyphHeight + lineGap)
            for (i, ch) in line.enumerated() {
                guard let rows = font[ch] else { continue }
                for (r, row) in rows.enumerated() {
                    for (c, cell) in row.enumerated() where cell == "#" {
                        for dy in 0..<dot { for dx in 0..<dot {
                            let y = r * dot + dy
                            letter[key(left + i * advance + c * dot + dx, top + y)] = y < glyphHeight * 3 / 5 ? .top : .bottom
                        } }
                    }
                }
            }
        }
        // the outline: every cell touching a letter cell
        var solid = Set(letter.keys)
        for k in letter.keys {
            let x = k % 4096 - 64, y = k / 4096 - 64
            for dy in -1...1 { for dx in -1...1 { solid.insert(key(x + dx, y + dy)) } }
        }
        var cells: [(Int, Int, Paint)] = []
        // the block under it: the solid shape pushed down a cell at a time, in alternating stripes
        for d in stride(from: depth, through: 1, by: -1) {
            for k in solid {
                cells.append((k % 4096 - 64, k / 4096 - 64 + d, ((d - 1) / 2).isMultiple(of: 2) ? .stripeA : .stripeB))
            }
        }
        for k in solid where letter[k] == nil { cells.append((k % 4096 - 64, k / 4096 - 64, .outline)) }
        for (k, p) in letter { cells.append((k % 4096 - 64, k / 4096 - 64, p)) }
        let columns = widest + 2
        let rows = lines.count * glyphHeight + (lines.count - 1) * lineGap + 2 + depth
        return Layout(cells: cells, columns: columns, rows: rows)
    }
}

struct ArcadeSticker: View {
    let words: String
    let width: CGFloat

    var body: some View {
        let layout = ArcadeArt.layout(words)
        let c = StickerTheme.current.arcade
        let colours: [ArcadeArt.Paint: Color] = [
            .top: Self.color(c.top), .bottom: Self.color(c.bottom), .outline: Self.color(c.outline),
            .stripeA: Self.color(c.stripeA), .stripeB: Self.color(c.outline),
        ]
        Canvas { gc, size in
            let u = size.width / CGFloat(layout.columns)
            // one path per paint, laid down in the cells' order: the block, then the outline, then the letters
            var paths: [ArcadeArt.Paint: Path] = [:]
            var last: ArcadeArt.Paint?
            for (x, y, paint) in layout.cells {
                if paint != last {
                    if let last, let p = paths[last] { gc.fill(p, with: .color(colours[last]!)); paths[last] = nil }
                    last = paint
                }
                paths[paint, default: Path()].addRect(CGRect(x: CGFloat(x) * u, y: CGFloat(y) * u, width: u + 0.5, height: u + 0.5))
            }
            if let last, let p = paths[last] { gc.fill(p, with: .color(colours[last]!)) }
        }
        .frame(width: width, height: width * CGFloat(layout.rows) / CGFloat(layout.columns))
        .accessibilityLabel(words.replacingOccurrences(of: "|", with: " ").lowercased())
    }

    static func color(_ v: SIMD3<Float>) -> Color { Color(red: Double(v.x), green: Double(v.y), blue: Double(v.z)) }
}
