import Foundation

/**
 * The app's sticker styles with visual descriptions and text rules.
 */
public enum Material: String, Codable, Sendable, CaseIterable {
    case crayon, knit, pastel
}

/**
 * Keeps dictionaries keyed by material in the legacy object-shaped JSON
 * (`{"crayon": …}`) instead of Foundation's alternating key/value array form,
 * so histories written before `Material` was typed still decode.
 */
extension Material: CodingKeyRepresentable {
    public var codingKey: CodingKey { MaterialCodingKey(stringValue: rawValue)! }

    public init?(codingKey: CodingKey) {
        self.init(rawValue: codingKey.stringValue)
    }
}

private struct MaterialCodingKey: CodingKey {
    var stringValue: String
    var intValue: Int?

    init?(stringValue: String) { self.stringValue = stringValue }
    init?(intValue: Int) { return nil }
}

public struct StickerStyle: Codable, Sendable, Identifiable {
    /** the id the model sees */
    public let id: String
    /** the app’s sticker style, whatever ID the model is shown */
    public let material: Material
    /** what it is, in a line or two */
    public let description: String
    /** the words printed on it */
    public let text: TextSlot

    public struct TextSlot: Codable, Sendable {
        public let minCharacters: Int
        public let maxCharacters: Int
        public let maxWords: Int
        public let letterCase: LetterCase?
        public let rows: ClosedRange<Int>
        public let maxCharactersPerRow: Int?
    }

    public enum LetterCase: String, Codable, Sendable {
        case lowercase, uppercase
    }
}

public enum Catalog {
    /** Reordering changes the catalog position while preserving each opaque ID. */
    public static let styles: [StickerStyle] = {
        guard let order = ProcessInfo.processInfo.environment["STICKERLAB_ORDER"] else { return appStyles }
        var remaining = appStyles
        let ordered = order.split(separator: ",").compactMap { material -> StickerStyle? in
            guard let i = remaining.firstIndex(where: { $0.material.rawValue == material }) else { return nil }
            return remaining.remove(at: i)
        }
        return ordered + remaining
    }()

    public static let order = styles.map { "\($0.id)=\($0.material.rawValue)" }.joined(separator: ", ")

    // Keep IDs distinct from retired designs in archived experiments.
    private static let appStyles: [StickerStyle] = [
        StickerStyle(id: "sticker11", material: .crayon,
                     description: "Playful lowercase letters in overlapping strokes of bright wax crayon.",
                     text: slot(2, 20, 4, rows: 1...2, perRow: 12)),
        StickerStyle(id: "sticker12", material: .knit,
                     description: "Cozy pink wool capitals knitted into a soft green swatch.",
                     text: slot(2, 14, 2, rows: 1...2, perRow: 8)),
        StickerStyle(id: "sticker13", material: .pastel,
                     description: "Bold black oil pastel lettering surrounded by colorful stars and doodles.",
                     text: slot(2, 20, 4, rows: 1...2, perRow: 12)),
    ]

    private static func slot(
        _ min: Int, _ max: Int, _ words: Int,
        letterCase: StickerStyle.LetterCase? = nil,
        rows: ClosedRange<Int> = 1...1, perRow: Int? = nil
    ) -> StickerStyle.TextSlot {
        .init(minCharacters: min, maxCharacters: max, maxWords: words, letterCase: letterCase,
              rows: rows, maxCharactersPerRow: perRow)
    }

    public static func style(_ id: String) -> StickerStyle? { styles.first { $0.id == id } }

    /** The catalog as the tool hands it to the model: compact, one block per sticker. */
    public static var promptText: String { promptText(for: styles) }

    public static func promptText(for styles: [StickerStyle], structuredLabel: Bool = false) -> String {
        styles.map { s in
            var lines = [
                "id: \(s.id)",
                "description: \(s.description)",
            ]
            if structuredLabel {
                lines.append(LabelLines.rules(for: s.text))
                return lines.joined(separator: "\n")
            }
            lines.append("text: \(rule(s.text))")
            return lines.joined(separator: "\n")
        }
        .joined(separator: "\n\n")
    }

    static func rule(_ slot: StickerStyle.TextSlot) -> String {
        var rules = [
            "\(slot.minCharacters)–\(slot.maxCharacters) characters including spaces",
            "at most \(slot.maxWords) word\(slot.maxWords == 1 ? "" : "s")",
        ]
        if let letterCase = slot.letterCase { rules.append(letterCase.rawValue) }
        if slot.rows.upperBound > 1 {
            let rows = slot.rows.lowerBound == slot.rows.upperBound
                ? "exactly \(slot.rows.lowerBound)" : "up to \(slot.rows.upperBound)"
            rules.append("\(rows) nonempty lines separated by | (excluded from character count)")
        } else {
            rules.append("one nonempty line")
        }
        if let max = slot.maxCharactersPerRow { rules.append("at most \(max) characters per line") }
        return rules.joined(separator: ", ") + "."
    }
}
