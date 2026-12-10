import Foundation

/**
 * The app's sticker styles with visual descriptions and text rules.
 */
public enum Material: String, Codable, Sendable, CaseIterable {
    case candy, chrome, label, diecut, pixel, disc, badge, collage, texts, arcade
}

/**
 * Keeps dictionaries keyed by material in the legacy object-shaped JSON
 * (`{"candy": …}`) instead of Foundation's alternating key/value array form,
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
    /** a second, smaller line (chrome's script word under its block word) */
    public let secondText: TextSlot?
    /** colours it comes in, if any (candy's flavours) */
    public let flavours: [String]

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

    static let secondTextGuide = secondTextGuide(for: styles)
    static let flavourGuide = flavourGuide(for: styles)

    static func secondTextGuide(for styles: [StickerStyle]) -> String {
        let ids = styles.filter { $0.secondText != nil }.map(\.id)
        guard !ids.isEmpty else { return "Return an empty string." }
        return "Only for \(ids.joined(separator: ", ")): the small script line under the block text. Otherwise an empty string"
    }

    static func flavourGuide(for styles: [StickerStyle]) -> String {
        let ids = styles.filter { !$0.flavours.isEmpty }.map(\.id)
        guard !ids.isEmpty else { return "Return none." }
        return "Only for \(ids.joined(separator: ", ")): its flavour. Otherwise none"
    }

    // Mirrors StickerKind. Limits for the vector styles keep copy legible at sticker-sheet size.
    private static let appStyles: [StickerStyle] = [
        style(1, .candy, "Glossy, rounded slab with raised cursive lettering.",
              text: slot(2, 20, 3, letterCase: .lowercase)),
        style(2, .chrome, "Silver block lettering with a smaller cursive line underneath.",
              text: slot(2, 7, 1, letterCase: .lowercase),
              second: slot(2, 10, 2, letterCase: .lowercase)),
        style(3, .label, "Heavy white capitals with an orange outline on a yellow block.",
              text: slot(2, 20, 4, rows: 1...2, perRow: 12)),
        style(4, .diecut, "Bold slab-serif capitals with a thick white cut border and optional red heart.",
              text: slot(2, 14, 3)),
        style(5, .pixel, "Chunky pixel capitals with a dark drop shadow and teal border.",
              text: slot(2, 12, 2)),
        style(6, .disc, "Capitals fanned around a hole in a yellow paper disc.",
              text: slot(2, 14, 3)),
        style(7, .badge, "Heavy italic capitals in a slanted banner across a globe.",
              text: slot(2, 12, 3)),
        style(8, .collage, "Mixed-case magazine letters on colourful torn scraps.",
              text: slot(2, 20, 4, rows: 1...2, perRow: 12)),
        style(9, .texts, "Two messages in grey and blue chat bubbles.",
              text: slot(2, 40, 10, rows: 2...2, perRow: 20)),
        style(10, .arcade, "Yellow and orange 5 × 5 pixel lettering on a striped block.",
              text: slot(2, 16, 3, rows: 1...2, perRow: 8)),
    ]

    private static func style(
        _ number: Int, _ material: Material, _ description: String,
        text: StickerStyle.TextSlot, second: StickerStyle.TextSlot? = nil
    ) -> StickerStyle {
        StickerStyle(id: "sticker\(number)", material: material, description: description,
                     text: text, secondText: second, flavours: [])
    }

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
            if structuredLabel && s.material == .label {
                lines.append(LabelLines.rules(for: s.text))
                return lines.joined(separator: "\n")
            }
            lines.append("text: \(rule(s.text))")
            if let second = s.secondText { lines.append("secondText: \(rule(second))") }
            else { lines.append("secondText: leave empty") }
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
