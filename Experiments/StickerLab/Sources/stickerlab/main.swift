import Foundation
import FoundationModels
import StickerLabCore

/**
 * Runs every scenario three times against the on-device model, prints what it picked as it goes,
 * and writes Results/<time>/report.md, results.json and catalog.json.
 * `swift run stickerlab [runs]` (default 3). Add --daily to simulate five voice notes per day.
 */

// print each line as it happens, even through a pipe
setvbuf(stdout, nil, _IOLBF, 0)

let model = Runner.model
guard case .available = model.availability else {
    print("The on-device model isn't available: \(model.availability). Turn on Apple Intelligence and try again.")
    exit(1)
}

let arguments = CommandLine.arguments.dropFirst()
let daily = arguments.contains("--daily")
let runs = arguments.first { $0 != "--daily" }.flatMap(Int.init) ?? 3
guard runs > 0 else {
    print("The number of runs must be positive.")
    exit(1)
}
let fixed = try await model.tokenCount(for: Instructions(StickerPicker.instructions)) + model.tokenCount(for: [StickerCatalogTool()])
let catalogTokens = try await model.tokenCount(for: Prompt(Catalog.promptText))
print("On-device model · context \(model.contextSize) tokens · instructions + tool schema \(fixed) · catalog \(catalogTokens)")
print("catalog order (\(Catalog.styles.count) styles): \(Catalog.order)")
let lengthMode = Catalog.wordLimitsOnly ? " · text length measured in words only · one retry for word-cap violations" : ""
let catalogMode = Catalog.hideCandyAndChrome ? " · candy and chrome hidden" : ""
let feelMode = Catalog.feelGuidance ? " · refined feel guidance" : ""
let promptMode = StickerPicker.tunedPrompt ? " · tuned system prompt" : ""
let attemptsPerDay = 5
let dailyMode = daily ? " · daily style history, \(attemptsPerDay) attempts per simulated day" : ""
if Catalog.feelGuidance { print("Refined catalog feel guidance enabled") }
if StickerPicker.tunedPrompt { print("Tuned system prompt enabled") }
if Catalog.wordLimitsOnly { print("Text length measured in words only, with one retry for word-cap violations") }
let widenedLength = Catalog.wordLimitsOnly ? "3 words" : "20 characters, 3 words"
print("\(Scenarios.all.count) scenarios × \(runs) runs\(Catalog.wideLimits ? " · TEST: glass and vinyl widened to \(widenedLength)" : "")\n")
if daily { print("Simulating \(attemptsPerDay) voice notes per day with one user's style history.\n") }

let attempts = daily
    ? (1...runs).flatMap { run in Scenarios.all.map { (scenario: $0, run: run) } }
    : Scenarios.all.flatMap { scenario in (1...runs).map { (scenario: scenario, run: $0) } }
let calendar = Calendar.current
let firstDay = calendar.startOfDay(for: .now)
var history = StickerStyleHistory()
var results: [RunResult] = []
for (index, attempt) in attempts.enumerated() {
    let dayOffset = index / attemptsPerDay
    let date = calendar.date(byAdding: .day, value: dayOffset, to: firstDay) ?? firstDay
    let availableStyles = daily ? history.availableStyles(on: date, calendar: calendar) : nil
    let r = await Runner.run(attempt.scenario, run: attempt.run, availableStyles: availableStyles)
    if daily, let material = r.material, r.pick != nil, r.problems.isEmpty {
        history.record(material, on: date, calendar: calendar)
    }
    results.append(r)
    let pick = r.pick.map { p in
        "\(p.stickerID)\(r.material.map { $0 == p.stickerID ? "" : "=\($0)" } ?? "") \"\(p.text)\(p.secondText.isEmpty ? "" : " / \(p.secondText)")\"\(p.flavour == "none" ? "" : " (\(p.flavour))")"
    } ?? "ERROR \(r.error ?? "")"
    let ok = r.problems.isEmpty ? "ok" : "✗ \(r.problems.joined(separator: "; "))"
    let retryTime = r.wordRetry.map { " + \(formattedTime($0.seconds)) retry" } ?? ""
    let time = "\(formattedTime(r.firstSeconds)) first\(retryTime) = \(formattedTime(r.seconds)) total"
    let label = daily ? "day \(dayOffset + 1) · \(attempt.scenario.id)" : attempt.scenario.id
    print(String(format: "%-15@ #%d  %@  %4d tok (%2.0f%%)  tools:%d%@  %@  %@",
                 label as NSString, attempt.run, time as NSString, r.totalTokens, r.contextUsed * 100, r.toolCalls.count,
                 (r.toolRemoved ? " (tool taken away)" : "") as NSString, pick as NSString, ok as NSString))
}

// MARK: - summary and files

let ok = results.filter { $0.pick != nil }
let retried = results.filter { $0.wordRetry != nil }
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
let toolRemoved = results.filter(\.toolRemoved).count
let maxTokens = ok.map(\.totalTokens).max() ?? 0
let meanTokens = ok.isEmpty ? 0 : ok.map(\.totalTokens).reduce(0, +) / ok.count

let summary = """
    runs: \(results.count) · failed: \(results.count - ok.count)
    within the sticker's rules: \(valid)/\(results.count)
    called the catalog tool: \(usedTool)/\(results.count) · exactly once: \(calledOnce) · kept calling, tool taken away: \(toolRemoved)
    word-limit retries: \(retried.count) · recovered: \(retried.filter { $0.pick != nil }.count) · failed after retry: \(retried.filter { $0.pick == nil }.count)
    first-pass time (includes any catalog fallback): \(timing(results.map(\.firstSeconds)))
    retry time alone: \(timing(retried.compactMap { $0.wordRetry?.seconds }))
    total time for retried attempts: \(timing(retried.map(\.seconds)))
    total time for all attempts: \(timing(results.map(\.seconds))) · sum \(formattedTime(results.map(\.seconds).reduce(0, +)))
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

var md = "# Sticker picks, on-device model\(Catalog.wideLimits ? " (glass and vinyl limits widened)" : "")\n\n\(stamp) · context \(model.contextSize) tokens · instructions + tool schema \(fixed) tokens · catalog \(catalogTokens) tokens · order: \(Catalog.order)\(lengthMode)\(catalogMode)\(feelMode)\(promptMode)\(dailyMode)\n\n```\n\(summary)\n```\n"
if daily {
    md += "\n## Daily style availability\n\n| day | note | eligible IDs before the pick | displayed material |\n|---|---|---|---|\n"
    for (index, r) in results.enumerated() {
        let eligible = r.availableStickerIDs?.joined(separator: ", ") ?? ""
        let displayed = r.pick != nil && r.problems.isEmpty ? r.material : nil
        md += "| \(index / attemptsPerDay + 1) | \(r.scenarioID) | \(eligible.isEmpty ? "—" : eligible) | \(displayed ?? "—") |\n"
    }
}
for scenario in Scenarios.all {
    md += "\n## \(scenario.title)\n\n> \(scenario.transcript)\n\n| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |\n|---|---|---|---|---|---|---|---|---|---|\n"
    for r in results where r.scenarioID == scenario.id {
        let retryTime = r.wordRetry.map { formattedTime($0.seconds) } ?? "—"
        let times = "\(formattedTime(r.firstSeconds)) | \(retryTime) | \(formattedTime(r.seconds))"
        let tokens = r.totalTokens == 0 ? "—" : "\(r.totalTokens) (\(Int(r.contextUsed * 100))%)"
        let calls = "\(r.toolCalls.count)\(r.toolRemoved ? ", taken away" : "")"
        let checks = r.problems.isEmpty ? "ok" : r.problems.joined(separator: "; ")
        if let p = r.pick {
            md += "| \(r.run) | \(p.stickerID)\(r.material.map { $0 == p.stickerID ? "" : " (\($0))" } ?? "") | \(markdownCell(stickerText(p))) | \(markdownCell(p.description)) | \(times) | \(tokens) | \(calls) | \(markdownCell(checks)) |\n"
        } else {
            md += "| \(r.run) | — | — | \(markdownCell(r.error ?? "")) | \(times) | \(tokens) | \(calls) | \(markdownCell(checks)) |\n"
        }
    }
}
if !retried.isEmpty {
    md += "\n## Word-limit retries\n\n| scenario | run | first text | first checks | retry text | outcome |\n|---|---|---|---|---|---|\n"
    for r in retried {
        guard let retry = r.wordRetry else { continue }
        let outcome = retry.error == nil ? "recovered" : retry.problems.joined(separator: "; ")
        md += "| \(r.scenarioID) | \(r.run) | \(markdownCell(stickerText(retry.originalPick))) | \(markdownCell(retry.originalProblems.joined(separator: "; "))) | \(markdownCell(retry.revisedPick.map(stickerText) ?? "—")) | \(markdownCell(outcome)) |\n"
    }
}
try md.write(to: dir.appendingPathComponent("report.md"), atomically: true, encoding: .utf8)
print("\nwrote \(dir.path)")
