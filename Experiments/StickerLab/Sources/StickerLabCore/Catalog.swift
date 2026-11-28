import Foundation

/**
 * The app's sticker materials with visual descriptions, text rules, and optional guidance on
 * the feelings each style can express. The model chooses the style and writes the text.
 */
public struct StickerStyle: Codable, Sendable, Identifiable {
    /** the id the model sees */
    public var id: String
    /** the real sticker (candy, glass…), whatever the model is shown */
    public var material: String
    public var name: String
    /** what it is, in a line or two */
    public let description: String
    public let feel: String?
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
        public let letterCase: LetterCase
        /** vinyl only: letters per row and rows ("OK|OK" is two rows) */
        public let maxLettersPerRow: Int?
        public let maxRows: Int?
        public let note: String
    }

    public enum LetterCase: String, Codable, Sendable {
        case lowercase, uppercase
    }
}

public enum Catalog {
    /**
     * A test, not the real stickers: glass and vinyl get candy's room (20 characters, 3 words), to see
     * whether the model avoids them only because they hold so little. STICKERLAB_WIDE_LIMITS=1.
     */
    public static let wideLimits = ProcessInfo.processInfo.environment["STICKERLAB_WIDE_LIMITS"] == "1"
    public static let wordLimitsOnly = ProcessInfo.processInfo.environment["STICKERLAB_WORD_LIMITS_ONLY"] == "1"
    public static let hideCandyAndChrome = ProcessInfo.processInfo.environment["STICKERLAB_HIDE_CANDY_CHROME"] == "1"
    public static let feelGuidance = ProcessInfo.processInfo.environment["STICKERLAB_FEEL_GUIDANCE"] == "1"
    private static let expandedCatalog = ProcessInfo.processInfo.environment["STICKERLAB_EXPANDED_CATALOG"] == "1"

    /**
     * The stickers in the order the model sees them (and the order of the allowed ids in its answer).
     * A test can reorder them, to see whether position sways the pick: STICKERLAB_ORDER=glass,vinyl,...
     */
    public static let styles: [StickerStyle] = {
        let env = ProcessInfo.processInfo.environment
        let availableStyles = expandedCatalog ? defaultOrder + experimentalStyles : defaultOrder
        var list = availableStyles
        if let order = env["STICKERLAB_ORDER"]?.split(separator: ",").map(String.init) {
            list = order.compactMap { id in availableStyles.first { $0.id == id } } + availableStyles.filter { !order.contains($0.id) }
        }
        // a test: hide the names (sticker1, sticker2… in the order shown), so no word like "candy" sways it
        if anonymous {
            for i in list.indices {
                list[i].id = "sticker\(i + 1)"
                list[i].name = "Sticker \(i + 1)"
            }
        }
        if hideCandyAndChrome {
            list.removeAll { $0.material == "candy" || $0.material == "chrome" }
        }
        return list
    }()

    public static let anonymous = ProcessInfo.processInfo.environment["STICKERLAB_ANON"] == "1"

    public static let order = styles.map { $0.id == $0.material ? $0.id : "\($0.id)=\($0.material)" }.joined(separator: ", ")

    static let secondTextGuide = secondTextGuide(for: styles)
    static let flavourGuide = flavourGuide(for: styles)

    static func secondTextGuide(for styles: [StickerStyle]) -> String {
        let ids = styles.filter { $0.secondText != nil }.map(\.id)
        guard !ids.isEmpty else { return "Return an empty string." }
        return "Only for \(ids.joined(separator: ", ")): the small script line under the block word. Otherwise an empty string"
    }

    static func flavourGuide(for styles: [StickerStyle]) -> String {
        let ids = styles.filter { !$0.flavours.isEmpty }.map(\.id)
        guard !ids.isEmpty else { return "Return none." }
        return "Only for \(ids.joined(separator: ", ")): its flavour. Otherwise none"
    }

    private static let defaultOrder: [StickerStyle] = [
        StickerStyle(
            id: "candy",
            material: "candy",
            name: "Hard Candy",
            description: "A glossy hard-candy lollipop slab with the words raised on it in flowing script, rising to the right.",
            feel: feelGuidance ? "When someone's kindness or affection makes the narrator feel cared for." : nil,
            text: .init(minCharacters: 2, maxCharacters: 20, maxWords: 3, letterCase: .lowercase,
                        maxLettersPerRow: nil, maxRows: nil, note: wordLimitsOnly ? "Script lettering." : "Script lettering; reads best at 4 to 14 characters."),
            secondText: nil,
            flavours: ["cherry", "lime", "grape", "blueRaspberry", "lemon"]
        ),
        StickerStyle(
            id: "glass",
            material: "glass",
            name: "Glass Bubble",
            description: "Tall, bubbly clear glass letters squeezed into an oval, each with a chrome rim.",
            feel: feelGuidance ? "When the narrator has a quiet moment to themselves or feels an emotional weight lift." : nil,
            text: wideLimits
                ? .init(minCharacters: 1, maxCharacters: 20, maxWords: 3, letterCase: .lowercase,
                        maxLettersPerRow: nil, maxRows: nil, note: "")
                : .init(minCharacters: 1, maxCharacters: 8, maxWords: 1, letterCase: .lowercase,
                        maxLettersPerRow: nil, maxRows: nil, note: "One word or a number."),
            secondText: nil,
            flavours: []
        ),
        StickerStyle(
            id: "vinyl",
            material: "vinyl",
            name: "Puffy Vinyl",
            description: "Fat, blown-up puffy vinyl capital letters, one letter per puffed cell.",
            feel: feelGuidance ? "When a win or a firm boundary brings an immediate, emphatic reaction." : nil,
            text: wideLimits
                ? .init(minCharacters: 2, maxCharacters: 20, maxWords: 3, letterCase: .uppercase,
                        maxLettersPerRow: nil, maxRows: nil, note: "Capitals only.")
                : .init(minCharacters: 2, maxCharacters: 9, maxWords: 2, letterCase: .uppercase,
                        maxLettersPerRow: 4, maxRows: 2,
                        note: wordLimitsOnly ? "Capitals only; use | for a second row (e.g. OK|OK)."
                            : "Capitals only, at most 4 letters per row; use | for a second row (e.g. OK|OK)."),
            secondText: nil,
            flavours: []
        ),
        StickerStyle(
            id: "chrome",
            material: "chrome",
            name: "Chrome Foil",
            description: "A bold silver block word with a flowing chrome script word under it, thick black outlines.",
            feel: feelGuidance ? "When an outing or conversation matters because of who shared it with the narrator." : nil,
            text: .init(minCharacters: 2, maxCharacters: 7, maxWords: 1, letterCase: .lowercase,
                        maxLettersPerRow: nil, maxRows: nil, note: "The block word: the event or place."),
            secondText: .init(minCharacters: 2, maxCharacters: 10, maxWords: 2, letterCase: .lowercase,
                              maxLettersPerRow: nil, maxRows: nil, note: "The script word: who with, or a short twist."),
            flavours: []
        ),
        StickerStyle(
            id: "gummy",
            material: "gummy",
            name: "Sour Gummy",
            description: "Chunky rainbow sour-gummy letters dusted in sugar, wrapping onto up to three lines.",
            feel: feelGuidance ? "When an odd or funny detail makes the narrator laugh." : nil,
            text: .init(minCharacters: 4, maxCharacters: 16, maxWords: 3, letterCase: .lowercase,
                        maxLettersPerRow: nil, maxRows: nil, note: "A short phrase."),
            secondText: nil,
            flavours: []
        ),
    ]

    private static let experimentalStyles: [StickerStyle] = [
        experimentalStyle("matte-paper", name: "Matte Paper",
                          description: "Flat, uncoated paper with a soft grain and neat printed letters.",
                          feel: "When an ordinary routine feels satisfying in its simplicity."),
        experimentalStyle("velvet", name: "Velvet",
                          description: "Deeply colored velvet lettering with a raised, light-catching nap.",
                          feel: "When a reminder of someone absent brings up tender longing or mixed emotions."),
        experimentalStyle("enamel", name: "Enamel",
                          description: "Glossy blocks of colored enamel with thin raised edges around the letters.",
                          feel: "When finishing something difficult makes the narrator proud of their effort."),
        experimentalStyle("glitter", name: "Glitter",
                          description: "Fine flecks of glitter catch light across bright, rounded letters.",
                          feel: "When a striking sight stops the narrator in their tracks."),
        experimentalStyle("holographic-film", name: "Holographic Film",
                          description: "Reflective film shifts from violet to green across angled letters.",
                          feel: "When surprising news opens up a possibility the narrator is excited to imagine."),
        experimentalStyle("rubber", name: "Rubber",
                          description: "Thick, flexible rubber with a matte finish and blunt raised lettering.",
                          feel: "When small setbacks pile up and leave the narrator irritated or worn out."),
        experimentalStyle("cork", name: "Cork",
                          description: "A thin layer of speckled cork with dark letters pressed into its surface.",
                          feel: "When a place starts feeling like the narrator's own through small, familiar details."),
        experimentalStyle("denim", name: "Denim",
                          description: "An indigo denim patch with stitched letters and a lightly frayed edge.",
                          feel: "When the narrator acts despite wanting to turn back or give in."),
        experimentalStyle("felt", name: "Felt",
                          description: "Soft cutout fabric letters with fuzzy edges and warm colors.",
                          feel: "When physical comfort, rest, or familiar surroundings make the narrator feel cozy."),
        experimentalStyle("ceramic", name: "Ceramic",
                          description: "A glazed tile with slightly uneven hand-painted lettering.",
                          feel: "When a familiar object, meal, or ritual carries affection for a particular person."),
    ]

    private static func experimentalStyle(_ id: String, name: String, description: String, feel: String) -> StickerStyle {
        StickerStyle(id: id, material: id, name: name, description: description, feel: feelGuidance ? feel : nil,
                     text: .init(minCharacters: 2, maxCharacters: 20, maxWords: 3, letterCase: .lowercase,
                                 maxLettersPerRow: nil, maxRows: nil, note: ""),
                     secondText: nil, flavours: [])
    }

    public static func style(_ id: String) -> StickerStyle? { styles.first { $0.id == id } }

    /** The catalog as the tool hands it to the model: compact, one block per sticker. */
    public static var promptText: String { promptText(for: styles) }

    static func promptText(for styles: [StickerStyle]) -> String {
        styles.map { s in
            var lines = [
                "id: \(s.id) (\(s.name))",
                "description: \(s.description)",
            ]
            if let feel = s.feel { lines.append("feel: \(feel)") }
            lines.append("text: \(rule(s.text))")
            if let second = s.secondText { lines.append("secondText: \(rule(second))") }
            else { lines.append("secondText: leave empty") }
            if !s.flavours.isEmpty { lines.append("flavour: one of \(s.flavours.joined(separator: ", "))") }
            else { lines.append("flavour: none") }
            return lines.joined(separator: "\n")
        }
        .joined(separator: "\n\n")
    }

    private static func rule(_ t: StickerStyle.TextSlot) -> String {
        let words = "at most \(t.maxWords) word\(t.maxWords == 1 ? "" : "s"), \(t.letterCase.rawValue)"
        var r = wordLimitsOnly ? words : "\(t.minCharacters)-\(t.maxCharacters) characters, \(words)"
        if let rows = t.maxRows {
            if !wordLimitsOnly, let row = t.maxLettersPerRow { r += ", at most \(row) letters per row and \(rows) rows" }
            else { r += ", at most \(rows) rows" }
        }
        return t.note.isEmpty ? r + "." : r + ". \(t.note)"
    }
}
