import Foundation

/** A user's displayed styles, keyed by material so all colours share the same history. */
public struct StickerStyleHistory: Codable, Sendable {
    private var daysByMaterial: [String: Set<DateComponents>] = [:]

    public init() {}

    public func canShow(_ material: String, on date: Date, calendar: Calendar = .current) -> Bool {
        let usedDays = daysByMaterial[material] ?? []
        let today = calendar.startOfDay(for: date)
        guard !usedDays.contains(dayKey(today, calendar: calendar)) else { return false }

        let previousDays = [-1, -2].compactMap { calendar.date(byAdding: .day, value: $0, to: today) }
        return previousDays.count < 2 || previousDays.contains { !usedDays.contains(dayKey($0, calendar: calendar)) }
    }

    /** Record after displaying a sticker. Returns false when the material is ineligible that day. */
    @discardableResult
    public mutating func record(_ material: String, on date: Date, calendar: Calendar = .current) -> Bool {
        guard canShow(material, on: date, calendar: calendar) else { return false }
        daysByMaterial[material, default: []].insert(dayKey(date, calendar: calendar))
        return true
    }

    public func availableStyles(on date: Date, calendar: Calendar = .current) -> [StickerStyle] {
        Catalog.styles.filter { canShow($0.material, on: date, calendar: calendar) }
    }

    private func dayKey(_ date: Date, calendar: Calendar) -> DateComponents {
        calendar.dateComponents([.era, .year, .month, .day], from: date)
    }
}
