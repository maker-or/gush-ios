import Foundation
import FoundationModels
import Synchronization

/**
 * What the model hands back: which sticker, the words to print on it, and a line about the moment,
 * from what the person said. Codable, so runs can be saved as JSON.
 */
@Generable
public struct StickerPick: Codable, Sendable, Equatable {
    @Guide(description: "The id of the sticker from the catalog", .anyOf(Catalog.styles.map(\.id)))
    public var stickerID: String

    @Guide(description: "The words to print on the sticker, following that sticker's text rules exactly")
    public var text: String

    @Guide(description: Catalog.secondTextGuide)
    public var secondText: String

    @Guide(description: Catalog.flavourGuide, .anyOf(["none"] + Catalog.styles.flatMap(\.flavours)))
    public var flavour: String

    @Guide(description: "One short sentence describing the moment, from what they said, in second person")
    public var description: String

    public init(stickerID: String, text: String, secondText: String = "", flavour: String = "none", description: String) {
        self.stickerID = stickerID
        self.text = text
        self.secondText = secondText
        self.flavour = flavour
        self.description = description
    }

    static func schema(for styles: [StickerStyle]) -> GenerationSchema {
        GenerationSchema(type: Self.self, properties: [
            .init(name: "stickerID", description: "The id of the sticker from the catalog", type: String.self,
                  guides: [.anyOf(styles.map(\.id))]),
            .init(name: "text", description: "The words to print on the sticker, following that sticker's text rules exactly", type: String.self),
            .init(name: "secondText", description: Catalog.secondTextGuide(for: styles), type: String.self),
            .init(name: "flavour", description: Catalog.flavourGuide(for: styles), type: String.self,
                  guides: [.anyOf(["none"] + styles.flatMap(\.flavours))]),
            .init(name: "description", description: "One short sentence describing the moment, from what they said, in second person", type: String.self),
        ])
    }
}

/**
 * The catalog, as a tool: the model doesn't know the stickers until it looks them up. It counts its
 * calls, so a run can report whether the model actually used it.
 */
public final class StickerCatalogTool: Tool {
    public let name = "browse_sticker_catalog"
    public let description = "Lists every sticker the app can make, what each suits, and the exact limits on the words each can carry. Call it before choosing."

    @Generable
    public struct Arguments {
        @Guide(description: "The feeling or kind of moment you're looking for a sticker for, in a few words")
        public var moment: String
    }

    private let calls = Mutex<[String]>([])
    fileprivate let catalogText: String

    public init(availableStyles: [StickerStyle] = Catalog.styles) {
        catalogText = Catalog.promptText(for: availableStyles)
    }

    /** the `moment` argument of each call so far */
    public var callLog: [String] { calls.withLock { $0 } }

    /** thrown when it asks for the catalog again after it already has it */
    public struct AlreadyGiven: Error {}

    @concurrent public func call(arguments: Arguments) async throws -> String {
        let count = calls.withLock { log in
            log.append(arguments.moment)
            return log.count
        }
        // the model tends to look it up again and again (a hundred times, until the 8k context
        // overflowed), even when told not to. The first call gets the catalog, the second a nudge,
        // and a third ends the turn so the runner can take the tool away
        switch count {
        case 1: return catalogText
        case 2: return "You already have the full catalog above. Don't call this again: choose one sticker now."
        default: throw AlreadyGiven()
        }
    }
}

public enum StickerPicker {
    public static let tunedPrompt = ProcessInfo.processInfo.environment["STICKERLAB_TUNED_PROMPT"] == "1"

    private static let lengthInstruction = Catalog.wordLimitsOnly
        ? "with its own limit on how many words can be used. while picking a sticker hounour all the contraints"
        : "with its own limit of no of word or character that can be used to , while picking a sticker hounour all the contraints"

    public static let instructions = tunedPrompt ? """
        Make one sticker that brings back the moment in the voice note.
        Use the catalog in the prompt if present. Otherwise call browse_sticker_catalog once.
        Choose a style whose feel fits what the narrator felt or what made the moment memorable.
        Use the narrator's voice to write a short, complete sticker phrase. Use the feel guidance to choose the style.
        Follow the chosen style's text limits and letter case. Leave secondText empty unless the style uses it.
        Choose a listed flavour when required. Describe the moment to the narrator in one short, accurate sentence.
        """ : """
        you are a friendly assitant with a deep emotional Understanding and your job is simply analyse and understand
        the users emotional state from the provided transcription and choose a word or couple to describe or summarise their
        feeling. and your word will be displayed as a stickers that they remember and preserve for reset of their life , so
        there are different sticker styles that you can choose based on what macthes their emotional state , each sticker comes
        \(lengthInstruction)
        use browse_sticker_catalog to see the stickers and their rules
        """

    public static func prompt(for scenario: Scenario) -> String {
        "Voice note:\n\"\(scenario.transcript)\""
    }
}

/** A rule check on a pick against the catalog, the same one the report uses. */
public enum PickCheck {
    public static func problems(_ pick: StickerPick) -> [String] {
        guard let style = Catalog.style(pick.stickerID) else { return ["unknown sticker \(pick.stickerID)"] }
        var out = check(pick.text, style.text, label: "text")
        if let second = style.secondText {
            out += check(pick.secondText, second, label: "secondText")
        } else if !pick.secondText.isEmpty {
            out.append("secondText should be empty for \(style.id)")
        }
        if style.flavours.isEmpty {
            if pick.flavour != "none" { out.append("flavour should be none for \(style.id)") }
        } else if !style.flavours.contains(pick.flavour) {
            out.append("needs a flavour")
        }
        return out
    }

    private static func check(_ text: String, _ slot: StickerStyle.TextSlot, label: String) -> [String] {
        var out: [String] = []
        let rows = text.split(separator: "|", omittingEmptySubsequences: false).map(String.init)
        let count = text.replacingOccurrences(of: "|", with: "").count
        if !Catalog.wordLimitsOnly, count < slot.minCharacters || count > slot.maxCharacters {
            out.append("\(label) has \(count) characters (\(slot.minCharacters)-\(slot.maxCharacters))")
        }
        let words = wordCount(text)
        if Catalog.wordLimitsOnly, words == 0 { out.append("\(label) should contain a word") }
        if words > slot.maxWords { out.append("\(label) has \(words) words (max \(slot.maxWords))") }
        switch slot.letterCase {
        case .lowercase where text != text.lowercased(): out.append("\(label) should be lowercase")
        case .uppercase where text != text.uppercased(): out.append("\(label) should be uppercase")
        default: break
        }
        if let maxRows = slot.maxRows, rows.count > maxRows {
            out.append("\(label) has \(rows.count) rows (max \(maxRows))")
        }
        if !Catalog.wordLimitsOnly, let perRow = slot.maxLettersPerRow,
           let long = rows.first(where: { $0.count > perRow }) {
            out.append("\(label) row \"\(long)\" over \(perRow) letters")
        }
        return out
    }

    fileprivate static func wordCount(_ text: String) -> Int {
        let textWithSpaces = text.replacingOccurrences(of: "|", with: " ")
        return Catalog.wordLimitsOnly
            ? textWithSpaces.split(whereSeparator: \.isWhitespace).count
            : textWithSpaces.split(separator: " ").count
    }
}

@Generable
private struct StickerTextRevision {
    var text: String
    var secondText: String
}

public struct WordRetry: Codable, Sendable {
    public let originalPick: StickerPick
    public let originalProblems: [String]
    public let revisedPick: StickerPick?
    public let seconds: Double
    public let inputTokens: Int
    public let outputTokens: Int
    public let error: String?
    public let problems: [String]
}

/** One run of one scenario: what it picked, how long it took and what it cost in context. */
public struct RunResult: Codable, Sendable {
    public let scenarioID: String
    public let run: Int
    public let pick: StickerPick?
    /** the real sticker it picked (candy, glass…), even when the model saw it as sticker1 */
    public let material: String?
    public let error: String?
    public let seconds: Double
    public let firstPassSeconds: Double?
    public let wordRetry: WordRetry?
    public let availableStickerIDs: [String]?
    public let inputTokens: Int
    public let outputTokens: Int
    public let contextSize: Int
    public let toolCalls: [String]
    /** it kept calling the tool, so the tool was taken away and it was asked again */
    public let toolRemoved: Bool
    public let problems: [String]

    public var totalTokens: Int { inputTokens + outputTokens }
    public var contextUsed: Double { Double(totalTokens) / Double(max(contextSize, 1)) }
    public var firstSeconds: Double { firstPassSeconds ?? seconds }
}

public enum Runner {
    public static var model: SystemLanguageModel { .default }

    /** Runs one scenario in a fresh session (nothing carried over between runs). */
    public static func run(_ scenario: Scenario, run: Int, availableStyles: [StickerStyle]? = nil) async -> RunResult {
        let availableIDs = availableStyles.map { $0.map(\.id) }
        if availableStyles?.isEmpty == true {
            return RunResult(scenarioID: scenario.id, run: run, pick: nil, material: nil,
                             error: "No sticker styles are eligible today.", seconds: 0, firstPassSeconds: 0,
                             wordRetry: nil, availableStickerIDs: availableIDs, inputTokens: 0, outputTokens: 0,
                             contextSize: model.contextSize, toolCalls: [], toolRemoved: false, problems: ["no eligible styles"])
        }
        let schema = availableStyles.map { StickerPick.schema(for: $0) }
        let tool = StickerCatalogTool(availableStyles: availableStyles ?? Catalog.styles)
        let session = LanguageModelSession(model: model, tools: [tool], instructions: StickerPicker.instructions)
        let clock = ContinuousClock()
        let start = clock.now
        var removed = false
        do {
            let response: (pick: StickerPick, usage: LanguageModelSession.Usage)
            do {
                response = try await generate(in: session, prompt: StickerPicker.prompt(for: scenario), schema: schema)
            } catch let error as LanguageModelSession.ToolCallError where error.underlyingError is StickerCatalogTool.AlreadyGiven {
                // it has the catalog but won't stop asking. A failed turn is dropped from the transcript
                // (voice note and catalog with it), so start again without the tool and hand it what the
                // tool returned, alongside the same voice note
                removed = true
                let again = LanguageModelSession(model: model, tools: [], instructions: StickerPicker.instructions)
                response = try await generate(in: again, prompt: "Sticker catalog:\n\(tool.catalogText)\n\n\(StickerPicker.prompt(for: scenario))", schema: schema)
            }
            let originalPick = response.pick
            if let availableIDs, !availableIDs.contains(originalPick.stickerID) { throw IneligibleSticker() }
            let originalProblems = PickCheck.problems(originalPick)
            let firstPassEnd = clock.now
            let retry = await retryWordLimits(of: originalPick, problems: originalProblems)
            let finalPick = retry == nil ? originalPick : retry?.revisedPick
            return RunResult(
                scenarioID: scenario.id, run: run, pick: retry?.error == nil ? finalPick : nil,
                material: Catalog.style(originalPick.stickerID)?.material, error: retry?.error,
                seconds: seconds((retry == nil ? firstPassEnd : clock.now) - start),
                firstPassSeconds: seconds(firstPassEnd - start), wordRetry: retry,
                availableStickerIDs: availableIDs,
                inputTokens: response.usage.input.totalTokenCount,
                outputTokens: response.usage.output.totalTokenCount,
                contextSize: model.contextSize,
                toolCalls: tool.callLog,
                toolRemoved: removed,
                problems: retry?.problems ?? originalProblems
            )
        } catch {
            let elapsed = seconds(clock.now - start)
            return RunResult(
                scenarioID: scenario.id, run: run, pick: nil, material: nil, error: String(describing: error),
                seconds: elapsed, firstPassSeconds: elapsed, wordRetry: nil, availableStickerIDs: availableIDs,
                inputTokens: 0, outputTokens: 0,
                contextSize: model.contextSize, toolCalls: tool.callLog, toolRemoved: removed, problems: ["failed"]
            )
        }
    }

    private struct IneligibleSticker: LocalizedError {
        var errorDescription: String? { "The model selected a sticker style that is ineligible today." }
    }

    private static func generate(in session: LanguageModelSession, prompt: String, schema: GenerationSchema?) async throws -> (StickerPick, LanguageModelSession.Usage) {
        if let schema {
            let response = try await session.respond(to: prompt, schema: schema)
            return (try StickerPick(response.content), response.usage)
        }
        let response = try await session.respond(to: prompt, generating: StickerPick.self)
        return (response.content, response.usage)
    }

    private static func retryWordLimits(of pick: StickerPick, problems: [String]) async -> WordRetry? {
        guard Catalog.wordLimitsOnly, let style = Catalog.style(pick.stickerID) else { return nil }
        let reviseText = PickCheck.wordCount(pick.text) > style.text.maxWords
        let secondSlot = style.secondText.flatMap { PickCheck.wordCount(pick.secondText) > $0.maxWords ? $0 : nil }
        guard reviseText || secondSlot != nil else { return nil }

        let clock = ContinuousClock()
        let start = clock.now
        let session = LanguageModelSession(model: model, tools: [], instructions: "Shorten the requested sticker text while keeping its original meaning.")
        let textInstruction = reviseText
            ? revisionInstruction("text", original: pick.text, slot: style.text)
            : "Return an empty string for text."
        let secondInstruction = secondSlot.map { revisionInstruction("secondText", original: pick.secondText, slot: $0) }
            ?? "Return an empty string for secondText."

        do {
            let response = try await session.respond(to: "\(textInstruction)\n\(secondInstruction)", generating: StickerTextRevision.self)
            var revised = pick
            if reviseText { revised.text = response.content.text }
            if secondSlot != nil { revised.secondText = response.content.secondText }
            let remaining = PickCheck.problems(revised)
            return WordRetry(originalPick: pick, originalProblems: problems, revisedPick: revised,
                             seconds: seconds(clock.now - start),
                             inputTokens: response.usage.input.totalTokenCount, outputTokens: response.usage.output.totalTokenCount,
                             error: remaining.isEmpty ? nil : "Sticker rules still failed after the word-limit retry.",
                             problems: remaining)
        } catch {
            return WordRetry(originalPick: pick, originalProblems: problems, revisedPick: nil,
                             seconds: seconds(clock.now - start), inputTokens: 0, outputTokens: 0,
                             error: String(describing: error), problems: ["word-limit retry failed"])
        }
    }

    private static func revisionInstruction(_ field: String, original: String, slot: StickerStyle.TextSlot) -> String {
        "Rewrite \(field) from \(String(reflecting: original)). Use at most \(slot.maxWords) \(slot.maxWords == 1 ? "word" : "words"), in \(slot.letterCase.rawValue)."
    }

    private static func seconds(_ d: Duration) -> Double {
        Double(d.components.seconds) + Double(d.components.attoseconds) / 1e18
    }
}
