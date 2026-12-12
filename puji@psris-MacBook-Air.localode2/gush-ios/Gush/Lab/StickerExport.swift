import SwiftUI

/**
 * For moving the stickers into design tools: every sticker, untilted, on plain black or plain
 * white, four to a page in two columns. Shoot each page on both backgrounds and the difference
 * gives each sticker's true transparency, shadow included.
 *
 * `-screen export -exportPage N -exportBg black|white`
 */
struct StickerExport: View {
    static let kinds: [StickerKind] = {
        var seen = Set<String>()
        let all = GushStore.midDaySlots.map(\.kind) + LifeSample.pool.map(\.0)
        return all.filter { seen.insert($0.key).inserted }
    }()

    static let perPage = 8

    private var args: [String] { ProcessInfo.processInfo.arguments }
    private func value(_ flag: String) -> String? {
        guard let i = args.firstIndex(of: flag), i + 1 < args.count else { return nil }
        return args[i + 1]
    }

    var body: some View {
        let page = Int(value("-exportPage") ?? "0") ?? 0
        let white = value("-exportBg") == "white"
        let slice = Array(Self.kinds.dropFirst(page * Self.perPage).prefix(Self.perPage))
        GeometryReader { geo in
            ZStack {
                ForEach(Array(slice.enumerated()), id: \.offset) { i, kind in
                    StickerView(kind: kind, width: 150)
                        .position(x: geo.size.width * (i % 2 == 0 ? 0.27 : 0.73),
                                  y: geo.size.height * (0.14 + 0.24 * CGFloat(i / 2)))
                }
            }
        }
        .background(white ? Color.white : Color.black)
        .ignoresSafeArea()
        .statusBarHidden()
    }
}
