import Foundation
import FoundationModels
import StickerLabCore

/**
 * Runs every scenario three times against the on-device model, prints what it picked as it goes,
 * and writes Results/<time>/report.md, results.json and catalog.json.
 * `swift run stickerlab [runs]` (default 3) simulates one note per day.
 * Use --daily for five notes per day or --independent for runs without history.
 * For a paired comparison, pass --variant=<preset> and --eligible-from=<results.json>.
 */

// print each line as it happens, even through a pipe
setvbuf(stdout, nil, _IOLBF, 0)

let model = Runner.model
guard case .available = model.availability else {
    print("The on-device model isn't available: \(model.availability). Turn on Apple Intelligence and try again.")
    exit(1)
}

let arguments = CommandLine.arguments.dropFirst()
let variantName = arguments.first { $0.hasPrefix("--variant=") }.map { String($0.dropFirst("--variant=".count)) } ?? "improved"
guard let variant = StickerExperiment(rawValue: variantName) else {
    print("Unknown variant \(variantName). Use \(StickerExperiment.allCases.map(\.rawValue).joined(separator: ", ")).")
    exit(1)
}
let sourcePath = arguments.first { $0.hasPrefix("--eligible-from=") }.map { String($0.dropFirst("--eligible-from=".count)) }
struct RecordedEligibility: Decodable {
    let scenarioID: String
    let availableStickerIDs: [String]?
}
let frozenEligibility: [String: [StickerStyle]]?
if let sourcePath {
    let records = try JSONDecoder().decode([RecordedEligibility].self, from: Data(contentsOf: URL(fileURLWithPath: sourcePath)))
    var byScenario: [String: [StickerStyle]] = [:]
    for scenario in Scenarios.all {
        let matches = records.filter { $0.scenarioID == scenario.id }
        guard matches.count == 1, let ids = matches.first?.availableStickerIDs else {
            print("Eligibility source must contain one explicit list for \(scenario.id).")
            exit(1)
        }
        let styles = ids.compactMap(Catalog.style)
        guard styles.count == ids.count, Set(ids).count == ids.count else {
            print("Eligibility source contains unknown or duplicate IDs for \(scenario.id).")
            exit(1)
        }
        byScenario[scenario.id] = styles
    }
    frozenEligibility = byScenario
} else {
    frozenEligibility = nil
}
let daily = sourcePath == nil && !arguments.contains("--independent")
let runs = arguments.first { !$0.hasPrefix("--") }.flatMap(Int.init) ?? 3
guard runs > 0 else {
    print("The number of runs must be positive.")
    exit(1)
}
let toolTokens = variant.catalogInline ? 0 : try await model.tokenCount(for: [StickerCatalogTool()])
let fixed = try await model.tokenCount(for: Instructions(StickerPicker.instructions(catalogInline: variant.catalogInline))) + toolTokens
let catalogTokens = try await model.tokenCount(for: Prompt(Catalog.promptText(for: Catalog.styles, structuredLabel: variant.usesStructuredLabel)))
print("On-device model · context \(model.contextSize) tokens · instructions + tool schema \(fixed) · catalog \(catalogTokens)")
print("catalog order (\(Catalog.styles.count) styles): \(Catalog.order)")
let promptMode = StickerPicker.tunedPrompt ? " · tuned system prompt" : ""
let attemptsPerDay = arguments.contains("--daily") ? 5 : 1
let dailyMode: String
if let sourcePath {
    dailyMode = " · eligibility fixed from \(sourcePath)"
} else {
    dailyMode = daily ? " · rolling seven-day history, \(attemptsPerDay) attempts per simulated day" : " · independent attempts"
}
if StickerPicker.tunedPrompt { print("Tuned system prompt enabled") }
print("\(Scenarios.all.count) scenarios × \(runs) runs · \(variant.rawValue) · up to \(variant.maxAttempts) fresh sessions per note\n")
if daily { print("Simulating \(attemptsPerDay) \(attemptsPerDay == 1 ? "voice note" : "voice notes") per day with one user's style history.\n") }

let scheduledRuns = daily
    ? (1...runs).flatMap { run in Scenarios.all.map { (scenario: $0, run: run) } }
    : Scenarios.all.flatMap { scenario in (1...runs).map { (scenario: scenario, run: $0) } }
let calendar = Calendar.current
let firstDay = calendar.startOfDay(for: .now)
var history = StickerStyleHistory()
var results: [RunResult] = []
for (index, attempt) in scheduledRuns.enumerated() {
    let dayOffset = index / attemptsPerDay
    let date = calendar.date(byAdding: .day, value: dayOffset, to: firstDay) ?? firstDay
    let availableStyles = frozenEligibility?[attempt.scenario.id] ?? (daily ? history.availableStyles(on: date, calendar: calendar) : nil)
    let r = await Runner.run(attempt.scenario, run: attempt.run, availableStyles: availableStyles, variant: variant)
    if daily, let material = r.material, r.pick != nil, r.problems.isEmpty {
        history.record(material, on: date, calendar: calendar)
    }
    results.append(r)
    let pick = r.pick.map { p in
        "\(p.stickerID)\(r.material.map { $0.rawValue == p.stickerID ? "" : "=\($0.rawValue)" } ?? "") \"\(p.text)\(p.secondText.isEmpty ? "" : " / \(p.secondText)")\"\(p.flavour == "none" ? "" : " (\(p.flavour))")"
    } ?? "ERROR \(r.error ?? "")"
    let ok = r.problems.isEmpty ? "ok" : "✗ \(r.problems.joined(separator: "; "))"
    let attempts = r.attempts ?? []
    let retryTime = attempts.count > 1 ? " + \(formattedTime(attempts.dropFirst().map(\.seconds).reduce(0, +))) retry" : ""
    let time = "\(formattedTime(r.firstSeconds)) first\(retryTime) = \(formattedTime(r.seconds)) total"
    let label = daily ? "day \(dayOffset + 1) · \(attempt.scenario.id)" : attempt.scenario.id
    print(String(format: "%-15@ #%d  %@  %4d tok (%2.0f%%)  catalog:%d  sessions:%d/\(variant.maxAttempts)  %@  %@",
                 label as NSString, attempt.run, time as NSString, r.totalTokens, r.contextUsed * 100, r.toolCalls.count,
                 attempts.count, pick as NSString, ok as NSString))
}

// MARK: - summary and files

let ok = results.filter { $0.pick != nil }
let modelAttempts = results.filter { $0.availableStickerIDs != [] }
let attempts = results.flatMap { $0.attempts ?? [] }
let retries = attempts.filter { $0.number > 1 }
let exhausted = results.filter { $0.pick == nil && $0.problems != ["model guardrail"] && $0.attempts?.count == variant.maxAttempts }.count
let guardrails = results.filter { $0.problems == ["model guardrail"] }.count
let passesByAttempt = Dictionary(grouping: ok.compactMap { $0.attempts?.last?.number }, by: { $0 })
    .sorted { $0.key < $1.key }
    .map { "attempt \($0.key) → \($0.value.count)" }.joined(separator: ", ")
func formattedTime(_ seconds: Double) -> String { String(format: "%.2fs", seconds) }
func timing(_ values: [Double]) -> String {
    let times = values.sorted()
    guard let max = times.last else { return "— (0 attempts)" }
    let median = (times[(times.count - 1) / 2] + times[times.count / 2]) / 2
    return "median \(formattedTime(median)) · max \(formattedTime(max)) · \(times.count) attempts"
}
let valid = results.filter { $0.problems.isEmpty }.count
let usedTool = results.filter { !$0.toolCalls.isEmpty }.count
let calledOnce = results.filter { $0.toolCalls.count == 1 }.count
let maxTokens = ok.map(\.totalTokens).max() ?? 0
let meanTokens = ok.isEmpty ? 0 : ok.map(\.totalTokens).reduce(0, +) / ok.count

let summary = """
    runs: \(results.count) · failed: \(modelAttempts.count - ok.count) · skipped, no eligible styles: \(results.count - modelAttempts.count)
    within the sticker's rules: \(valid)/\(results.count)
    called the catalog tool: \(usedTool)/\(results.count) · exactly once: \(calledOnce) · total calls: \(results.map { $0.toolCalls.count }.reduce(0, +))
    model sessions: \(attempts.count) · retry sessions: \(retries.count) · still failing at \(variant.maxAttempts) chances: \(exhausted) · guardrail stops: \(guardrails)
    passes by attempt: \(passesByAttempt.isEmpty ? "none" : passesByAttempt)
    first-pass time: \(timing(modelAttempts.map(\.firstSeconds)))
    retry session time: \(timing(retries.map(\.seconds)))
    total time for model attempts: \(timing(modelAttempts.map(\.seconds))) · sum \(formattedTime(modelAttempts.map(\.seconds).reduce(0, +)))
    time to a valid sticker: \(timing(ok.map(\.seconds)))
    first-pass tokens for returned picks: mean \(meanTokens) · max \(maxTokens) of \(model.contextSize) (\(Int(Double(maxTokens) / Double(model.contextSize) * 100))%)
    """
print("\n" + summary)

let stamp = ISO8601DateFormatter().string(from: .now).replacingOccurrences(of: ":", with: "-")
let dir = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
    .appendingPathComponent("Results/\(stamp)")
try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
let encoder = JSONEncoder()
encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
try encoder.encode(results).write(to: dir.appendingPathComponent("results.json"))
try encoder.encode(Catalog.styles).write(to: dir.appendingPathComponent("catalog.json"))
if daily { try encoder.encode(history).write(to: dir.appendingPathComponent("daily-history.json")) }

func markdownCell(_ value: String) -> String {
    value.components(separatedBy: .newlines).joined(separator: " ")
        .replacingOccurrences(of: "|", with: "\\|")
}

func stickerText(_ pick: StickerPick) -> String {
    let lines = [pick.text, pick.secondText].filter { !$0.isEmpty }.joined(separator: " / ")
    return lines + (pick.flavour == "none" ? "" : " (\(pick.flavour))")
}

var md = "# Sticker picks, on-device model\n\n\(stamp) · \(variant.rawValue) · context \(model.contextSize) tokens · instructions + tool schema \(fixed) tokens · catalog \(catalogTokens) tokens · order: \(Catalog.order)\(promptMode)\(dailyMode)\n\n```\n\(summary)\n```\n"
if daily || frozenEligibility != nil {
    md += "\n## Style eligibility\n\n| \(daily ? "day" : "run") | note | eligible IDs before the pick | displayed material |\n|---|---|---|---|\n"
    for (index, r) in results.enumerated() {
        let eligible = r.availableStickerIDs?.joined(separator: ", ") ?? ""
        let displayed = r.pick != nil && r.problems.isEmpty ? r.material : nil
        md += "| \(daily ? index / attemptsPerDay + 1 : r.run) | \(r.scenarioID) | \(eligible.isEmpty ? "—" : eligible) | \(displayed?.rawValue ?? "—") |\n"
    }
}
for scenario in Scenarios.all {
    md += "\n## \(scenario.title)\n\n> \(scenario.transcript)\n\n| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |\n|---|---|---|---|---|---|---|---|---|\n"
    for r in results where r.scenarioID == scenario.id {
        let sessions = r.attempts ?? []
        let used = "\(sessions.count)/\(variant.maxAttempts)"
        let result = r.pick != nil ? "passed on \(sessions.count)"
            : r.problems == ["model guardrail"] ? "guardrail" : sessions.isEmpty ? "skipped" : "failed"
        let checks = r.problems.isEmpty ? "ok" : r.problems.joined(separator: "; ")
        let sticker = r.material?.rawValue ?? "—"
        let copy = r.pick.map(stickerText) ?? "—"
        let description = r.pick?.description ?? r.error ?? ""
        md += "| \(r.run) | \(used) | \(result) | \(sticker) | \(markdownCell(copy)) | \(markdownCell(description)) | \(formattedTime(r.seconds)) | \(r.toolCalls.count) | \(markdownCell(checks)) |\n"
    }
    let scenarioAttempts = results.filter { $0.scenarioID == scenario.id }
    if scenarioAttempts.contains(where: { !($0.attempts ?? []).isEmpty }) {
        md += "\n| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |\n|---|---|---|---|---|---|---|---|---|---|\n"
        for r in scenarioAttempts {
            for attempt in r.attempts ?? [] {
                let kind = switch attempt.kind {
                case .generation: "generation"
                case .inlineCatalogGeneration: "generation with inline catalog"
                case .copyRewrite: "copy rewrite"
                }
                let copy = attempt.pick.map(stickerText) ?? "—"
                let checks = attempt.pick == nil ? attempt.error ?? attempt.problems.joined(separator: "; ")
                    : attempt.problems.joined(separator: "; ")
                md += "| \(r.run) | \(attempt.number) | \(kind) | \(attempt.passed ? "passed" : "failed") | \(markdownCell(attempt.pick?.stickerID ?? "—")) | \(markdownCell(copy)) | \(markdownCell(checks)) | \(formattedTime(attempt.seconds)) | \(attempt.inputTokens + attempt.outputTokens) | \(attempt.catalogCalls.count) |\n"
            }
        }
    }
}
try md.write(to: dir.appendingPathComponent("report.md"), atomically: true, encoding: .utf8)
print("\nwrote \(dir.path)")
