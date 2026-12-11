import Foundation
@testable import StickerLabCore
import Testing

struct StickerRequirementsTests {
    @Test func simulatorCopyPassesForEachEligibleStyle() {
        for style in Catalog.styles {
            for _ in 0..<10 {
                let pick = StickerPicker.testCopy(for: style)
                #expect(pick.stickerID == style.id)
                #expect(PickCheck.problems(pick).isEmpty, "\(style.material)")
            }
        }
    }

    @Test func appShowcaseTextPassesForAllTenStyles() throws {
        let examples: [Material: (String, String)] = [
            .candy: ("candy", ""),
            .chrome: ("chrome", "foil"),
            .label: ("printed|label", ""),
            .diecut: ("I ♥ ME", ""),
            .pixel: ("OOPS!", ""),
            .disc: ("WEIRD HUH?", ""),
            .badge: ("SO MUCH", ""),
            .collage: ("forever|young", ""),
            .texts: ("lol i failed|lol me too", ""),
            .arcade: ("GAME|OVER", ""),
        ]
        #expect(Set(Catalog.styles.map(\.material)) == Set(examples.keys))
        for style in Catalog.styles {
            let (text, secondText) = try #require(examples[style.material])
            let pick = StickerPick(stickerID: style.id, text: text, secondText: secondText, description: "")
            #expect(PickCheck.problems(pick).isEmpty, "\(style.material)")
        }
    }

    @Test func catalogUsesOpaqueIDsWithVisualDescriptionsAndRules() {
        let prompt = Catalog.promptText
        let ids = Set(Catalog.styles.map(\.id))
        #expect(ids == Set((1...10).map { "sticker\($0)" }))
        for style in Catalog.styles {
            #expect(prompt.contains("id: \(style.id)\ndescription: \(style.description)\ntext: "))
            #expect(!prompt.contains("id: \(style.material.rawValue)\n"))
        }
    }

    @Test func catalogReturnsEligibleStylesOnceAndBoundsRepeatedCalls() async throws {
        let label = try #require(Catalog.styles.first { $0.material == .label })
        let candy = try #require(Catalog.styles.first { $0.material == .candy })
        let tool = StickerCatalogTool(availableStyles: [label])
        let args = StickerCatalogTool.Arguments(moment: "good news")
        let catalog = try await tool.call(arguments: args)
        #expect(catalog.contains("id: \(label.id)"))
        #expect(!catalog.contains("id: \(candy.id)"))
        let reminder = try await tool.call(arguments: args)
        #expect(reminder.contains("Use the catalog already returned."))
        await #expect(throws: StickerCatalogTool.AlreadyGiven.self) {
            try await tool.call(arguments: args)
        }
        #expect(tool.callLog.count == 3)
    }

    @Test func everyTextFieldRejectsOverlongPhrases() {
        let phrase = "we decided to stay a little longer than we thought we would"
        for style in Catalog.styles {
            let secondText = style.secondText == nil ? "" : phrase
            let pick = StickerPick(stickerID: style.id, text: phrase, secondText: secondText, description: "")
            let problems = PickCheck.problems(pick)
            let fields = style.secondText == nil ? ["text"] : ["text", "secondText"]
            for field in fields {
                for unit in ["characters", "words"] {
                    #expect(problems.contains { $0.hasPrefix("\(field) has ") && $0.contains(" \(unit) ") })
                }
            }
        }
    }

    @Test func validatorRejectsEmptyAndMissingLines() throws {
        let texts = try #require(Catalog.styles.first { $0.material == .texts })
        let emptyLine = StickerPick(stickerID: texts.id, text: "that happened| ", description: "")
        #expect(PickCheck.problems(emptyLine).contains("text must have text on every line"))
        let missingBreak = StickerPick(stickerID: texts.id, text: "just one message", description: "")
        #expect(PickCheck.problems(missingBreak).contains("text has 1 lines (allowed 2–2)"))
    }

    @Test func validDraftSkipsTheFreshSession() async throws {
        let candy = try #require(Catalog.styles.first { $0.material == .candy })
        let note = try #require(Scenarios.all.first)
        let pick = StickerPick(stickerID: candy.id, text: "sweet", description: "")
        let retry = await Runner.retryInvalidCopy(of: pick, scenario: note) { _ in
            Issue.record("A valid draft should pass without asking the model for a rewrite.")
            return (StickerTextRevision(text: "", secondText: ""), 0, 0)
        }
        #expect(retry == nil)
    }

    @Test func perLineViolationTriggersCopyRetryEvenWithinTotalCaps() async throws {
        let label = try #require(Catalog.styles.first { $0.material == .label })
        let note = try #require(Scenarios.all.first { $0.id == "gym-back" })
        let pick = StickerPick(stickerID: label.id, text: "back at the gym", description: "You got back to the gym.")
        let outcome = await Runner.retryInvalidCopy(of: pick, scenario: note) { prompt in
            #expect(prompt.prompt.contains(note.transcript))
            #expect(prompt.prompt.contains("text exceeds 12 characters on a line"))
            return (StickerTextRevision(text: "back at gym", secondText: ""), 12, 4)
        }
        let retry = try #require(outcome)
        #expect(retry.originalProblems == ["text exceeds 12 characters on a line"])
        #expect(retry.problems.isEmpty)
        #expect(retry.revisedPick == StickerPick(stickerID: label.id, text: "back at gym", description: pick.description))
    }

    @Test func missingChromeLineGetsOneRetryAndStillInvalidCopyIsRejected() async throws {
        let chrome = try #require(Catalog.styles.first { $0.material == .chrome })
        let note = try #require(Scenarios.all.first { $0.id == "dad-cafe" })
        let pick = StickerPick(stickerID: chrome.id, text: "cafe", description: "")
        var rewriteCalls = 0
        let outcome = await Runner.retryInvalidCopy(of: pick, scenario: note) { prompt in
            rewriteCalls += 1
            #expect(prompt.prompt.contains("Write the required secondText from the voice note."))
            return (StickerTextRevision(text: "ignored", secondText: "with father"), 12, 4)
        }
        let retry = try #require(outcome)
        #expect(retry.revisedPick?.text == "cafe")
        #expect(retry.problems == ["secondText has 11 characters (allowed 2–10)"])
        #expect(retry.error != nil)
        #expect(rewriteCalls == 1)
    }

    @Test func scenarioStopsOnTheFirstPassingAttempt() async throws {
        let label = try #require(Catalog.styles.first { $0.material == .label })
        let note = try #require(Scenarios.all.first)
        var catalogTools: [StickerCatalogTool] = []
        var rewrites = 0
        let result = await Runner.run(note, run: 1, availableStyles: [label], generate: { tool, inline in
            catalogTools.append(tool)
            if catalogTools.count == 1 {
                #expect(!inline)
                throw StickerCatalogTool.AlreadyGiven()
            }
            #expect(inline)
            return (StickerPick(stickerID: label.id, text: "walk pink sky unreal", description: ""), 12, 4)
        }, rewrite: { _ in
            rewrites += 1
            let text = rewrites == 1 ? "walk pink sky unreal" : "pink sky|unreal"
            return (StickerTextRevision(text: text, secondText: ""), 12, 4)
        })
        #expect(catalogTools.count == 2)
        #expect(catalogTools.first !== catalogTools.last)
        #expect(rewrites == 2)
        #expect(result.attempts?.map(\.kind) == [.generation, .inlineCatalogGeneration, .copyRewrite, .copyRewrite])
        #expect(result.attempts?.map(\.passed) == [false, false, false, true])
        #expect(result.pick?.text == "pink sky|unreal")
        #expect(result.pick?.stickerID == label.id)
    }

    @Test func scenarioStopsAfterTenTotalChancesWhenCopyNeverPasses() async throws {
        let label = try #require(Catalog.styles.first { $0.material == .label })
        let note = try #require(Scenarios.all.first)
        var generations = 0
        var rewrites = 0
        let result = await Runner.run(note, run: 1, availableStyles: [label], generate: { _, _ in
            generations += 1
            return (StickerPick(stickerID: label.id, text: "walk pink sky unreal", description: ""), 12, 4)
        }, rewrite: { _ in
            rewrites += 1
            return (StickerTextRevision(text: "walk pink sky unreal", secondText: ""), 12, 4)
        })
        #expect(generations == 1)
        #expect(rewrites == 9)
        #expect(result.attempts?.map(\.number) == Array(1...10))
        // The lab retains the rejected draft for diagnostics, marked with validation failures.
        #expect(result.pick?.text == "walk pink sky unreal")
        #expect(result.attempts?.allSatisfy { !$0.passed } == true)
        #expect(result.problems == ["text exceeds 12 characters on a line"])
    }

    @Test func structuredLabelTrimsLineEdgesAndValidatesBothBudgets() throws {
        let label = try #require(Catalog.styles.first { $0.material == .label })
        let lines = LabelLines(line1: " back at gym ", line2: " legs jelly ")
        let pick = StickerPick(stickerID: label.id, text: lines.text, description: "")
        #expect(pick.text == "back at gym|legs jelly")
        #expect(PickCheck.problems(pick) == ["text has 21 characters (allowed 2–20)", "text has 5 words (max 4)"])
        #expect(LabelLines(line1: "legs jelly", line2: " ").text == "legs jelly")
    }

    @Test func focusedLabelRepairKeepsTheValidLineAndAllocatesRemainingBudget() async throws {
        let label = try #require(Catalog.styles.first { $0.material == .label })
        let note = try #require(Scenarios.all.first)
        let pick = StickerPick(stickerID: label.id, text: "back at gym|legs jelly", description: "")
        let outcome = await Runner.retryInvalidCopy(of: pick, scenario: note, variant: .improved) { request in
            #expect(request.labelLines)
            #expect(request.prompt.contains("at most 9 characters and 1 word"))
            #expect(request.prompt.contains(note.transcript))
            #expect(request.prompt.contains("Use only details and names supported by it."))
            return (StickerTextRevision(text: "ignored", secondText: "jelly"), 12, 4)
        }
        let retry = try #require(outcome)
        #expect(retry.revisedPick?.text == "back at gym|jelly")
        #expect(retry.problems.isEmpty)
    }

    @Test func improvedVariantStopsOnGuardrailAndCapsOtherFailuresAtFive() async throws {
        struct ModelGuardrail: Error, CustomStringConvertible {
            var description: String { "May contain sensitive content" }
        }
        let label = try #require(Catalog.styles.first { $0.material == .label })
        let note = try #require(Scenarios.all.first)
        let guardrail = await Runner.run(note, run: 1, availableStyles: [label], variant: .improved, generate: { _, inline in
            #expect(inline)
            throw ModelGuardrail()
        }, rewrite: { _ in
            Issue.record("A blocked note has no draft to rewrite.")
            return (StickerTextRevision(text: "", secondText: ""), 0, 0)
        })
        #expect(guardrail.attempts?.count == 1)
        #expect(guardrail.problems == ["model guardrail"])

        let failed = await Runner.run(note, run: 1, availableStyles: [label], variant: .improved, generate: { _, _ in
            (StickerPick(stickerID: label.id, text: "this line is over the cap", description: ""), 12, 4)
        }, rewrite: { _ in
            (StickerTextRevision(text: "this line is over the cap", secondText: ""), 12, 4)
        })
        #expect(failed.attempts?.count == 5)
        #expect(failed.pick?.text == "this line is over the cap")
        #expect(failed.attempts?.allSatisfy { !$0.passed } == true)
        #expect(!failed.problems.isEmpty)
    }

    /** The checked-in November batches name retired materials (glass, denim…): they must still decode, raw names intact. */
    @Test func archivedBatchDecodesWithRetiredMaterialNames() throws {
        let packageRoot = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let url = packageRoot.appending(path: "Results/2026-11-27T16-38-31Z/results.json")
        let results = try JSONDecoder().decode([RunResult].self, from: Data(contentsOf: url))
        #expect(!results.isEmpty)
        #expect(results.contains { $0.material == "glass" && $0.knownMaterial == nil })
        #expect(results.contains { $0.material == "candy" && $0.knownMaterial == .candy })

        let reencoded = try JSONEncoder().encode(results)
        #expect(String(data: reencoded, encoding: .utf8)?.contains(#""glass""#) == true)
    }
}
