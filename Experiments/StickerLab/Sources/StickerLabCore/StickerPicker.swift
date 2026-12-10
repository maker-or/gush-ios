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

    public static func schema(for styles: [StickerStyle], structuredLabel: Bool = false) -> GenerationSchema {
        let label = structuredLabel ? styles.first { $0.material == .label } : nil
        let separateLines = label.map { " Use line1 and line2 for \($0.id), leaving this field empty." } ?? ""
        var properties: [GenerationSchema.Property] = [
            .init(name: "stickerID", description: "The id of the sticker from the catalog", type: String.self,
                  guides: [.anyOf(styles.map(\.id))]),
            .init(name: "text", description: "The words to print on the sticker, following that sticker's text rules exactly\(separateLines)", type: String.self),
            .init(name: "secondText", description: Catalog.secondTextGuide(for: styles), type: String.self),
            .init(name: "flavour", description: Catalog.flavourGuide(for: styles), type: String.self,
                  guides: [.anyOf(["none"] + styles.flatMap(\.flavours))]),
            .init(name: "description", description: "One short sentence describing the moment, from what they said, in second person", type: String.self),
        ]
        if let label {
            properties += [
                .init(name: "line1", description: "For \(label.id) only, the required first line. If another ID is chosen, return empty.", type: String.self),
                .init(name: "line2", description: "For \(label.id) only, an optional second line. Prefer empty.", type: String.self),
            ]
        }
        return GenerationSchema(type: Self.self, properties: properties)
    }
}

/**
 * The catalog, as a tool: the model doesn't know the stickers until it looks them up. It counts its
 * calls, so a run can report whether the model actually used it.
 */
public final class StickerCatalogTool: Tool {
    public let name = "browse_sticker_catalog"
    public let description = "Lists eligible sticker IDs, visual descriptions, and exact text requirements. Call it before choosing."

    @Generable
    public struct Arguments {
        @Guide(description: "The feeling or kind of moment you're looking for a sticker for, in a few words")
        public var moment: String
    }

    private let calls = Mutex<[String]>([])
    private let catalogText: String

    public init(availableStyles: [StickerStyle] = Catalog.styles) {
        catalogText = Catalog.promptText(for: availableStyles)
    }

    /** the `moment` argument of each call so far */
    public var callLog: [String] { calls.withLock { $0 } }

    /** thrown when it asks for the catalog again after it already has it */
    struct AlreadyGiven: LocalizedError {
        var errorDescription: String? { "The model repeatedly requested the sticker catalog." }
    }

    @concurrent public func call(arguments: Arguments) async throws -> String {
        let count = calls.withLock { log in
            log.append(arguments.moment)
            return log.count
        }
        // Send the catalog once, remind the model on a repeat, and bound the tool loop.
        switch count {
        case 1: return catalogText
        case 2: return "Use the catalog already returned. If you chose a sticker ID, keep it. Continue drafting its copy."
        default: throw AlreadyGiven()
        }
    }
}

/**
 * Lets the model check a draft before committing. Returns PASS or the validation failures.
 */
public final class StickerValidationTool: Tool {
    public let name = "validate_sticker_text"
    public let description = "Validate sticker text against a sticker ID's character, word, and line limits. Call before finalising."

    @Generable
    public struct Arguments {
        @Guide(description: "The sticker id from the catalog")
        public var stickerID: String
        @Guide(description: "The draft text to validate, using | for line breaks")
        public var text: String
    }

    public init() {}

    @concurrent public func call(arguments: Arguments) async throws -> String {
        guard let style = Catalog.style(arguments.stickerID) else {
            return "FAIL: unknown sticker \(arguments.stickerID)"
        }
        let problems = PickCheck.textProblems(arguments.text, style: style)
        if problems.isEmpty { return "PASS" }
        return "FAIL: " + problems.joined(separator: "; ")
    }
}

public enum StickerPicker {
    public static let tunedPrompt = ProcessInfo.processInfo.environment["STICKERLAB_TUNED_PROMPT"] == "1"

    private static let opening = tunedPrompt
        ? "Make one sticker that brings back the moment in the voice note. Write in the narrator’s voice."
        : "Choose a sticker that captures what the narrator felt or what made the moment memorable."

    public static let instructions = instructions(catalogInline: false)

    public static func instructions(catalogInline: Bool) -> String {
        let catalog = catalogInline
            ? "Use the eligible sticker catalog in the prompt."
            : "Call browse_sticker_catalog once before choosing a sticker."
        return """
            \(opening)
            \(catalog)
            Choose an eligible sticker ID and write copy that fits its character, word, and line limits EXACTLY.
            Hard limits: text must be 2-20 characters and at most 4 words. Prefer one or two short words. Use | only when allowed.
            Leave secondText empty unless the style uses it, set flavour to none, and describe the moment in one short, accurate sentence addressed to the narrator.
            Example valid text: "back at gym" or "dad tried oat milk".
            Use validate_sticker_text to check a draft before returning. If it fails, shorten and re-check.
            If a draft is too long, shorten it before returning.
            """
    }

    /// Simulator and device fallback. Random copy still obeys the selected style's rules.
    public static func testCopy(for style: StickerStyle) -> StickerPick {
        let entries: [(String, String)] = switch style.material {
        case .chrome: [("today", "a little"), ("quiet", "for once"), ("sunny", "side up")]
        case .texts: [("well then|yeah same", ""), ("still here|me too", ""), ("big day|you got this", "")]
        default: [("small win", ""), ("good day", ""), ("hey|again", ""), ("still here", ""), ("oh wow", "")]
        }
        let candidates = entries.map { StickerPick(stickerID: style.id, text: $0.0, secondText: $0.1, description: "") }
        return candidates.filter { PickCheck.problems($0).isEmpty }.randomElement() ?? candidates[0]
    }

    public static func prompt(for scenario: Scenario) -> String {
        "Voice note:\n\"\(scenario.transcript)\""
    }
}

public enum StickerExperiment: String, CaseIterable {
    case baseline
    case inlineCatalog = "inline"
    case structuredLabel = "structured-label"
    case improved

    public var catalogInline: Bool { self != .baseline }
    public var usesStructuredLabel: Bool { self == .structuredLabel || self == .improved }
    public var maxAttempts: Int { self == .improved ? 5 : 10 }
}

@Generable
struct LabelLines {
    var line1: String
    var line2: String

    static func rules(for slot: StickerStyle.TextSlot) -> String {
        let perLine = slot.maxCharactersPerRow ?? slot.maxCharacters
        return """
            Write line1 and optional line2 instead of text or secondText. Prefer one short line.
            Each line allows at most \(perLine) characters. Combined, the lines allow \(slot.minCharacters)–\(slot.maxCharacters) characters and at most \(slot.maxWords) words.
            """
    }

    var text: String {
        let first = Self.cleaned(line1)
        let second = Self.cleaned(line2)
        return second.isEmpty ? first : first + "|" + second
    }

    private static func cleaned(_ line: String) -> String {
        // Embedded separators violate the one-line field. Leave a validation error in the assembled copy.
        line.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "|", with: "\n")
    }
}

struct LabelRepair {
    let slot: StickerStyle.TextSlot
    let keptFirst: String?
    let keptSecond: String?

    init(text: String, slot: StickerStyle.TextSlot, focused: Bool) {
        self.slot = slot
        let rows = text.components(separatedBy: "|").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        let perLine = slot.maxCharactersPerRow ?? slot.maxCharacters
        func fits(_ line: String) -> Bool {
            line.count >= slot.minCharacters && line.count <= perLine
                && line.count <= slot.maxCharacters - slot.minCharacters
                && PickCheck.wordCount(line) < slot.maxWords
                && !line.contains(where: \.isNewline)
        }
        // On an aggregate violation prefer the first already usable line.
        let first = focused && rows.count == 2 && fits(rows[0]) ? rows[0] : nil
        keptFirst = first
        keptSecond = focused && rows.count == 2 && first == nil && fits(rows[1]) ? rows[1] : nil
    }

    var instructions: String {
        guard let kept = keptFirst ?? keptSecond else { return LabelLines.rules(for: slot) }
        let chars = min(slot.maxCharactersPerRow ?? slot.maxCharacters, slot.maxCharacters - kept.count)
        let words = slot.maxWords - PickCheck.wordCount(kept)
        let target = keptFirst == nil ? "line1" : "line2"
        let keptField = keptFirst == nil ? "line2" : "line1"
        let optional = keptFirst == nil ? "line1 is required." : "Leave line2 empty if line1 captures the moment."
        return """
            Keep \(keptField) exactly: \(String(reflecting: kept)).
            Write only \(target), using at most \(chars) characters and \(words) \(words == 1 ? "word" : "words"). \(optional)
            """
    }

    func revisedText(_ copy: StickerTextRevision) -> String {
        LabelLines(line1: keptFirst ?? copy.text, line2: keptSecond ?? copy.secondText).text
    }
}

/** Shared checks for model drafts and final output. */
public enum PickCheck {
    public static func problems(_ pick: StickerPick) -> [String] {
        guard let style = Catalog.style(pick.stickerID) else { return ["unknown sticker \(pick.stickerID)"] }
        var problems = textProblems(pick.text, style: style) + secondTextProblems(pick.secondText, style: style)
        if pick.flavour != "none" { problems.append("flavour should be none for \(style.id)") }
        return problems
    }

    static func textProblems(_ text: String, style: StickerStyle) -> [String] {
        var problems = check(text, style.text, label: "text")
        if style.material == .arcade,
           text.contains(where: { !"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 !?.♥'-|".contains($0) }) {
            problems.append("text contains a character the sticker font cannot draw")
        }
        return problems
    }

    static func secondTextProblems(_ text: String, style: StickerStyle) -> [String] {
        if let slot = style.secondText { return check(text, slot, label: "secondText") }
        return text.isEmpty ? [] : ["secondText should be empty for \(style.id)"]
    }

    private static func check(_ text: String, _ slot: StickerStyle.TextSlot, label: String) -> [String] {
        var problems: [String] = []
        let rows = text.split(separator: "|", omittingEmptySubsequences: false)
        let count = rows.reduce(0) { $0 + $1.count }
        if !(slot.minCharacters...slot.maxCharacters).contains(count) {
            problems.append("\(label) has \(count) characters (allowed \(slot.minCharacters)–\(slot.maxCharacters))")
        }
        let words = wordCount(text)
        if words > slot.maxWords { problems.append("\(label) has \(words) words (max \(slot.maxWords))") }
        switch slot.letterCase {
        case .lowercase where text != text.lowercased(): problems.append("\(label) should be lowercase")
        case .uppercase where text != text.uppercased(): problems.append("\(label) should be uppercase")
        default: break
        }
        if !slot.rows.contains(rows.count) {
            problems.append("\(label) has \(rows.count) lines (allowed \(slot.rows.lowerBound)–\(slot.rows.upperBound))")
        }
        if rows.isEmpty || rows.contains(where: { $0.allSatisfy(\.isWhitespace) }) {
            problems.append("\(label) must have text on every line")
        }
        if text.contains(where: \.isNewline) {
            problems.append("\(label) must use | for line breaks where allowed")
        }
        if let max = slot.maxCharactersPerRow, rows.contains(where: { $0.count > max }) {
            problems.append("\(label) exceeds \(max) characters on a line")
        }
        return problems
    }

    static func wordCount(_ text: String) -> Int {
        text.split { $0.isWhitespace || $0 == "|" }.count
    }
}

@Generable
struct StickerTextRevision {
    @Guide(description: "Final main sticker copy, following the requested text limits.")
    var text: String
    @Guide(description: "Final second line. Supply a short nonempty phrase if the prompt requires it.")
    var secondText: String
}

struct CopyRequest {
    let prompt: String
    var labelLines = false
}

public struct CopyRetry: Codable, Sendable {
    public let originalPick: StickerPick
    public let originalProblems: [String]
    public let revisedPick: StickerPick?
    public let seconds: Double
    public let inputTokens: Int
    public let outputTokens: Int
    public let error: String?
    public let problems: [String]
}

public struct StickerAttempt: Codable, Sendable {
    public enum Kind: String, Codable, Sendable {
        case generation
        case inlineCatalogGeneration
        case copyRewrite
    }

    public let number: Int
    public let kind: Kind
    public let pick: StickerPick?
    public let problems: [String]
    public let error: String?
    public let seconds: Double
    public let inputTokens: Int
    public let outputTokens: Int
    public let catalogCalls: [String]

    public var passed: Bool { pick != nil && problems.isEmpty }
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
    /** Retains the original JSON field name so saved batches can be compared. */
    public let wordRetry: CopyRetry?
    public let availableStickerIDs: [String]?
    public let inputTokens: Int
    public let outputTokens: Int
    public let contextSize: Int
    public let toolCalls: [String]
    public let problems: [String]
    /** Present in runs that record every fresh session. */
    public let attempts: [StickerAttempt]?

    /** the typed material when it is one of the current catalog's; archived batches may name retired ones */
    public var knownMaterial: Material? { material.flatMap(Material.init(rawValue:)) }

    public var totalTokens: Int { inputTokens + outputTokens }
    public var contextUsed: Double { Double(totalTokens) / Double(max(contextSize, 1)) }
    public var firstSeconds: Double { firstPassSeconds ?? seconds }
}

#if os(macOS)
public enum Runner {
    public static var model: SystemLanguageModel { .default }

    /** Each model attempt starts a fresh session. A draft that passes ends the run. */
    public static func run(
        _ scenario: Scenario, run: Int, availableStyles: [StickerStyle]? = nil, variant: StickerExperiment = .improved
    ) async -> RunResult {
        let styles = availableStyles ?? Catalog.styles
        let schema = styles.isEmpty ? nil : StickerPick.schema(for: styles, structuredLabel: variant.usesStructuredLabel)
        let catalog = Catalog.promptText(for: styles, structuredLabel: variant.usesStructuredLabel)
        return await Self.run(scenario, run: run, availableStyles: availableStyles, variant: variant, generate: { tool, catalogInline in
            let validation = StickerValidationTool()
            let tools: [any Tool] = catalogInline ? [validation] : [tool, validation]
            let session = LanguageModelSession(model: model, tools: tools,
                                               instructions: StickerPicker.instructions(catalogInline: catalogInline))
            let voiceNote = StickerPicker.prompt(for: scenario)
            let prompt = catalogInline ? "Sticker catalog:\n\(catalog)\n\n\(voiceNote)" : voiceNote
            do {
                if let schema {
                    let response = try await session.respond(to: prompt, schema: schema)
                    var pick = try StickerPick(response.content)
                    if variant.usesStructuredLabel, Catalog.style(pick.stickerID)?.material == .label {
                        let lines = try LabelLines(response.content)
                        pick.text = lines.text
                        pick.secondText = ""
                    }
                    return (pick, response.usage.input.totalTokenCount, response.usage.output.totalTokenCount)
                }
                let response = try await session.respond(to: prompt, generating: StickerPick.self)
                return (response.content, response.usage.input.totalTokenCount, response.usage.output.totalTokenCount)
            } catch let error as LanguageModelSession.ToolCallError where error.underlyingError is StickerCatalogTool.AlreadyGiven {
                throw error.underlyingError
            }
        }, rewrite: rewriteCopy)
    }

    static func run(
        _ scenario: Scenario, run: Int, availableStyles: [StickerStyle]? = nil, variant: StickerExperiment = .baseline,
        generate: (StickerCatalogTool, Bool) async throws -> (pick: StickerPick, inputTokens: Int, outputTokens: Int),
        rewrite: (CopyRequest) async throws -> (copy: StickerTextRevision, inputTokens: Int, outputTokens: Int)
    ) async -> RunResult {
        let availableIDs = availableStyles.map { $0.map(\.id) }
        let styles = availableStyles ?? Catalog.styles
        let eligibleIDs = Set(styles.map(\.id))
        let clock = ContinuousClock()
        let start = clock.now
        var attempts: [StickerAttempt] = []
        var draft: StickerPick?
        var lastCopyRetry: CopyRetry?
        var catalogInline = variant.catalogInline

        if !styles.isEmpty {
            for number in 1...variant.maxAttempts {
                if Task.isCancelled { break }
                let attempt: StickerAttempt
                if let draft, let retry = await retryInvalidCopy(of: draft, scenario: scenario, variant: variant, rewrite: rewrite) {
                    lastCopyRetry = retry
                    attempt = StickerAttempt(number: number, kind: .copyRewrite, pick: retry.revisedPick,
                                             problems: retry.problems, error: retry.error, seconds: retry.seconds,
                                             inputTokens: retry.inputTokens, outputTokens: retry.outputTokens, catalogCalls: [])
                } else {
                    let tool = StickerCatalogTool(availableStyles: styles)
                    let generationStart = clock.now
                    let kind: StickerAttempt.Kind = catalogInline ? .inlineCatalogGeneration : .generation
                    do {
                        let response = try await generate(tool, catalogInline)
                        let problems = eligibleIDs.contains(response.pick.stickerID)
                            ? PickCheck.problems(response.pick) : ["sticker ID is ineligible"]
                        attempt = StickerAttempt(number: number, kind: kind, pick: response.pick,
                                                 problems: problems, error: problems.isEmpty ? nil : "Sticker rules failed.",
                                                 seconds: seconds(clock.now - generationStart),
                                                 inputTokens: response.inputTokens, outputTokens: response.outputTokens,
                                                 catalogCalls: tool.callLog)
                    } catch {
                        let catalogLoop = error is StickerCatalogTool.AlreadyGiven
                        if catalogLoop { catalogInline = true }
                        attempt = StickerAttempt(number: number, kind: kind, pick: nil,
                                                 problems: [isGuardrail(error) ? "model guardrail" : "generation failed"],
                                                 error: catalogLoop ? error.localizedDescription : String(describing: error),
                                                 seconds: seconds(clock.now - generationStart),
                                                 inputTokens: 0, outputTokens: 0, catalogCalls: tool.callLog)
                    }
                }
                attempts.append(attempt)
                if attempt.passed { break }
                if variant == .improved && attempt.problems == ["model guardrail"] { break }
                // Keep the latest eligible copy for the next rewrite. A failed model call leaves it available.
                if let pick = attempt.pick, eligibleIDs.contains(pick.stickerID), Catalog.style(pick.stickerID) != nil {
                    draft = pick
                }
            }
        }

        let last = attempts.last
        // Push the closest draft even when it never fully passes validation.
        let lastDraft = attempts.reversed().compactMap(\.pick).first
        let pick = last?.pick ?? lastDraft
        let problems = last?.problems ?? [styles.isEmpty ? "no eligible styles" : "cancelled"]
        let error = last?.error ?? (styles.isEmpty ? "No sticker styles are eligible today." : (last == nil ? "Cancelled." : nil))
        return RunResult(scenarioID: scenario.id, run: run, pick: pick,
                         material: lastDraft.flatMap { Catalog.style($0.stickerID)?.material.rawValue },
                         error: error, seconds: styles.isEmpty ? 0 : seconds(clock.now - start),
                         firstPassSeconds: attempts.first?.seconds ?? 0, wordRetry: lastCopyRetry,
                         availableStickerIDs: availableIDs,
                         inputTokens: attempts.first?.inputTokens ?? 0, outputTokens: attempts.first?.outputTokens ?? 0,
                         contextSize: model.contextSize, toolCalls: attempts.flatMap(\.catalogCalls),
                         problems: problems, attempts: attempts)
    }

    static func retryInvalidCopy(
        of pick: StickerPick, scenario: Scenario, variant: StickerExperiment = .baseline,
        rewrite: (CopyRequest) async throws -> (copy: StickerTextRevision, inputTokens: Int, outputTokens: Int) = rewriteCopy
    ) async -> CopyRetry? {
        let problems = PickCheck.problems(pick)
        guard !problems.isEmpty, let style = Catalog.style(pick.stickerID) else { return nil }
        let reviseText = !PickCheck.textProblems(pick.text, style: style).isEmpty
        let secondSlot = PickCheck.secondTextProblems(pick.secondText, style: style).isEmpty ? nil : style.secondText
        let focused = variant == .improved
        let label = variant.usesStructuredLabel && style.material == .label && reviseText
            ? LabelRepair(text: pick.text, slot: style.text, focused: focused) : nil

        let clock = ContinuousClock()
        let start = clock.now
        let textInstruction = reviseText ? revisionInstruction("text", original: pick.text, slot: style.text) : nil
        let secondInstruction = secondSlot.map { revisionInstruction("secondText", original: pick.secondText, slot: $0) }
        let copyInstructions: String
        if let label {
            copyInstructions = "Rejected copy: \(String(reflecting: pick.text)).\n\(label.instructions)"
        } else if focused {
            copyInstructions = [textInstruction, secondInstruction].compactMap { $0 }.joined(separator: "\n")
                + "\nReturn empty strings for fields omitted from this request."
        } else {
            let main = textInstruction ?? "Keep text exactly as written: \(String(reflecting: pick.text))."
            let second = secondInstruction ?? (style.secondText == nil
                ? "Leave secondText empty for this sticker."
                : "Keep secondText exactly as written: \(String(reflecting: pick.secondText)).")
            copyInstructions = main + "\n" + second
        }
        let grounding = focused ? "Keep the revised copy grounded in this note. Use only details and names supported by it.\n\n" : ""
        let prompt = """
            \(StickerPicker.prompt(for: scenario))

            \(grounding)Validation issues:
            \(problems.joined(separator: "\n"))

            \(copyInstructions)
            """

        do {
            let response = try await rewrite(CopyRequest(prompt: prompt, labelLines: label != nil))
            var revised = pick
            if let label { revised.text = label.revisedText(response.copy) }
            else if reviseText { revised.text = response.copy.text }
            if secondSlot != nil { revised.secondText = response.copy.secondText }
            if style.secondText == nil { revised.secondText = "" }
            revised.flavour = "none"
            let remaining = PickCheck.problems(revised)
            return CopyRetry(originalPick: pick, originalProblems: problems, revisedPick: revised,
                             seconds: seconds(clock.now - start),
                             inputTokens: response.inputTokens, outputTokens: response.outputTokens,
                             error: remaining.isEmpty ? nil : "Sticker rules still failed after the copy retry.",
                             problems: remaining)
        } catch {
            return CopyRetry(originalPick: pick, originalProblems: problems, revisedPick: nil,
                             seconds: seconds(clock.now - start), inputTokens: 0, outputTokens: 0,
                             error: String(describing: error), problems: [isGuardrail(error) ? "model guardrail" : "copy retry failed"])
        }
    }

    private static func rewriteCopy(_ request: CopyRequest) async throws -> (copy: StickerTextRevision, inputTokens: Int, outputTokens: Int) {
        let session = LanguageModelSession(model: model, instructions: """
            Write very short sticker copy. Keep the central idea in as few words as the rules allow.
            Replace rejected copy with a new phrase. Use the voice note to fill missing required copy.
            Follow all character, word, and line limits strictly: 2-20 characters, at most 4 words.
            Return only the requested copy fields. Shorten aggressively; one or two words is ideal.
            """)
        if request.labelLines {
            let response = try await session.respond(to: request.prompt, generating: LabelLines.self)
            let copy = StickerTextRevision(text: response.content.line1, secondText: response.content.line2)
            return (copy, response.usage.input.totalTokenCount, response.usage.output.totalTokenCount)
        }
        let response = try await session.respond(to: request.prompt, generating: StickerTextRevision.self)
        return (response.content, response.usage.input.totalTokenCount, response.usage.output.totalTokenCount)
    }

    static func isGuardrail(_ error: Error) -> Bool {
        if let error = error as? LanguageModelError {
            switch error {
            case .guardrailViolation, .refusal: return true
            default: break
            }
        }
        // The current on-device runtime can surface these guardrails as plain model errors.
        let message = String(describing: error)
        return ["May contain sensitive content", "May contain unsafe content", "Response may contain sensitive or unsafe content"].contains(message)
    }

    private static func revisionInstruction(_ field: String, original: String, slot: StickerStyle.TextSlot) -> String {
        let tightLimit = slot.maxCharacters <= 10 ? " Prefer one short word, such as a name or noun from the note." : ""
        let rules = Catalog.rule(slot) + tightLimit
        if original.allSatisfy(\.isWhitespace) {
            return "Write the required \(field) from the voice note. \(rules)"
        }
        return "Replace the rejected \(field) \(String(reflecting: original)) with a short phrase. \(rules)"
    }

    private static func seconds(_ d: Duration) -> Double {
        Double(d.components.seconds) + Double(d.components.attoseconds) / 1e18
    }
}
#endif
